import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/l10n/app_localizations.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';
import 'package:mgmt_template/core/rbac/access_level.dart';
import 'package:mgmt_template/core/rbac/role_provider.dart';
import 'package:mgmt_template/core/services/app_logger.dart';
import 'package:mgmt_template/features/simulatore/models/saved_scenario.dart';
import 'package:mgmt_template/providers/page_action_bar_provider.dart';
import 'package:mgmt_template/features/deal_cards/models/deal_card.dart';
import 'package:mgmt_template/features/deal_cards/providers/deal_cards_providers.dart';
import 'package:mgmt_template/features/chat/providers/chat_providers.dart';
import 'package:mgmt_template/features/deal_notes/providers/deal_notes_providers.dart';
import 'package:mgmt_template/features/simulatore/presentation/deal_detail_view.dart';

class LeMieSimulazioniPage extends ConsumerStatefulWidget {
  const LeMieSimulazioniPage({super.key});

  @override
  ConsumerState<LeMieSimulazioniPage> createState() => _LeMieSimulazioniPageState();
}

class _LeMieSimulazioniPageState extends ConsumerState<LeMieSimulazioniPage> {
  static const _accent = Color(0xFF2D6A4F);
  SavedScenario? _selectedDeal;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isInvestor) {
        _setInvestorActionBar();
      } else {
        ref.read(pageActionBarProvider.notifier).clear();
      }
    });
  }

  void _setInvestorActionBar() {
    ref.read(pageActionBarProvider.notifier).set(
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
        child: Row(
          children: [
            Icon(
              Icons.handshake_rounded,
              color: Colors.white.withValues(alpha: 0.85),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Le mie Trattative',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: _createNew,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Nuova Trattativa', style: TextStyle(fontSize: 12)),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get _myId => Supabase.instance.client.auth.currentUser?.id ?? '';

  bool get _isInvestor {
    final access = ref.read(userAccessProvider).asData?.value;
    return access?.role == AppRole.investor;
  }

  @override
  Widget build(BuildContext context) {
    final simAsync = ref.watch(mySimulationsProvider);

    // ── Investor view: kanban of simulations directly ──
    if (_isInvestor) {
      return _buildInvestorKanban(context, simAsync);
    }

    // Auto-restore selected deal when returning from configurazione
    if (_selectedDeal == null) {
      final activeId = ref.read(activeSimulationIdProvider);
      if (activeId != null) {
        final sims = simAsync.asData?.value;
        if (sims != null) {
          final match = sims.where((s) => s.id == activeId).firstOrNull;
          if (match != null) {
            _selectedDeal = match;
          }
        }
      }
    }

    // ── Detail view for selected deal ──
    if (_selectedDeal != null) {
      return DealDetailView(
        sim: _selectedDeal!,
        isMine: _selectedDeal!.userId == _myId,
        onBack: () {
          ref.read(activeSimulationIdProvider.notifier).set(null);
          ref.read(activeSimulationNameProvider.notifier).set(null);
          setState(() => _selectedDeal = null);
        },
        onOpenTrattativa: _openTrattativa,
        onCreateTrattativa: () => _createTrattativa(_selectedDeal!),
        onDeleteTrattativa: _deleteTrattativa,
        onDeleteDeal: _selectedDeal!.userId == _myId
            ? () {
                final deal = _selectedDeal!;
                ref.read(activeSimulationIdProvider.notifier).set(null);
                ref.read(activeSimulationNameProvider.notifier).set(null);
                setState(() => _selectedDeal = null);
                _confirmDelete(deal);
              }
            : null,
        onInvite: _selectedDeal!.userId == _myId
            ? () => _showInviteDialog(_selectedDeal!)
            : null,
      );
    }

    // ── Grid view (admin/team) ──
    final roleAsync = ref.watch(userRoleProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.handshake_rounded, color: _accent, size: 28),
                const SizedBox(width: 12),
                Text('Analisi Deal',
                    style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700, color: const Color(0xFF1B4332))),
                const SizedBox(width: 12),
                roleAsync.when(
                  data: (r) => _RoleBadge(role: r),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _createNew,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(AppLocalizations.of(context)!.newDeal),
                  style: FilledButton.styleFrom(backgroundColor: _accent),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: simAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => _ErrorView(error: e, onRetry: () => ref.invalidate(mySimulationsProvider)),
                data: (sims) {
                  if (sims.isEmpty) return _buildEmpty();
                  return _buildGrid(sims);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════
  //  INVESTOR KANBAN VIEW
  // ══════════════════════════════════════════

  Widget _buildInvestorKanban(BuildContext context, AsyncValue<List<SavedScenario>> simAsync) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Expanded(
              child: simAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => _ErrorView(error: e, onRetry: () => ref.invalidate(mySimulationsProvider)),
                data: (sims) {
                  if (sims.isEmpty) return _buildInvestorEmpty();
                  return _buildInvestorColumns(sims);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvestorEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.view_kanban_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('Nessuna trattativa in corso',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[500])),
          const SizedBox(height: 8),
          Text('Crea la tua prima trattativa per iniziare a negoziare',
              style: TextStyle(fontSize: 13, color: Colors.grey[400])),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _createNew,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Nuova Trattativa'),
            style: FilledButton.styleFrom(backgroundColor: _accent),
          ),
        ],
      ),
    );
  }

  Widget _buildInvestorColumns(List<SavedScenario> sims) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < TrattativaStatus.all.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              SizedBox(
                width: 260,
                child: _KanbanColumn(
                  status: TrattativaStatus.all[i],
                  sims: sims.where((s) => s.status == TrattativaStatus.all[i]).toList(),
                  onTap: _openSim,
                  onDelete: _confirmDelete,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _openSim(SavedScenario sim) {
    final data = sim.data;
    if (data['dealConfig'] != null) ref.read(dealConfigProvider.notifier).loadFromJson(data['dealConfig'] as Map<String, dynamic>);
    if (data['convertibleParams'] != null) ref.read(convertibleParamsProvider.notifier).loadFromJson(data['convertibleParams'] as Map<String, dynamic>);
    if (data['growthScenario'] != null) ref.read(activeScenarioProvider.notifier).loadFromJson(data['growthScenario'] as Map<String, dynamic>);
    if (data['exitParams'] != null) ref.read(exitParamsProvider.notifier).loadFromJson(data['exitParams'] as Map<String, dynamic>);
    if (data['specialOptions'] != null) ref.read(specialOptionsProvider.notifier).loadFromJson(data['specialOptions'] as Map<String, dynamic>);
    if (data['capTableEvolution'] != null) ref.read(capTableEvolutionProvider.notifier).loadFromJson(data['capTableEvolution'] as Map<String, dynamic>);
    ref.read(activeSimulationIdProvider.notifier).set(sim.id);
    ref.read(activeSimulationNameProvider.notifier).set(sim.name);
    ref.read(savedFingerprintProvider.notifier).save();
    context.go('/simulatore/deal');
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.note_add_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('Nessun deal in corso',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[500])),
          const SizedBox(height: 8),
          Text('Crea il tuo primo deal per iniziare',
              style: TextStyle(fontSize: 13, color: Colors.grey[400])),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _createNew,
            icon: const Icon(Icons.add, size: 18),
            label: Text(AppLocalizations.of(context)!.newDeal),
            style: FilledButton.styleFrom(backgroundColor: _accent),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(List<SavedScenario> sims) {
    return LayoutBuilder(builder: (context, box) {
      final cols = (box.maxWidth / 340).floor().clamp(1, 3);

      // Distribute cards into columns round-robin
      final columns = List.generate(cols, (_) => <SavedScenario>[]);
      for (var i = 0; i < sims.length; i++) {
        columns[i % cols].add(sims[i]);
      }

      return SingleChildScrollView(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var c = 0; c < cols; c++) ...[
              if (c > 0) const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: [
                    for (final sim in columns[c]) ...[
                      _DealCard(
                        sim: sim,
                        isMine: sim.userId == _myId,
                        onSelect: () {
                          ref.read(activeSimulationIdProvider.notifier).set(sim.id);
                          ref.read(activeSimulationNameProvider.notifier).set(sim.name);
                          setState(() => _selectedDeal = sim);
                        },
                        onDelete: sim.userId == _myId ? () => _confirmDelete(sim) : null,
                        onInvite: sim.userId == _myId ? () => _showInviteDialog(sim) : null,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  // ── Actions ──

  void _createNew() {
    ref.read(dealConfigProvider.notifier).loadFromJson({});
    ref.read(convertibleParamsProvider.notifier).loadFromJson({});
    ref.read(activeScenarioProvider.notifier).selectPreset('base');
    ref.read(exitParamsProvider.notifier).loadFromJson({});
    ref.read(specialOptionsProvider.notifier).loadFromJson({});
    ref.read(activeSimulationIdProvider.notifier).set(null);
    ref.read(activeSimulationNameProvider.notifier).set(null);
    ref.read(savedFingerprintProvider.notifier).save();
    context.go('/simulatore/deal');
  }

  void _confirmDelete(SavedScenario sim) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text('Elimina deal', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text('Eliminare "${sim.name}"?\nQuesta azione non \u00e8 reversibile.', style: const TextStyle(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Annulla', style: TextStyle(color: Colors.grey[600]))),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(simulationRepositoryProvider).delete(sim.id);
                ref.invalidate(mySimulationsProvider);
                if (mounted) AppLogger.showSuccess(context, 'Deal eliminato', tag: 'Deal');
              } on Object catch (e, stack) {
                if (mounted) AppLogger.showError(context, error: e, stack: stack, tag: 'Deal');
              }
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red[700]),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );
  }

  void _showInviteDialog(SavedScenario sim) {
    showDialog<void>(
      context: context,
      builder: (_) => _InviteDialog(
        sim: sim,
        onInvite: (email) async {
          final repo = ref.read(simulationRepositoryProvider);
          final status = await repo.inviteByEmail(sim.id, email);
          ref.invalidate(mySimulationsProvider);
          return status;
        },
        onRemove: (email) async {
          final repo = ref.read(simulationRepositoryProvider);
          await repo.removeInvite(sim.id, email);
          ref.invalidate(mySimulationsProvider);
        },
      ),
    );
  }

  // ── Trattativa actions ──

  void _openTrattativa(DealCard card) {
    final d = card.configSnapshot.isNotEmpty ? card.configSnapshot : (_selectedDeal?.data ?? {});
    if (d['dealConfig'] != null) ref.read(dealConfigProvider.notifier).loadFromJson(d['dealConfig'] as Map<String, dynamic>);
    if (d['convertibleParams'] != null) ref.read(convertibleParamsProvider.notifier).loadFromJson(d['convertibleParams'] as Map<String, dynamic>);
    if (d['growthScenario'] != null) ref.read(activeScenarioProvider.notifier).loadFromJson(d['growthScenario'] as Map<String, dynamic>);
    if (d['exitParams'] != null) ref.read(exitParamsProvider.notifier).loadFromJson(d['exitParams'] as Map<String, dynamic>);
    if (d['specialOptions'] != null) ref.read(specialOptionsProvider.notifier).loadFromJson(d['specialOptions'] as Map<String, dynamic>);
    if (d['capTableEvolution'] != null) ref.read(capTableEvolutionProvider.notifier).loadFromJson(d['capTableEvolution'] as Map<String, dynamic>);
    ref.read(activeSimulationIdProvider.notifier).set(_selectedDeal!.id);
    ref.read(activeSimulationNameProvider.notifier).set(_selectedDeal!.name);
    ref.read(savedFingerprintProvider.notifier).save();
    context.go('/simulatore/deal');
  }

  Future<void> _createTrattativa(SavedScenario sim) async {
    final titleCtrl = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text('Nuova Trattativa', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: TextField(
          controller: titleCtrl,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(ctx)!.title,
            hintText: 'es. Scenario Base Equity \u20AC500K',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          autofocus: true,
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Annulla', style: TextStyle(color: Colors.grey[600]))),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, titleCtrl.text),
            style: FilledButton.styleFrom(backgroundColor: _accent),
            child: const Text('Crea'),
          ),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      final repo = ref.read(dealCardsRepositoryProvider);
      final deal = sim.data['dealConfig'] as Map<String, dynamic>? ?? {};
      await repo.createCard(
        simulationId: sim.id,
        title: result.trim(),
        configSnapshot: sim.data,
        ticketAmount: (deal['ticketEur'] as num?)?.toDouble(),
        structureType: deal['structureType'] as String?,
        preMoney: (deal['preMoneyValuation'] as num?)?.toDouble(),
        moicBase: sim.moicSummary,
        irrBase: sim.irrSummary,
      );
      ref.invalidate(dealCardsProvider(sim.id));
    }
    titleCtrl.dispose();
  }

  Future<void> _deleteTrattativa(DealCard card) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text('Elimina Trattativa', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text('Eliminare "${card.title}"?\nQuesta azione non \u00e8 reversibile.', style: const TextStyle(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Annulla', style: TextStyle(color: Colors.grey[600]))),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red[700]),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );
    if (confirmed == true && _selectedDeal != null) {
      await ref.read(dealCardsRepositoryProvider).deleteCard(card.id);
      ref.invalidate(dealCardsProvider(_selectedDeal!.id));
    }
  }
}

// ══════════════════════════════════════════
//  INVESTOR KANBAN COLUMN
// ══════════════════════════════════════════

class _KanbanColumn extends StatelessWidget {
  const _KanbanColumn({
    required this.status,
    required this.sims,
    required this.onTap,
    required this.onDelete,
  });

  final String status;
  final List<SavedScenario> sims;
  final void Function(SavedScenario) onTap;
  final void Function(SavedScenario) onDelete;

  static const _g = Color(0xFF2D6A4F);
  static final _df = DateFormat('dd MMM yy');

  String _eur(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M\u20AC';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K\u20AC';
    return '${v.toStringAsFixed(0)}\u20AC';
  }

  @override
  Widget build(BuildContext context) {
    final col = TrattativaStatus.color(status);

    return Container(
      decoration: BoxDecoration(
        color: col.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: col.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Icon(TrattativaStatus.icon(status), size: 16, color: col),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(TrattativaStatus.label(status),
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: col),
                      overflow: TextOverflow.ellipsis),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: col.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('${sims.length}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: col)),
                ),
              ],
            ),
          ),
          Container(height: 1, color: col.withValues(alpha: 0.1)),
          Expanded(
            child: sims.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('—', style: TextStyle(fontSize: 13, color: Colors.grey[300])),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(10),
                    itemCount: sims.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) => _buildSimCard(context, sims[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimCard(BuildContext context, SavedScenario sim) {
    final deal = sim.data['dealConfig'] as Map<String, dynamic>? ?? {};
    final ticket = (deal['ticketEur'] as num?)?.toDouble() ?? 0;
    final preMoney = (deal['preMoneyValuation'] as num?)?.toDouble() ?? 0;
    final structure = deal['structureType'] as String? ?? 'equity';

    return Card(
      elevation: 1,
      shadowColor: _g.withValues(alpha: 0.08),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _g.withValues(alpha: 0.08)),
      ),
      child: InkWell(
        onTap: () => onTap(sim),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(sim.name,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1B4332)),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
                  SizedBox(
                    width: 26, height: 26,
                    child: IconButton(
                      onPressed: () => onDelete(sim),
                      icon: Icon(Icons.delete_outline, size: 14, color: Colors.red[300]),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _SimMetric(label: 'Ticket', value: ticket > 0 ? _eur(ticket) : '--'),
                  const SizedBox(width: 6),
                  _SimMetric(label: 'Pre-Money', value: preMoney > 0 ? _eur(preMoney) : '--'),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  if (sim.moicSummary != null)
                    _MiniTag(label: '${sim.moicSummary!.toStringAsFixed(1)}x', color: _g),
                  if (sim.irrSummary != null)
                    _MiniTag(label: '${(sim.irrSummary! * 100).toStringAsFixed(0)}% IRR', color: const Color(0xFF1565C0)),
                  _MiniTag(
                    label: structure == 'safe' ? 'SAFE' : structure == 'equityPlusConvertible' ? 'Eq+Conv' : 'Equity',
                    color: const Color(0xFF6D4C41),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(_df.format(sim.updatedAt),
                  style: TextStyle(fontSize: 10, color: Colors.grey[400])),
            ],
          ),
        ),
      ),
    );
  }
}

class _SimMetric extends StatelessWidget {
  const _SimMetric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: Colors.grey[500])),
            Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF1B4332))),
          ],
        ),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

// ══════════════════════════════════════════
//  DEAL CARD
// ══════════════════════════════════════════

class _DealCard extends ConsumerStatefulWidget {
  const _DealCard({
    required this.sim,
    required this.isMine,
    required this.onSelect,
    this.onDelete,
    this.onInvite,
  });
  final SavedScenario sim;
  final bool isMine;
  final VoidCallback onSelect;
  final VoidCallback? onDelete;
  final VoidCallback? onInvite;

  @override
  ConsumerState<_DealCard> createState() => _DealCardState();
}

class _DealCardState extends ConsumerState<_DealCard> {
  bool _hover = false;
  static const _g = Color(0xFF2D6A4F);
  static final _df = DateFormat('dd MMM yy');

  // Extract deal data
  Map<String, dynamic> get _deal =>
      widget.sim.data['dealConfig'] as Map<String, dynamic>? ?? {};
  Map<String, dynamic> get _exit =>
      widget.sim.data['exitParams'] as Map<String, dynamic>? ?? {};

  String _eur(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M\u20AC';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K\u20AC';
    return '${v.toStringAsFixed(0)}\u20AC';
  }

  void _openChat() {
    ref.read(activeSimulationIdProvider.notifier).set(widget.sim.id);
    ref.read(activeSimulationNameProvider.notifier).set(widget.sim.name);
    ref.read(chatPanelOpenProvider.notifier).set(true);
  }

  void _openNotes() {
    ref.read(activeSimulationIdProvider.notifier).set(widget.sim.id);
    ref.read(activeSimulationNameProvider.notifier).set(widget.sim.name);
    ref.read(notesPanelOpenProvider.notifier).set(true);
  }

  @override
  Widget build(BuildContext context) {
    final sim = widget.sim;
    final isFinal = sim.status == 'final';
    final cardsAsync = ref.watch(dealCardsProvider(sim.id));

    final ticket = (_deal['ticketEur'] as num?)?.toDouble() ?? 0;
    final preMoney = (_deal['preMoneyValuation'] as num?)?.toDouble() ?? 0;
    final structure = _deal['structureType'] as String? ?? 'equity';
    final exitYear = (_exit['exitYear'] as num?)?.toInt() ?? 5;
    final exitMode = _exit['exitMode'] as String? ?? 'strategicAcquisition';

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(_hover ? 1.02 : 1.0),
        transformAlignment: Alignment.center,
        child: Card(
          elevation: _hover ? 8 : 1,
          shadowColor: _g.withValues(alpha: _hover ? 0.25 : 0.08),
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isFinal ? Colors.green.withValues(alpha: 0.4) : _g.withValues(alpha: 0.12),
              width: isFinal ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onSelect,
            borderRadius: BorderRadius.circular(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Colored header bar ──
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isFinal
                          ? [Colors.green[600]!, Colors.green[400]!]
                          : [_g, const Color(0xFF52B788)],
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Row 1: status + actions ──
                      Row(
                        children: [
                          _StatusChip(isFinal: isFinal),
                          if (!widget.isMine) ...[
                            const SizedBox(width: 6),
                            _MiniChip(icon: Icons.share, label: 'Condiviso', color: Colors.blue),
                          ],
                          const Spacer(),
                          _TinyBtn(icon: Icons.chat_bubble_outline, color: Colors.blue, onTap: _openChat),
                          _TinyBtn(icon: Icons.sticky_note_2_outlined, color: Colors.amber, onTap: _openNotes),
                          if (widget.onInvite != null)
                            _TinyBtn(icon: Icons.person_add_outlined, color: Colors.blue, onTap: widget.onInvite!),
                          if (widget.onDelete != null)
                            _TinyBtn(icon: Icons.delete_outline, color: Colors.red, onTap: widget.onDelete!),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // ── Deal name ──
                      Text(
                        sim.name,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF1B4332), height: 1.2),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      // ── Investor name ──
                      if (sim.investorName != null && sim.investorName!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.person_outline_rounded, size: 14, color: Colors.amber[700]),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                sim.investorName!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.amber[800],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 10),

                      // ── Ticket + Structure ──
                      Row(
                        children: [
                          _KpiPill(
                            icon: Icons.monetization_on_outlined,
                            value: ticket > 0 ? _eur(ticket) : '--',
                            label: 'Ticket',
                            bgColor: const Color(0xFFE8F5E9),
                            fgColor: _g,
                          ),
                          const SizedBox(width: 8),
                          _KpiPill(
                            icon: Icons.account_balance_outlined,
                            value: preMoney > 0 ? _eur(preMoney) : '--',
                            label: 'Pre-Money',
                            bgColor: const Color(0xFFE3F2FD),
                            fgColor: const Color(0xFF1565C0),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // ── Structure + Exit info ──
                      Row(
                        children: [
                          Icon(Icons.category_outlined, size: 13, color: Colors.grey[400]),
                          const SizedBox(width: 4),
                          Text(
                            structure == 'safe' ? 'SAFE' : structure == 'equityPlusConvertible' ? 'Equity + Conv.' : 'Full Equity',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey[600]),
                          ),
                          const SizedBox(width: 12),
                          Icon(Icons.exit_to_app, size: 13, color: Colors.grey[400]),
                          const SizedBox(width: 4),
                          Text(
                            'Y$exitYear \u2022 ${_exitLabel(exitMode)}',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey[600]),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // ── People row ──
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
                        ),
                        child: Row(
                          children: [
                            _AvatarCircle(email: sim.userEmail, isCreator: true),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sim.userEmail.split('@').first,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    _df.format(sim.updatedAt),
                                    style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                                  ),
                                ],
                              ),
                            ),
                            if (sim.collaborators.isNotEmpty) ...[
                              SizedBox(
                                width: 20.0 + (sim.collaborators.length - 1).clamp(0, 2) * 14.0,
                                height: 26,
                                child: Stack(
                                  children: [
                                    for (var ci = 0; ci < sim.collaborators.length.clamp(0, 3); ci++)
                                      Positioned(
                                        left: ci * 14.0,
                                        child: _AvatarCircle(email: '', index: ci, isCreator: false),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '+${sim.collaborators.length}',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.blue[600]),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // ── Bottom metrics ──
                      Row(
                        children: [
                          _BigMetric(
                            label: 'MOIC',
                            value: sim.moicSummary != null ? '${sim.moicSummary!.toStringAsFixed(1)}x' : '--',
                            color: _g,
                          ),
                          const SizedBox(width: 6),
                          _BigMetric(
                            label: 'IRR',
                            value: sim.irrSummary != null ? '${(sim.irrSummary! * 100).toStringAsFixed(0)}%' : '--',
                            color: const Color(0xFF1565C0),
                          ),
                          const SizedBox(width: 6),
                          _BigMetric(
                            label: 'Equity %',
                            value: ticket > 0 && preMoney > 0
                                ? '${(ticket / (preMoney + ticket) * 100).toStringAsFixed(1)}%'
                                : '--',
                            color: const Color(0xFF6D4C41),
                          ),
                        ],
                      ),

                      // ── Trattative count badge ──
                      const SizedBox(height: 10),
                      cardsAsync.when(
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                        data: (cards) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: _g.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: _g.withValues(alpha: 0.1)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.layers_outlined, size: 14, color: _g),
                              const SizedBox(width: 6),
                              Text(
                                '${cards.length} trattativ${cards.length == 1 ? 'a' : 'e'}',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _g),
                              ),
                              const Spacer(),
                              Icon(Icons.chevron_right_rounded, size: 16, color: _g.withValues(alpha: 0.5)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _exitLabel(String mode) => switch (mode) {
    'strategicAcquisition' => 'M&A',
    'secondarySale' => 'Secondary',
    'ipo' => 'IPO',
    'managementBuyback' => 'Buyback',
    'liquidation' => 'Liquidation',
    _ => mode,
  };
}

// ── Sub-widgets ──

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.isFinal});
  final bool isFinal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isFinal ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isFinal ? Icons.check_circle : Icons.edit_note, size: 12,
              color: isFinal ? Colors.green[700] : Colors.orange[700]),
          const SizedBox(width: 4),
          Text(isFinal ? 'Finale' : 'Bozza',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                  color: isFinal ? Colors.green[700] : Colors.orange[700])),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.icon, required this.label, required this.color});
  final IconData icon;
  final String label;
  final MaterialColor color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color[600]),
          const SizedBox(width: 3),
          Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color[700])),
        ],
      ),
    );
  }
}

class _TinyBtn extends StatelessWidget {
  const _TinyBtn({required this.icon, required this.color, required this.onTap});
  final IconData icon;
  final MaterialColor color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28, height: 28,
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, size: 15, color: color[400]),
        padding: EdgeInsets.zero,
        splashRadius: 14,
      ),
    );
  }
}

class _KpiPill extends StatelessWidget {
  const _KpiPill({required this.icon, required this.value, required this.label,
      required this.bgColor, required this.fgColor});
  final IconData icon;
  final String value;
  final String label;
  final Color bgColor;
  final Color fgColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)),
        child: Row(
          children: [
            Icon(icon, size: 16, color: fgColor),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: fgColor.withValues(alpha: 0.6))),
                  Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: fgColor)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarCircle extends StatelessWidget {
  const _AvatarCircle({required this.email, this.index = 0, required this.isCreator});
  final String email;
  final int index;
  final bool isCreator;

  static const _colors = [Color(0xFF2D6A4F), Color(0xFF1565C0), Color(0xFF6D4C41), Color(0xFF7B1FA2)];

  @override
  Widget build(BuildContext context) {
    final letter = email.isNotEmpty ? email[0].toUpperCase() : '${index + 1}';
    final c = _colors[(email.hashCode + index) % _colors.length];
    return Container(
      width: 26, height: 26,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [BoxShadow(color: c.withValues(alpha: 0.3), blurRadius: 4)],
      ),
      alignment: Alignment.center,
      child: Text(letter, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
    );
  }
}

class _BigMetric extends StatelessWidget {
  const _BigMetric({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: color.withValues(alpha: 0.5))),
            const SizedBox(height: 2),
            Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color)),
          ],
        ),
      ),
    );
  }
}

// ── Shared widgets ──

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role});
  final String role;

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == 'admin';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isAdmin ? Colors.deepPurple.withValues(alpha: 0.1) : const Color(0xFF2D6A4F).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        isAdmin ? 'Admin' : 'Analyst',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
            color: isAdmin ? Colors.deepPurple : const Color(0xFF2D6A4F)),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off, size: 48, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text('Errore di caricamento', style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 4),
          Text('$error', style: TextStyle(fontSize: 11, color: Colors.grey[400])),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onRetry, child: const Text('Riprova')),
        ],
      ),
    );
  }
}

class _InviteDialog extends StatefulWidget {
  const _InviteDialog({required this.sim, required this.onInvite, required this.onRemove});
  final SavedScenario sim;
  final Future<String> Function(String email) onInvite;
  final Future<void> Function(String email) onRemove;

  @override
  State<_InviteDialog> createState() => _InviteDialogState();
}

class _InviteDialogState extends State<_InviteDialog> {
  final _ctrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _message;
  late List<String> _invitedEmails;

  @override
  void initState() {
    super.initState();
    _invitedEmails = List.of(widget.sim.invitedEmails);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _invite() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _message = null; });
    try {
      final status = await widget.onInvite(_ctrl.text.trim());
      setState(() {
        _loading = false;
        switch (status) {
          case 'added':
            _message = 'Utente aggiunto come collaboratore';
            _ctrl.clear();
          case 'invited':
            _invitedEmails.add(_ctrl.text.trim().toLowerCase());
            _message = 'Invito inviato (utente non ancora registrato)';
            _ctrl.clear();
          case 'already_collaborator':
            _message = 'Utente gia\u0027 collaboratore';
          case 'already_invited':
            _message = 'Invito gia\u0027 inviato';
          default:
            _message = 'Operazione completata';
        }
      });
    } on Object catch (e) {
      setState(() { _loading = false; _message = 'Errore: $e'; });
    }
  }

  Future<void> _remove(String email) async {
    try {
      await widget.onRemove(email);
      setState(() => _invitedEmails.remove(email));
    } on Object catch (e) {
      setState(() => _message = 'Errore: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF2D6A4F);
    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      title: const Row(
        children: [
          Icon(Icons.person_add_alt_1, size: 22, color: accent),
          SizedBox(width: 10),
          Text('Invita Collaboratore', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Email input
            Form(
              key: _formKey,
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ctrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'nome@azienda.com',
                        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                        prefixIcon: const Icon(Icons.email_outlined, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        isDense: true,
                      ),
                      style: const TextStyle(fontSize: 13),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Inserisci un\u0027email';
                        if (!v.contains('@') || !v.contains('.')) return 'Email non valida';
                        return null;
                      },
                      onFieldSubmitted: (_) => _invite(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 40,
                    child: FilledButton(
                      onPressed: _loading ? null : _invite,
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      child: _loading
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Invita', style: TextStyle(fontSize: 13)),
                    ),
                  ),
                ],
              ),
            ),

            // Feedback message
            if (_message != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: _message!.startsWith('Errore') ? Colors.red.withValues(alpha: 0.08) : accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      _message!.startsWith('Errore') ? Icons.error_outline : Icons.check_circle_outline,
                      size: 16,
                      color: _message!.startsWith('Errore') ? Colors.red[700] : accent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(_message!, style: TextStyle(fontSize: 12, color: _message!.startsWith('Errore') ? Colors.red[700] : accent)),
                    ),
                  ],
                ),
              ),
            ],

            // Existing invites list
            if (_invitedEmails.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Inviti pendenti', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey[600])),
              const SizedBox(height: 6),
              ...List.generate(_invitedEmails.length, (i) {
                final email = _invitedEmails[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.withValues(alpha: 0.15)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.hourglass_top, size: 14, color: Colors.orange[600]),
                        const SizedBox(width: 8),
                        Expanded(child: Text(email, style: const TextStyle(fontSize: 12))),
                        InkWell(
                          onTap: () => _remove(email),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(Icons.close, size: 16, color: Colors.red[400]),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],

            const SizedBox(height: 8),
            Text(
              'Se l\u0027utente \u00e8 registrato verr\u00e0 aggiunto subito.\nAltrimenti ricever\u00e0 un invito via email.',
              style: TextStyle(fontSize: 11, color: Colors.grey[400]),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Chiudi'))],
    );
  }
}
