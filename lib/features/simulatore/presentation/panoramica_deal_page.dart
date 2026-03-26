import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';
import 'package:mgmt_template/features/simulatore/models/saved_scenario.dart';
import 'package:mgmt_template/providers/page_action_bar_provider.dart';

class PanoramicaDealPage extends ConsumerStatefulWidget {
  const PanoramicaDealPage({super.key});

  @override
  ConsumerState<PanoramicaDealPage> createState() => _PanoramicaDealPageState();
}

class _PanoramicaDealPageState extends ConsumerState<PanoramicaDealPage> {
  static const _accent = Color(0xFF2D6A4F);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pageActionBarProvider.notifier).clear();
    });
  }

  Future<void> _createDraft() async {
    final titleCtrl = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text('Nuova Bozza', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: TextField(
          controller: titleCtrl,
          decoration: InputDecoration(
            labelText: 'Nome trattativa',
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
      final repo = ref.read(simulationRepositoryProvider);
      await repo.create(name: result.trim(), data: {});
      ref.invalidate(allSimulationsProvider);
    }
    titleCtrl.dispose();
  }

  void _openSim(SavedScenario sim) {
    final data = sim.data;
    if (data['dealConfig'] != null) {
      ref.read(dealConfigProvider.notifier).loadFromJson(data['dealConfig'] as Map<String, dynamic>);
    }
    if (data['convertibleParams'] != null) {
      ref.read(convertibleParamsProvider.notifier).loadFromJson(data['convertibleParams'] as Map<String, dynamic>);
    }
    if (data['growthScenario'] != null) {
      ref.read(activeScenarioProvider.notifier).loadFromJson(data['growthScenario'] as Map<String, dynamic>);
    }
    if (data['exitParams'] != null) {
      ref.read(exitParamsProvider.notifier).loadFromJson(data['exitParams'] as Map<String, dynamic>);
    }
    if (data['specialOptions'] != null) {
      ref.read(specialOptionsProvider.notifier).loadFromJson(data['specialOptions'] as Map<String, dynamic>);
    }
    if (data['capTableEvolution'] != null) {
      ref.read(capTableEvolutionProvider.notifier).loadFromJson(data['capTableEvolution'] as Map<String, dynamic>);
    }
    ref.read(activeSimulationIdProvider.notifier).set(sim.id);
    ref.read(activeSimulationNameProvider.notifier).set(sim.name);
    ref.read(savedFingerprintProvider.notifier).save();
    context.go('/simulatore/deal');
  }

  @override
  Widget build(BuildContext context) {
    final allAsync = ref.watch(allSimulationsProvider);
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
                Text('Tutte le Trattative',
                    style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700, color: const Color(0xFF1B4332))),
                const Spacer(),
                IconButton(
                  onPressed: () => ref.invalidate(allSimulationsProvider),
                  icon: const Icon(Icons.refresh, size: 20),
                  tooltip: 'Aggiorna',
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: allAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.cloud_off, size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      Text('$e', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () => ref.invalidate(allSimulationsProvider),
                        child: const Text('Riprova'),
                      ),
                    ],
                  ),
                ),
                data: (sims) {
                  if (sims.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.view_kanban_outlined, size: 64, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text('Nessuna trattativa in corso',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[500])),
                        ],
                      ),
                    );
                  }

                  return LayoutBuilder(builder: (context, constraints) {
                    final columns = TrattativaStatus.all;
                    const gap = 12.0;
                    final totalGaps = (columns.length - 1) * gap;
                    final colWidth = (constraints.maxWidth - totalGaps) / columns.length;
                    final fitsInView = colWidth >= 200;

                    Widget buildCol(String status) => _AdminKanbanColumn(
                      status: status,
                      sims: sims.where((s) => s.status == status).toList(),
                      onTap: _openSim,
                      onCreate: status == TrattativaStatus.draft ? () => _createDraft() : null,
                    );

                    if (fitsInView) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < columns.length; i++) ...[
                            if (i > 0) const SizedBox(width: gap),
                            Expanded(child: buildCol(columns[i])),
                          ],
                        ],
                      );
                    }

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        height: constraints.maxHeight,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < columns.length; i++) ...[
                              if (i > 0) const SizedBox(width: gap),
                              SizedBox(width: 200, child: buildCol(columns[i])),
                            ],
                          ],
                        ),
                      ),
                    );
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminKanbanColumn extends StatelessWidget {
  const _AdminKanbanColumn({
    required this.status,
    required this.sims,
    required this.onTap,
    this.onCreate,
  });

  final String status;
  final List<SavedScenario> sims;
  final void Function(SavedScenario) onTap;
  final VoidCallback? onCreate;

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
            child: ListView.separated(
              padding: const EdgeInsets.all(10),
              itemCount: sims.length + (onCreate != null ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                if (onCreate != null && i == 0) {
                  return _AnimatedAddCard(onTap: onCreate!);
                }
                final simIdx = onCreate != null ? i - 1 : i;
                return _buildCard(context, sims[simIdx]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, SavedScenario sim) {
    final deal = sim.data['dealConfig'] as Map<String, dynamic>? ?? {};
    final ticket = (deal['ticketEur'] as num?)?.toDouble() ?? 0;
    final preMoney = (deal['preMoneyValuation'] as num?)?.toDouble() ?? 0;
    final structure = deal['structureType'] as String? ?? 'equity';
    final investorLabel = sim.investorName ?? sim.userEmail.split('@').first;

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
              Text(sim.name,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1B4332)),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.person_outline_rounded, size: 13, color: Colors.blue[400]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(investorLabel,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.blue[700]),
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _Metric(label: 'Ticket', value: ticket > 0 ? _eur(ticket) : '--'),
                  const SizedBox(width: 6),
                  _Metric(label: 'Pre-Money', value: preMoney > 0 ? _eur(preMoney) : '--'),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  if (sim.moicSummary != null)
                    _Tag(label: '${sim.moicSummary!.toStringAsFixed(1)}x', color: _g),
                  if (sim.irrSummary != null)
                    _Tag(label: '${(sim.irrSummary! * 100).toStringAsFixed(0)}% IRR', color: const Color(0xFF1565C0)),
                  _Tag(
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

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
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

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});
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
//  Animated Add Card (dashed border + hover)
// ══════════════════════════════════════════

class _AnimatedAddCard extends StatefulWidget {
  const _AnimatedAddCard({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_AnimatedAddCard> createState() => _AnimatedAddCardState();
}

class _AnimatedAddCardState extends State<_AnimatedAddCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _hovering = false;

  static const _accent = Color(0xFF2D6A4F);

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) {
            final offset = _ctrl.value * 8.0; // dashLength + gapLength
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: _hovering
                    ? _accent.withValues(alpha: 0.06)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: CustomPaint(
                painter: _DashedBorderPainter(
                  color: _hovering
                      ? _accent.withValues(alpha: 0.5)
                      : Colors.grey.withValues(alpha: 0.3),
                  strokeWidth: _hovering ? 1.5 : 1.0,
                  borderRadius: 12,
                  dashOffset: offset,
                ),
                child: SizedBox(
                  height: 56,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          Icons.add_rounded,
                          size: _hovering ? 20 : 16,
                          color: _hovering ? _accent : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Nuova Bozza',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _hovering ? _accent : Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.0,
    this.dashLength = 5.0,
    this.gapLength = 3.0,
    this.borderRadius = 0.0,
    this.dashOffset = 0.0,
  });

  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;
  final double borderRadius;
  final double dashOffset;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(borderRadius),
    ).deflate(strokeWidth / 2);
    final path = Path()..addRRect(rrect);
    final cycle = dashLength + gapLength;
    var distance = dashOffset % cycle;
    final dashPath = Path();
    for (final metric in path.computeMetrics()) {
      final totalLength = metric.length;
      while (distance < totalLength) {
        final end = (distance + dashLength).clamp(0.0, totalLength);
        dashPath.addPath(metric.extractPath(distance, end), Offset.zero);
        distance += cycle;
      }
    }
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      color != old.color || strokeWidth != old.strokeWidth || dashOffset != old.dashOffset;
}
