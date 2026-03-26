import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:mgmt_template/features/simulatore/engine/simulator_engine.dart';
import 'package:mgmt_template/features/simulatore/models/cap_table.dart';
import 'package:mgmt_template/features/simulatore/models/convertible_params.dart';
import 'package:mgmt_template/features/simulatore/models/deal_config.dart';
import 'package:mgmt_template/features/simulatore/models/exit_params.dart';
import 'package:mgmt_template/features/simulatore/models/growth_scenario.dart';
import 'package:mgmt_template/features/simulatore/models/special_options.dart';
import 'package:mgmt_template/features/chat/presentation/section_chat_button.dart';
import 'package:mgmt_template/features/deal_notes/presentation/section_notes_button.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';
import 'package:mgmt_template/core/widgets/animated/animated.dart';
import 'package:mgmt_template/core/widgets/form/form.dart';
import 'package:mgmt_template/core/services/app_logger.dart';
import 'package:mgmt_template/providers/page_action_bar_provider.dart';
import 'package:mgmt_template/core/services/deal_pdf_export.dart';

// Accent colors per box
const _dealColor = Color(0xFF1565C0); // Blue
const _optionsColor = Color(0xFFE65100); // Deep Orange
const _previewColor = Color(0xFF6A1B9A); // Purple
const _riepilogoColor = Color(0xFF2E7D32); // Green
const _scenarioColor = Color(0xFF00838F); // Teal
const _capTableColor = Color(0xFF4527A0); // Deep Purple
const _sensitivityColor = Color(0xFFC62828); // Red dark
const _exitColor = Color(0xFF2E7D32); // Green

final _eurFormat = NumberFormat.currency(
  locale: 'it_IT',
  symbol: '\u20AC',
  decimalDigits: 0,
);

class ConfigurazioneDealPage extends ConsumerStatefulWidget {
  const ConfigurazioneDealPage({super.key});

  @override
  ConsumerState<ConfigurazioneDealPage> createState() =>
      _ConfigurazioneDealPageState();
}

class _ConfigurazioneDealPageState
    extends ConsumerState<ConfigurazioneDealPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pageActionBarProvider.notifier).set(const _DealActionBar());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        ref.read(pageActionBarProvider.notifier).clear();
      } catch (_) {}
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final DealConfig config = ref.watch(dealConfigProvider);
    final ConvertibleParams convParams = ref.watch(convertibleParamsProvider);
    final SpecialOptions options = ref.watch(specialOptionsProvider);

    final double postMoney = config.preMoneyValuation + config.ticketEur;
    final double equityPercent = (config.ticketEur / postMoney) * 100;
    final double equityAmount = config.equityAmount;
    final double convertibleAmount = config.convertibleAmount;
    final bool isConvertible =
        config.structureType == StructureType.equityPlusConvertible;
    final bool hasConversion = isConvertible || config.isSafe;

    final GrowthScenario scenario = ref.watch(activeScenarioProvider);
    final List<YearlyProjection> projections =
        ref.watch(yearlyProjectionsProvider);
    final int? breakEvenMonth = ref.watch(breakEvenMonthProvider);

    final CapTableEvolution capEvolution = ref.watch(capTableEvolutionProvider);
    final List<CapTableStage> capStages = ref.watch(capTableStagesProvider);

    final ExitParams exitParams = ref.watch(exitParamsProvider);
    final List<ExitValuation> exitValuations = ref.watch(exitValuationsProvider);

    final bool? expandAll = ref.watch(expandAllProvider);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Struttura Deal (collapsible) ──
            _DealSectionBox(
              config: config,
              convParams: convParams,
              isConvertible: isConvertible,
              postMoney: postMoney,
              equityPercent: equityPercent,
              equityAmount: equityAmount,
              convertibleAmount: convertibleAmount,
              eurFormat: _eurFormat,
              ref: ref,
              dealAccent: _dealColor,
              riepilogoAccent: _riepilogoColor,
              previewAccent: _previewColor,
              expandAll: expandAll,
            ),
            const SizedBox(height: 12),

            // ── BOX: Opzioni Speciali / Term Sheet (full width) ──
            _SpecialOptionsBox(
              options: options,
              config: config,
              ref: ref,
              accent: _optionsColor,
              expandAll: expandAll,
            ),
            const SizedBox(height: 12),

            // ── BOX: Scenario Builder (full width) ──
            _ScenarioBuilderBox(
              scenario: scenario,
              projections: projections,
              breakEvenMonth: breakEvenMonth,
              eurFormat: _eurFormat,
              ref: ref,
              accent: _scenarioColor,
              expandAll: expandAll,
            ),
            const SizedBox(height: 12),

            // ── BOX: Cap Table (full width) ──
            _CapTableBox(
              evolution: capEvolution,
              stages: capStages,
              eurFormat: _eurFormat,
              ref: ref,
              accent: _capTableColor,
              expandAll: expandAll,
            ),
            const SizedBox(height: 12),

            // ── ROW: Exit Simulator | Sensitivity + Waterfall ──
            LayoutBuilder(
              builder: (context, constraints) {
                final exitBox = _ExitSimulatorBox(
                  exitParams: exitParams,
                  valuations: exitValuations,
                  eurFormat: _eurFormat,
                  ref: ref,
                  accent: _exitColor,
                );
                final rightCol = Column(children: [
                  _SensitivityBox(accent: _sensitivityColor, ref: ref),
                  const SizedBox(height: 12),
                  _ExitComparisonBox(ref: ref, accent: const Color(0xFF00897B), eurFormat: _eurFormat),
                  const SizedBox(height: 12),
                  _WaterfallFullBox(ref: ref, accent: const Color(0xFFFF8F00), eurFormat: _eurFormat),
                ]);
                if (constraints.maxWidth > 900) {
                  return IntrinsicHeight(child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 30, child: exitBox),
                      const SizedBox(width: 12),
                      Expanded(flex: 70, child: rightCol),
                    ],
                  ));
                }
                return Column(children: [
                  exitBox,
                  const SizedBox(height: 12),
                  rightCol,
                ]);
              },
            ),
            const SizedBox(height: 12),

            // ── Comparables (full width) ──
            const _ComparablesBox(accent: Color(0xFF5C6BC0)),
            const SizedBox(height: 12),

            // ── Advanced Analytics (full width) ──
            _AdvancedAnalyticsBox(ref: ref, accent: const Color(0xFF37474F), eurFormat: _eurFormat),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// ACTION BAR — expand / collapse all
// ═══════════════════════════════════════════════════
class _DealActionBar extends ConsumerWidget {
  const _DealActionBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final btnColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.12);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.white.withValues(alpha: 0.2);
    final iconColor = isDark
        ? Colors.white70
        : Colors.white.withValues(alpha: 0.85);
    final labelColor = isDark
        ? Colors.white70
        : Colors.white.withValues(alpha: 0.9);

    final simName = ref.watch(activeSimulationNameProvider);
    final scenarioPreset = ref.watch(activeScenarioProvider).name;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
      child: Row(
        children: [
          _ActionBarButton(
            icon: Icons.arrow_back_rounded,
            label: 'Indietro',
            btnColor: btnColor,
            borderColor: borderColor,
            iconColor: iconColor,
            labelColor: labelColor,
            onTap: () => GoRouter.of(context).go('/trattative'),
          ),
          const SizedBox(width: 10),
          Icon(Icons.handshake_rounded, color: iconColor, size: 20),
          const SizedBox(width: 8),
          Text(
            'Configurazione Deal',
            style: TextStyle(
              color: labelColor,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (simName != null && simName.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Container(
                width: 1,
                height: 18,
                color: Colors.white.withValues(alpha: 0.2),
              ),
            ),
            Text(
              '$simName ($scenarioPreset)',
              style: const TextStyle(
                color: Color(0xFFFFB300),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(width: 16),
          _ActionBarButton(
            icon: Icons.unfold_more_rounded,
            label: 'Espandi tutto',
            btnColor: btnColor,
            borderColor: borderColor,
            iconColor: iconColor,
            labelColor: labelColor,
            onTap: () => ref.read(expandAllProvider.notifier).expandAll(),
          ),
          const SizedBox(width: 6),
          _ActionBarButton(
            icon: Icons.unfold_less_rounded,
            label: 'Comprimi tutto',
            btnColor: btnColor,
            borderColor: borderColor,
            iconColor: iconColor,
            labelColor: labelColor,
            onTap: () => ref.read(expandAllProvider.notifier).collapseAll(),
          ),
          const Spacer(),
          _SaveButton(isDark: isDark),
          const SizedBox(width: 6),
          _ActionBarButton(
            icon: Icons.undo_rounded,
            label: 'Annulla',
            btnColor: const Color(0xFFC62828).withValues(alpha: 0.75),
            borderColor: const Color(0xFFE53935),
            iconColor: Colors.white,
            labelColor: Colors.white,
            onTap: () {
              // TODO: reset logic
            },
          ),
        ],
      ),
    );
  }

  Future<void> _exportPdf(BuildContext context, WidgetRef ref) async {
    final simName = ref.read(activeSimulationNameProvider) ?? 'Deal';
    try {
      await DealPdfExport.export(
        dealName: simName,
        config: ref.read(dealConfigProvider),
        convParams: ref.read(convertibleParamsProvider),
        scenario: ref.read(activeScenarioProvider),
        exitParams: ref.read(exitParamsProvider),
        options: ref.read(specialOptionsProvider),
        capTable: ref.read(capTableEvolutionProvider),
        capStages: ref.read(capTableStagesProvider),
        exitValuations: ref.read(exitValuationsProvider),
        metrics: ref.read(returnMetricsProvider),
        projections: ref.read(yearlyProjectionsProvider),
      );
      if (context.mounted) {
        AppLogger.showSuccess(context, 'PDF esportato', tag: 'PDF');
      }
    } on Object catch (e, stack) {
      if (context.mounted) {
        AppLogger.showError(context, error: e, stack: stack, tag: 'PDF', userMessage: 'Errore esportazione PDF');
      }
    }
  }
}

class _SaveButton extends ConsumerWidget {
  const _SaveButton({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dirty = ref.watch(configDirtyProvider);
    final isNew = ref.watch(activeSimulationIdProvider) == null;
    return _ActionBarButton(
      icon: Icons.save_rounded,
      label: 'Salva',
      btnColor: const Color(0xFFFF8F00).withValues(alpha: 0.85),
      borderColor: const Color(0xFFFFB300),
      iconColor: Colors.white,
      labelColor: Colors.white,
      enabled: dirty || isNew,
      onTap: () => _save(context, ref),
    );
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(simulationRepositoryProvider);
    final activeId = ref.read(activeSimulationIdProvider);
    final activeName = ref.read(activeSimulationNameProvider);

    final data = repo.snapshotToJson(
      deal: ref.read(dealConfigProvider),
      convertible: ref.read(convertibleParamsProvider),
      scenario: ref.read(activeScenarioProvider),
      exit: ref.read(exitParamsProvider),
      options: ref.read(specialOptionsProvider),
      capTable: ref.read(capTableEvolutionProvider),
    );

    final metrics = ref.read(returnMetricsProvider);

    try {
      if (activeId != null) {
        // Update existing — keep the simulation name, not the scenario preset
        await repo.update(
          id: activeId,
          name: activeName ?? ref.read(activeScenarioProvider).name,
          data: data,
          moic: metrics.moic,
          irr: metrics.irr,
        );
      } else {
        // Create new — ask for name
        final name = await _askName(context, defaultName: activeName);
        if (name == null || name.isEmpty) return;
        final saved = await repo.create(
          name: name,
          data: data,
          moic: metrics.moic,
          irr: metrics.irr,
        );
        ref.read(activeSimulationIdProvider.notifier).set(saved.id);
        ref.read(activeSimulationNameProvider.notifier).set(name);
      }
      ref.read(savedFingerprintProvider.notifier).save();
      ref.invalidate(mySimulationsProvider);
      if (context.mounted) {
        AppLogger.showSuccess(context, 'Simulazione salvata', tag: 'Simulator');
      }
    } on Object catch (e, stack) {
      if (context.mounted) {
        AppLogger.showError(context, error: e, stack: stack, tag: 'Simulator', userMessage: 'Errore nel salvataggio');
      }
    }
  }

  Future<String?> _askName(BuildContext context, {String? defaultName}) {
    final ctrl = TextEditingController(text: defaultName ?? 'Simulazione ${DateTime.now().day}/${DateTime.now().month}');
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text('Nome simulazione', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Es. Scenario conservativo Q1'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Annulla', style: TextStyle(color: Colors.grey[600])),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2D6A4F)),
            child: const Text('Salva'),
          ),
        ],
      ),
    );
  }
}

class _ActionBarButton extends StatefulWidget {
  const _ActionBarButton({
    required this.icon,
    required this.label,
    required this.btnColor,
    required this.borderColor,
    this.enabled = true,
    required this.iconColor,
    required this.labelColor,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color btnColor;
  final Color borderColor;
  final Color iconColor;
  final Color labelColor;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<_ActionBarButton> createState() => _ActionBarButtonState();
}

class _ActionBarButtonState extends State<_ActionBarButton> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final opacity = widget.enabled ? 1.0 : 0.35;
    return Opacity(
      opacity: opacity,
      child: MouseRegion(
        cursor: widget.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: GestureDetector(
          onTap: widget.enabled ? widget.onTap : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 26,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: _hovering && widget.enabled
                  ? Color.lerp(widget.btnColor, Colors.white, 0.15)!
                  : widget.btnColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _hovering && widget.enabled
                    ? Color.lerp(widget.borderColor, Colors.white, 0.3)!
                    : widget.borderColor,
              ),
              boxShadow: _hovering && widget.enabled
                  ? [BoxShadow(color: widget.btnColor.withValues(alpha: 0.4), blurRadius: 6, offset: const Offset(0, 1))]
                  : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, color: widget.iconColor, size: 14),
                const SizedBox(width: 4),
                Text(
                  widget.label,
                  style: TextStyle(
                    color: widget.labelColor,
                    fontSize: 11,
                    fontWeight: _hovering ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// BOX 1: Struttura Deal
// ═══════════════════════════════════════════════════
class _DealSectionBox extends StatefulWidget {
  const _DealSectionBox({
    required this.config,
    required this.convParams,
    required this.isConvertible,
    required this.postMoney,
    required this.equityPercent,
    required this.equityAmount,
    required this.convertibleAmount,
    required this.eurFormat,
    required this.ref,
    required this.dealAccent,
    required this.riepilogoAccent,
    required this.previewAccent,
    this.expandAll,
  });

  final DealConfig config;
  final ConvertibleParams convParams;
  final bool isConvertible;
  final double postMoney;
  final double equityPercent;
  final double equityAmount;
  final double convertibleAmount;
  final NumberFormat eurFormat;
  final WidgetRef ref;
  final Color dealAccent;
  final Color riepilogoAccent;
  final Color previewAccent;
  final bool? expandAll;

  @override
  State<_DealSectionBox> createState() => _DealSectionBoxState();
}

class _DealSectionBoxState extends State<_DealSectionBox>
    with SingleTickerProviderStateMixin {
  bool _expanded = true;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void didUpdateWidget(covariant _DealSectionBox old) {
    super.didUpdateWidget(old);
    if (widget.expandAll != null && widget.expandAll != old.expandAll) {
      setState(() => _expanded = widget.expandAll!);
    }
  }

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Widget _dealChip(String label, Color color, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(label,
          style: theme.textTheme.labelSmall
              ?.copyWith(color: color, fontWeight: FontWeight.w600)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = widget.dealAccent;
    final config = widget.config;
    final convParams = widget.convParams;
    final isConvertible = widget.isConvertible;
    final hasConversion = isConvertible || config.isSafe;
    final eurFormat = widget.eurFormat;

    return AnimatedSize(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: accent.withAlpha(60)),
        ),
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: EdgeInsets.all(_expanded ? 16 : 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──
              GestureDetector(
                onTap: () => setState(() => _expanded = !_expanded),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [accent, accent.withValues(alpha: 0.7)]),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Icon(Icons.tune, color: Colors.white, size: 13),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text('Struttura Deal', style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold, color: accent, letterSpacing: 0.3,
                      )),
                    ),
                    const SizedBox(width: 16),
                    if (!_expanded) Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 16, right: 8),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          alignment: WrapAlignment.center,
                          children: [
                            _dealChip('Pre-Money ${eurFormat.format(config.preMoneyValuation)}', accent, theme),
                            _dealChip('Ticket ${eurFormat.format(config.ticketEur)}', accent, theme),
                            _dealChip(
                              config.isSafe ? 'SAFE' : (isConvertible ? 'Equity + Conv' : 'Equity'),
                              config.isSafe ? const Color(0xFF00838F) : const Color(0xFF7E57C2),
                              theme,
                            ),
                            if (config.isSafe) ...[
                              _dealChip('Cap ${eurFormat.format(convParams.valuationCap)}', const Color(0xFF00838F), theme),
                              _dealChip('Discount ${(convParams.discountRate * 100).toStringAsFixed(0)}%', const Color(0xFF00838F), theme),
                            ],
                            if (isConvertible) ...[
                              _dealChip('Split ${(config.equitySplit * 100).toStringAsFixed(0)}%', Colors.teal, theme),
                              _dealChip('Discount ${(convParams.discountRate * 100).toStringAsFixed(0)}%', Colors.orange.shade700, theme),
                              _dealChip('Cap ${eurFormat.format(convParams.valuationCap)}', Colors.orange.shade700, theme),
                              _dealChip('${convParams.maturityMonths}m', Colors.orange.shade700, theme),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (_expanded) const Spacer(),
                    const _SectionCommsBox(sectionKey: 'struttura-deal'),
                    const SizedBox(width: 8),
                    ScaleTransition(
                      scale: _pulseAnim,
                      child: AnimatedRotation(
                        turns: _expanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: accent.withAlpha(20),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: accent.withAlpha(60)),
                          ),
                          child: Icon(Icons.expand_more, color: accent, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // ── Content ──
              if (_expanded) ...[
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final dealBox = _DealStructureBox(
                      config: config,
                      convParams: convParams,
                      isConvertible: isConvertible,
                      eurFormat: eurFormat,
                      ref: widget.ref,
                      accent: accent,
                    );
                    final riepilogoBox = _RiepilogoBox(
                      config: config,
                      postMoney: widget.postMoney,
                      equityPercent: widget.equityPercent,
                      equityAmount: widget.equityAmount,
                      convertibleAmount: widget.convertibleAmount,
                      isConvertible: isConvertible,
                      eurFormat: eurFormat,
                      accent: widget.riepilogoAccent,
                    );
                    if (!hasConversion) {
                      if (constraints.maxWidth > 900) {
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: dealBox),
                              const SizedBox(width: 12),
                              Expanded(child: riepilogoBox),
                            ],
                          ),
                        );
                      }
                      return Column(children: [
                        dealBox,
                        const SizedBox(height: 12),
                        riepilogoBox,
                      ]);
                    }
                    final previewBox = _PreviewBox(
                      convParams: convParams,
                      convertibleAmount: widget.convertibleAmount,
                      equityPercent: widget.equityPercent,
                      isConvertible: hasConversion,
                      isSafe: config.isSafe,
                      eurFormat: eurFormat,
                      accent: widget.previewAccent,
                    );
                    if (constraints.maxWidth > 900) {
                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: dealBox),
                            const SizedBox(width: 12),
                            Expanded(child: Column(
                              children: [
                                Expanded(child: riepilogoBox),
                                const SizedBox(height: 12),
                                Expanded(child: previewBox),
                              ],
                            )),
                          ],
                        ),
                      );
                    }
                    return Column(children: [
                      dealBox,
                      const SizedBox(height: 12),
                      riepilogoBox,
                      const SizedBox(height: 12),
                      previewBox,
                    ]);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DealStructureBox extends StatelessWidget {
  const _DealStructureBox({
    required this.config,
    required this.convParams,
    required this.isConvertible,
    required this.eurFormat,
    required this.ref,
    required this.accent,
  });

  final DealConfig config;
  final ConvertibleParams convParams;
  final bool isConvertible;
  final NumberFormat eurFormat;
  final WidgetRef ref;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pre-Money
            _CompactSlider(
              label: 'Valutazione Pre-Money',
              displayValue: eurFormat.format(config.preMoneyValuation),
              value: config.preMoneyValuation,
              min: 1000000,
              max: 4000000,
              divisions: 60,
              minLabel: '\u20AC1M',
              maxLabel: '\u20AC4M',
              accent: accent,
              onChanged: (v) => ref
                  .read(dealConfigProvider.notifier)
                  .updatePreMoneyValuation(v),
            ),
            const SizedBox(height: 12),

            // Ticket
            _CompactSlider(
              label: 'Ticket di Investimento',
              displayValue: eurFormat.format(config.ticketEur),
              value: config.ticketEur,
              min: 250000,
              max: 1500000,
              divisions: 50,
              minLabel: '\u20AC250K',
              maxLabel: '\u20AC1.5M',
              accent: accent,
              onChanged: (v) =>
                  ref.read(dealConfigProvider.notifier).updateTicket(v),
            ),
            const SizedBox(height: 12),

            // Struttura
            Text('Struttura',
                style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600, color: Colors.grey[600])),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _StructureChip(
                    icon: Icons.pie_chart_rounded,
                    label: 'Equity',
                    isSelected: config.structureType == StructureType.equity,
                    accent: accent,
                    onTap: () => ref
                        .read(dealConfigProvider.notifier)
                        .updateStructure(StructureType.equity),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StructureChip(
                    icon: Icons.description_outlined,
                    label: 'SAFE',
                    isSelected: config.structureType == StructureType.safe,
                    accent: const Color(0xFF00838F),
                    onTap: () => ref
                        .read(dealConfigProvider.notifier)
                        .updateStructure(StructureType.safe),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StructureChip(
                    icon: Icons.join_inner_rounded,
                    label: 'Equity + Conv.',
                    isSelected: config.structureType == StructureType.equityPlusConvertible,
                    accent: accent,
                    onTap: () => ref
                        .read(dealConfigProvider.notifier)
                        .updateStructure(StructureType.equityPlusConvertible),
                  ),
                ),
              ],
            ),

            if (isConvertible) ...[
              const SizedBox(height: 12),
              _CompactSlider(
                label: 'Split Equity',
                displayValue:
                    '${(config.equitySplit * 100).toStringAsFixed(0)}%',
                value: config.equitySplit,
                min: 0.3,
                max: 0.8,
                divisions: 10,
                minLabel: '30%',
                maxLabel: '80%',
                accent: accent,
                onChanged: (v) =>
                    ref.read(dealConfigProvider.notifier).updateEquitySplit(v),
              ),
            ],

            // Parametri SAFE
            if (config.isSafe) ...[
              const Divider(height: 24),
              Text('Parametri SAFE',
                  style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700, color: const Color(0xFF00838F))),
              const SizedBox(height: 4),
              Text('Simple Agreement for Future Equity \u2014 nessun interesse, nessuna scadenza',
                  style: TextStyle(fontSize: 11, color: Colors.grey[500])),
              const SizedBox(height: 12),
              _CompactSlider(
                label: 'Valuation Cap',
                displayValue: eurFormat.format(convParams.valuationCap),
                value: convParams.valuationCap.clamp(500000, 5000000),
                min: 500000,
                max: 5000000,
                divisions: 18,
                minLabel: '\u20AC500K',
                maxLabel: '\u20AC5M',
                accent: const Color(0xFF00838F),
                onChanged: (v) => ref
                    .read(convertibleParamsProvider.notifier)
                    .updateValuationCap(v),
              ),
              const SizedBox(height: 6),
              _CompactSlider(
                label: 'Discount',
                displayValue:
                    '${(convParams.discountRate * 100).toStringAsFixed(0)}%',
                value: (convParams.discountRate * 100).clamp(10, 30),
                min: 10,
                max: 30,
                divisions: 20,
                minLabel: '10%',
                maxLabel: '30%',
                accent: const Color(0xFF00838F),
                onChanged: (v) => ref
                    .read(convertibleParamsProvider.notifier)
                    .updateDiscountRate(v / 100),
              ),
            ],

            // Parametri Convertibile
            if (isConvertible) ...[
              const Divider(height: 24),
              Text('Parametri Convertibile',
                  style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700, color: Colors.grey[700])),
              const SizedBox(height: 12),
              _CompactSlider(
                label: 'Discount Rate',
                displayValue:
                    '${(convParams.discountRate * 100).toStringAsFixed(0)}%',
                value: (convParams.discountRate * 100).clamp(15, 30),
                min: 15,
                max: 30,
                divisions: 15,
                minLabel: '15%',
                maxLabel: '30%',
                accent: accent,
                onChanged: (v) => ref
                    .read(convertibleParamsProvider.notifier)
                    .updateDiscountRate(v / 100),
              ),
              const SizedBox(height: 6),
              _CompactSlider(
                label: 'Valuation Cap',
                displayValue: eurFormat.format(convParams.valuationCap),
                value: convParams.valuationCap.clamp(6000000, 15000000),
                min: 6000000,
                max: 15000000,
                divisions: 18,
                minLabel: '\u20AC6M',
                maxLabel: '\u20AC15M',
                accent: accent,
                onChanged: (v) => ref
                    .read(convertibleParamsProvider.notifier)
                    .updateValuationCap(v),
              ),
              const SizedBox(height: 6),
              _CompactSlider(
                label: 'Tasso di Interesse',
                displayValue:
                    '${(convParams.interestRate * 100).toStringAsFixed(1)}%',
                value: (convParams.interestRate * 100).clamp(4, 8),
                min: 4,
                max: 8,
                divisions: 8,
                minLabel: '4%',
                maxLabel: '8%',
                accent: accent,
                onChanged: (v) => ref
                    .read(convertibleParamsProvider.notifier)
                    .updateInterestRate(v / 100),
              ),
              const SizedBox(height: 8),
              ModernDropdown<int>(
                value: convParams.maturityMonths,
                label: 'Maturit\u00E0',
                items: const [
                  DropdownMenuItem(value: 18, child: Text('18 mesi')),
                  DropdownMenuItem(value: 24, child: Text('24 mesi')),
                  DropdownMenuItem(value: 36, child: Text('36 mesi')),
                ],
                onChanged: (int? v) {
                  if (v != null) {
                    ref
                        .read(convertibleParamsProvider.notifier)
                        .updateMaturityMonths(v);
                  }
                },
                allowClear: false,
              ),
            ],
          ],
    );
  }
}

// ═══════════════════════════════════════════════════
// BOX 2: Opzioni Speciali
// ═══════════════════════════════════════════════════
class _SpecialOptionsBox extends StatefulWidget {
  const _SpecialOptionsBox({
    required this.options,
    required this.config,
    required this.ref,
    required this.accent,
    this.expandAll,
  });

  final SpecialOptions options;
  final DealConfig config;
  final WidgetRef ref;
  final Color accent;
  final bool? expandAll;

  @override
  State<_SpecialOptionsBox> createState() => _SpecialOptionsBoxState();
}

class _SpecialOptionsBoxState extends State<_SpecialOptionsBox>
    with SingleTickerProviderStateMixin {
  bool _expanded = true;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void didUpdateWidget(covariant _SpecialOptionsBox old) {
    super.didUpdateWidget(old);
    if (widget.expandAll != null && widget.expandAll != old.expandAll) {
      setState(() => _expanded = widget.expandAll!);
    }
  }

  static final _eur = NumberFormat.currency(locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  static const _colEcon = Color(0xFF4CAF50);
  static const _colProt = Color(0xFFEF5350);
  static const _colGov = Color(0xFF1565C0);

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  List<_ActiveChipData> _collectActiveChips() {
    final o = widget.options;
    final chips = <_ActiveChipData>[];
    // Economiche
    if (o.earlyBirdEnabled) chips.add(_ActiveChipData('Early Bird', _colEcon));
    if (o.proRataEnabled) chips.add(_ActiveChipData('Pro-Rata', _colEcon));
    if (o.revenueKickerEnabled) chips.add(_ActiveChipData('Revenue Kicker', _colEcon));
    if (o.strategicBonusEnabled) chips.add(_ActiveChipData('Strategic Bonus', _colEcon));
    if (o.coInvestmentEnabled) chips.add(_ActiveChipData('Co-Investment', _colEcon));
    if (o.warrantEnabled) chips.add(_ActiveChipData('Warrant', _colEcon));
    if (o.nextRoundDiscountEnabled) chips.add(_ActiveChipData('Discount Round', _colEcon));
    for (final c in o.customEconomiche) {
      chips.add(_ActiveChipData(c.name, _colEcon, custom: true));
    }
    // Protezione
    if (o.antiDilutionEnabled) chips.add(_ActiveChipData('Anti-Dilution', _colProt));
    if (o.lpParticipating) chips.add(_ActiveChipData('LP Participating', _colProt));
    if (o.dragAlongEnabled) chips.add(_ActiveChipData('Drag-Along', _colProt));
    if (o.tagAlongEnabled) chips.add(_ActiveChipData('Tag-Along', _colProt));
    if (o.mfnEnabled) chips.add(_ActiveChipData('MFN', _colProt));
    if (o.payToPlayEnabled) chips.add(_ActiveChipData('Pay-to-Play', _colProt));
    if (o.redemptionEnabled) chips.add(_ActiveChipData('Redemption', _colProt));
    if (o.keyManEnabled) chips.add(_ActiveChipData('Key Man', _colProt));
    if (o.noShopEnabled) chips.add(_ActiveChipData('No-Shop', _colProt));
    if (o.ipAssignmentEnabled) chips.add(_ActiveChipData('IP Assignment', _colProt));
    if (o.founderLockUpEnabled) chips.add(_ActiveChipData('Founder Lock-Up', _colProt));
    for (final c in o.customProtezione) {
      chips.add(_ActiveChipData(c.name, _colProt, custom: true));
    }
    // Governance
    if (o.infoRightsEnabled) chips.add(_ActiveChipData('Info Rights', _colGov));
    if (o.boardObserverEnabled) chips.add(_ActiveChipData('Board Observer', _colGov));
    if (o.vestingEnabled) chips.add(_ActiveChipData('Vesting', _colGov));
    if (o.rofrEnabled) chips.add(_ActiveChipData('ROFR', _colGov));
    if (o.conversionRightsEnabled) chips.add(_ActiveChipData('Conversion', _colGov));
    if (o.protectiveProvisionsEnabled) chips.add(_ActiveChipData('Protective Prov.', _colGov));
    if (o.reservedMattersEnabled) chips.add(_ActiveChipData('Reserved Matters', _colGov));
    if (o.reportingEnabled) chips.add(_ActiveChipData('Reporting', _colGov));
    if (o.dnoInsuranceEnabled) chips.add(_ActiveChipData('D&O Insurance', _colGov));
    for (final c in o.customGovernance) {
      chips.add(_ActiveChipData(c.name, _colGov, custom: true));
    }
    return chips;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final options = widget.options;
    final config = widget.config;
    final ref = widget.ref;
    final accent = widget.accent;
    final n = ref.read(specialOptionsProvider.notifier);

    return AnimatedSize(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: accent.withAlpha(60)),
        ),
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: EdgeInsets.all(_expanded ? 16 : 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              behavior: HitTestBehavior.opaque,
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [accent, accent.withValues(alpha: 0.7)]),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Icon(Icons.tune, color: Colors.white, size: 13),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text('Opzioni Speciali', style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold, color: accent, letterSpacing: 0.3,
                      )),
                    ),
                    const SizedBox(width: 16),
                    if (!_expanded) Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Builder(builder: (context) {
                        final chips = _collectActiveChips();
                        if (chips.isEmpty) {
                          return Text(
                            'Nessuna opzione attiva',
                            style: TextStyle(fontSize: 11, color: Colors.grey[500], fontStyle: FontStyle.italic),
                          );
                        }
                        return Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          alignment: WrapAlignment.start,
                          children: chips.map((c) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: c.color.withAlpha(20),
                              border: Border.all(color: c.color.withAlpha(80)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (c.custom) ...[
                                  Icon(Icons.edit_note, size: 12, color: c.color),
                                  const SizedBox(width: 3),
                                ],
                                Text(
                                  c.label,
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: c.color),
                                ),
                              ],
                            ),
                          )).toList(),
                        );
                      }),
                      ),
                    ),
                    if (_expanded) const Spacer(),
                    const _SectionCommsBox(sectionKey: 'opzioni-speciali'),
                    const SizedBox(width: 8),
                    ScaleTransition(
                      scale: _pulseAnim,
                      child: AnimatedRotation(
                        turns: _expanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: accent.withAlpha(20),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: accent.withAlpha(60)),
                          ),
                          child: Icon(Icons.expand_more, color: accent, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
            ),

            // ═══ 3 COLONNE: Economiche | Protezione | Governance ═══
            if (_expanded) const SizedBox(height: 10),
            if (_expanded) Builder(builder: (context) {
            const colEcon = Color(0xFF4CAF50);
            const colProt = Color(0xFFEF5350);
            const colGov = Color(0xFF1565C0);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── COLONNA 1: Economiche ──
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel(label: 'Economiche', icon: Icons.euro, color: colEcon),
                    _CompactOptionTile(
                      accentColor: colEcon,
                      title: 'Early Bird Bonus',
                      subtitle: 'Sconto per investitori rapidi',
                      icon: Icons.access_time,
                      enabled: options.earlyBirdEnabled,
                      onToggle: n.toggleEarlyBird,
                      extraWidgets: options.earlyBirdEnabled ? [
                        _MiniSlider(label: 'Sconto', value: options.earlyBirdDiscount, min: 2, max: 10, suffix: '%', onChanged: n.updateEarlyBirdDiscount, accentColor: colEcon),
                        _OptionDelta(
                          text: 'Pre-money eff. ${_eur.format(config.preMoneyValuation * (1 - options.earlyBirdDiscount / 100))} '
                              '\u2192 equity ${(config.ticketEur / (config.preMoneyValuation * (1 - options.earlyBirdDiscount / 100) + config.ticketEur) * 100).toStringAsFixed(1)}% '
                              '(+${((config.ticketEur / (config.preMoneyValuation * (1 - options.earlyBirdDiscount / 100) + config.ticketEur) * 100) - (config.ticketEur / (config.preMoneyValuation + config.ticketEur) * 100)).toStringAsFixed(1)}%)',
                          color: const Color(0xFF4CAF50),
                        ),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colEcon,
                      title: 'Pro-Rata Rights',
                      subtitle: 'Partecipazione round successivi',
                      icon: Icons.gavel,
                      enabled: options.proRataEnabled,
                      onToggle: n.toggleProRata,
                      extraWidgets: options.proRataEnabled ? [
                        _MiniSlider(label: 'Max ticket', value: options.proRataTicket, min: 50000, max: 500000, suffix: '', onChanged: n.updateProRataMax, accentColor: colEcon),
                        _OptionDelta(text: 'Diritto a investire fino a ${_eur.format(options.proRataTicket)} nei round successivi', color: Colors.blue),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colEcon,
                      title: 'Revenue Kicker',
                      subtitle: 'Bonus su milestones revenue',
                      icon: Icons.trending_up,
                      enabled: options.revenueKickerEnabled,
                      onToggle: n.toggleRevenueKicker,
                      extraWidgets: options.revenueKickerEnabled ? [
                        _MiniSlider(label: 'Rev. share', value: options.revenueKickerDiscount, min: 1, max: 5, suffix: '%', onChanged: n.updateRevenueKickerPercent, accentColor: colEcon),
                        _MiniSlider(label: 'Soglia ARR', value: options.revenueKickerArrTarget / 1000, min: 100, max: 1000, suffix: 'K\u20AC', onChanged: (v) => n.updateRevenueKickerThreshold(v * 1000), accentColor: colEcon),
                        _OptionDelta(text: '${options.revenueKickerDiscount.toStringAsFixed(1)}% del revenue oltre ${_eur.format(options.revenueKickerArrTarget)} ARR', color: Colors.orange),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colEcon,
                      title: 'Strategic Bonus',
                      subtitle: 'Equity per valore strategico',
                      icon: Icons.handshake,
                      enabled: options.strategicBonusEnabled,
                      onToggle: n.toggleStrategicBonus,
                      extraWidgets: options.strategicBonusEnabled ? [
                        _MiniSlider(label: 'Equity', value: options.strategicBonusPercent, min: 0.5, max: 3, suffix: '%', onChanged: n.updateStrategicBonusEquity, accentColor: colEcon),
                        _OptionDelta(text: '+${options.strategicBonusPercent.toStringAsFixed(1)}% equity \u2192 totale ${(config.equityPercentActual + options.strategicBonusPercent).toStringAsFixed(1)}%', color: const Color(0xFF9C27B0)),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colEcon,
                      title: 'Co-Investment LP',
                      subtitle: 'Veicolo LP dedicato',
                      icon: Icons.groups,
                      enabled: options.coInvestmentEnabled,
                      onToggle: n.toggleCoInvestmentLP,
                      extraWidgets: options.coInvestmentEnabled ? [
                        _MiniSlider(label: 'Min LP', value: options.coInvestmentTicket / 1000, min: 10, max: 100, suffix: 'K\u20AC', onChanged: (v) => n.updateCoInvestmentMinTicket(v * 1000), accentColor: colEcon),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colEcon,
                      title: 'Warrant / Option Pool',
                      subtitle: 'Opzione acquisto equity aggiuntiva',
                      icon: Icons.verified,
                      enabled: options.warrantEnabled,
                      onToggle: n.toggleWarrant,
                      extraWidgets: options.warrantEnabled ? [
                        _MiniSlider(label: 'Equity', value: options.warrantPercent, min: 0.5, max: 5, suffix: '%', onChanged: n.updateWarrantPercent, accentColor: colEcon),
                        _MiniSlider(label: 'Strike', value: options.warrantStrikePreMoney / 1000000, min: 2, max: 5, suffix: 'M\u20AC', onChanged: (v) => n.updateWarrantStrikePreMoney(v * 1000000), accentColor: colEcon),
                        _MiniSlider(label: 'Finestra', value: options.warrantWindowMonths.toDouble(), min: 6, max: 24, suffix: ' mesi', onChanged: (v) => n.updateWarrantWindowMonths(v.round()), accentColor: colEcon),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colEcon,
                      title: 'Discount Round Successivi',
                      subtitle: 'Sconto automatico al Seed',
                      icon: Icons.discount,
                      enabled: options.nextRoundDiscountEnabled,
                      onToggle: n.toggleNextRoundDiscount,
                      extraWidgets: options.nextRoundDiscountEnabled ? [
                        _MiniSlider(label: 'Sconto', value: options.nextRoundDiscountPercent, min: 5, max: 15, suffix: '%', onChanged: n.updateNextRoundDiscountPercent, accentColor: colEcon),
                      ] : [],
                    ),
                    ...options.customEconomiche.asMap().entries.map((e) =>
                      _CustomConditionChip(
                        condition: e.value,
                        accentColor: colEcon,
                        onRemove: () => n.removeCustomEconomiche(e.key),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _AddConditionButton(
                      accentColor: colEcon,
                      onAdd: n.addCustomEconomiche,
                    ),
                  ],
                )),

                const SizedBox(width: 12),

                // ── COLONNA 2: Protezione ──
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel(label: 'Protezione', icon: Icons.shield, color: colProt),
                    _CompactOptionTile(
                      accentColor: colProt,
                      title: 'Anti-Dilution',
                      subtitle: 'Protezione down-round',
                      icon: Icons.shield,
                      enabled: options.antiDilutionEnabled,
                      onToggle: n.toggleAntiDilution,
                      extraWidgets: options.antiDilutionEnabled ? [
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(value: 'weighted_average', label: Text('W. Avg', style: TextStyle(fontSize: 10))),
                              ButtonSegment(value: 'full_ratchet', label: Text('Full Ratchet', style: TextStyle(fontSize: 10))),
                            ],
                            selected: {options.antiDilutionType},
                            onSelectionChanged: (v) => n.updateAntiDilutionType(v.first),
                            style: ButtonStyle(
                              visualDensity: VisualDensity.compact,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? colProt.withAlpha(30) : null),
                              foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? colProt : null),
                            ),
                          ),
                        ),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colProt,
                      title: 'LP Partecipativa',
                      subtitle: 'LP + pro-rata equity residuo',
                      icon: Icons.layers,
                      enabled: options.lpParticipating,
                      onToggle: n.toggleLpParticipating,
                      extraWidgets: options.lpParticipating ? [
                        _OptionDelta(text: 'Fondo riceve LP (1x) E partecipa pro-rata. Impatto significativo.', color: const Color(0xFFEF5350)),
                      ] : [
                        _OptionDelta(text: 'Non partecipativa: LP oppure pro-rata (il migliore).', color: Colors.grey),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colProt,
                      title: 'Drag-Along',
                      subtitle: 'Obbligo vendita congiunta',
                      icon: Icons.call_merge,
                      enabled: options.dragAlongEnabled,
                      onToggle: n.toggleDragAlong,
                      extraWidgets: options.dragAlongEnabled ? [
                        _MiniSlider(label: 'Soglia voto', value: options.dragAlongThreshold, min: 50, max: 75, suffix: '%', onChanged: n.updateDragAlongThreshold, accentColor: colProt),
                        _MiniSlider(label: 'Min exit', value: options.dragAlongMinExit / 1000000, min: 10, max: 100, suffix: 'M\u20AC', onChanged: (v) => n.updateDragAlongMinExit(v * 1000000), accentColor: colProt),
                        _CompactOptionTile(
                          accentColor: colProt,
                          title: 'Veto fondo sotto soglia',
                          subtitle: 'Blocca exit < min',
                          icon: Icons.block,
                          enabled: options.dragAlongFundVeto,
                          onToggle: n.toggleDragAlongFundVeto,
                          extraWidgets: [],
                        ),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colProt,
                      title: 'Tag-Along',
                      subtitle: 'Co-vendita stesse condizioni',
                      icon: Icons.call_split,
                      enabled: options.tagAlongEnabled,
                      onToggle: n.toggleTagAlong,
                      extraWidgets: options.tagAlongEnabled ? [
                        _MiniSlider(label: 'Soglia', value: options.tagAlongThreshold, min: 10, max: 50, suffix: '%', onChanged: n.updateTagAlongThreshold, accentColor: colProt),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colProt,
                      title: 'MFN',
                      subtitle: 'Condizioni migliori automatiche',
                      icon: Icons.star,
                      enabled: options.mfnEnabled,
                      onToggle: n.toggleMfn,
                      extraWidgets: [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colProt,
                      title: 'Pay-to-Play',
                      subtitle: 'Obbligo partecipazione round',
                      icon: Icons.sports_esports,
                      enabled: options.payToPlayEnabled,
                      onToggle: n.togglePayToPlay,
                      extraWidgets: [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colProt,
                      title: 'Redemption Rights',
                      subtitle: 'Riacquisto quote dopo X anni',
                      icon: Icons.refresh,
                      enabled: options.redemptionEnabled,
                      onToggle: n.toggleRedemption,
                      extraWidgets: options.redemptionEnabled ? [
                        _MiniSlider(label: 'Dopo', value: options.redemptionYears.toDouble(), min: 5, max: 7, suffix: ' anni', onChanged: (v) => n.updateRedemptionYears(v.round()), accentColor: colProt),
                        _MiniSlider(label: 'Interesse', value: options.redemptionInterest * 100, min: 5, max: 10, suffix: '%', onChanged: (v) => n.updateRedemptionInterest(v / 100), accentColor: colProt),
                        Builder(builder: (context) {
                          final invested = config.ticketEur;
                          final years = options.redemptionYears;
                          final rate = options.redemptionInterest;
                          final redeemed = invested * (1 + rate * years);
                          return _OptionDelta(text: 'Anno $years: ${_eur.format(redeemed)}', color: const Color(0xFF9C27B0));
                        }),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colProt,
                      title: 'Key Man Clause',
                      subtitle: 'Protezione uscita founder',
                      icon: Icons.person_pin,
                      enabled: options.keyManEnabled,
                      onToggle: n.toggleKeyMan,
                      extraWidgets: options.keyManEnabled ? [
                        Row(children: [
                          Checkbox(value: options.keyManCoversSabatino, onChanged: (v) => n.toggleKeyManSabatino(v!), activeColor: colProt, visualDensity: VisualDensity.compact),
                          Text('Sabatino', style: theme.textTheme.labelSmall?.copyWith(color: colProt)),
                          const SizedBox(width: 8),
                          Checkbox(value: options.keyManCoversGennaro, onChanged: (v) => n.toggleKeyManGennaro(v!), activeColor: colProt, visualDensity: VisualDensity.compact),
                          Text('Gennaro', style: theme.textTheme.labelSmall?.copyWith(color: colProt)),
                        ]),
                        _MiniSlider(label: 'Min impegno', value: options.keyManMinCommitment, min: 50, max: 100, suffix: '%', onChanged: n.updateKeyManMinCommitment, accentColor: colProt),
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(children: [
                            Text('Conseguenza: ', style: theme.textTheme.labelSmall?.copyWith(color: colProt)),
                            Flexible(child: SegmentedButton<String>(
                              segments: const [
                                ButtonSegment(value: 'vesting_accel', label: Text('Accel.', style: TextStyle(fontSize: 9))),
                                ButtonSegment(value: 'buyback', label: Text('Buyback', style: TextStyle(fontSize: 9))),
                                ButtonSegment(value: 'veto', label: Text('Veto', style: TextStyle(fontSize: 9))),
                              ],
                              selected: {options.keyManConsequence},
                              onSelectionChanged: (v) => n.updateKeyManConsequence(v.first),
                              style: ButtonStyle(
                                visualDensity: VisualDensity.compact,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? colProt.withAlpha(30) : null),
                                foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? colProt : null),
                              ),
                            )),
                          ]),
                        ),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colProt,
                      title: 'No-Shop / Exclusivity',
                      subtitle: 'Esclusiva post term sheet',
                      icon: Icons.lock_clock,
                      enabled: options.noShopEnabled,
                      onToggle: n.toggleNoShop,
                      extraWidgets: options.noShopEnabled ? [
                        _MiniSlider(label: 'Durata', value: options.noShopDays.toDouble(), min: 30, max: 90, suffix: ' gg', onChanged: (v) => n.updateNoShopDays(v.round()), accentColor: colProt),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colProt,
                      title: 'IP Assignment',
                      subtitle: 'IP assegnata alla societ\u00E0',
                      icon: Icons.security,
                      enabled: options.ipAssignmentEnabled,
                      onToggle: n.toggleIpAssignment,
                      extraWidgets: [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colProt,
                      title: 'Founder Lock-Up',
                      subtitle: 'Divieto vendita quote',
                      icon: Icons.lock,
                      enabled: options.founderLockUpEnabled,
                      onToggle: n.toggleFounderLockUp,
                      extraWidgets: options.founderLockUpEnabled ? [
                        _MiniSlider(label: 'Durata', value: options.founderLockUpYears.toDouble(), min: 2, max: 5, suffix: ' anni', onChanged: (v) => n.updateFounderLockUpYears(v.round()), accentColor: colProt),
                      ] : [],
                    ),
                    ...options.customProtezione.asMap().entries.map((e) =>
                      _CustomConditionChip(
                        condition: e.value,
                        accentColor: colProt,
                        onRemove: () => n.removeCustomProtezione(e.key),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _AddConditionButton(
                      accentColor: colProt,
                      onAdd: n.addCustomProtezione,
                    ),
                  ],
                )),

                const SizedBox(width: 12),

                // ── COLONNA 3: Governance ──
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel(label: 'Governance', icon: Icons.account_balance, color: colGov),
                    _CompactOptionTile(
                      accentColor: colGov,
                      title: 'Information Rights',
                      subtitle: 'Accesso report e KPI',
                      icon: Icons.visibility,
                      enabled: options.infoRightsEnabled,
                      onToggle: n.toggleInfoRights,
                      extraWidgets: options.infoRightsEnabled ? [
                        _CompactOptionTile(
                          accentColor: colGov,
                          title: 'Livello Premium',
                          subtitle: 'Report mensile, KPI real-time',
                          icon: Icons.workspace_premium,
                          enabled: options.infoRightsPremium,
                          onToggle: n.toggleInfoRightsPremium,
                          extraWidgets: options.infoRightsPremium ? [
                            _MiniSlider(label: 'Soglia', value: options.infoRightsPremiumThreshold / 1000, min: 250, max: 1000, suffix: 'K\u20AC', onChanged: (v) => n.updateInfoRightsPremiumThreshold(v * 1000), accentColor: colGov),
                          ] : [],
                        ),
                        if (!options.infoRightsPremium)
                          _OptionDelta(text: 'Standard: report trim., bilancio annuale', color: Colors.grey),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colGov,
                      title: 'Board Observer',
                      subtitle: 'Osservatore in CdA senza voto',
                      icon: Icons.airline_seat_recline_normal,
                      enabled: options.boardObserverEnabled,
                      onToggle: n.toggleBoardObserver,
                      extraWidgets: [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colGov,
                      title: 'Vesting Fondatori',
                      subtitle: 'Maturazione graduale equity',
                      icon: Icons.hourglass_bottom,
                      enabled: options.vestingEnabled,
                      onToggle: n.toggleVesting,
                      extraWidgets: options.vestingEnabled ? [
                        _MiniSlider(label: 'Durata', value: options.vestingYears.toDouble(), min: 3, max: 5, suffix: ' anni', onChanged: (v) => n.updateVestingYears(v.round()), accentColor: colGov),
                        _MiniSlider(label: 'Cliff', value: options.vestingCliffMonths.toDouble(), min: 6, max: 18, suffix: ' mesi', onChanged: (v) => n.updateVestingCliffMonths(v.round()), accentColor: colGov),
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(children: [
                            Text('Matur.: ', style: theme.textTheme.labelSmall?.copyWith(color: colGov)),
                            Flexible(child: SegmentedButton<String>(
                              segments: const [
                                ButtonSegment(value: 'mensile', label: Text('M', style: TextStyle(fontSize: 10))),
                                ButtonSegment(value: 'trimestrale', label: Text('T', style: TextStyle(fontSize: 10))),
                                ButtonSegment(value: 'annuale', label: Text('A', style: TextStyle(fontSize: 10))),
                              ],
                              selected: {options.vestingSchedule},
                              onSelectionChanged: (v) => n.updateVestingSchedule(v.first),
                              style: ButtonStyle(
                                visualDensity: VisualDensity.compact,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? colGov.withAlpha(30) : null),
                                foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? colGov : null),
                              ),
                            )),
                          ]),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(children: [
                            Text('Bad leaver: ', style: theme.textTheme.labelSmall?.copyWith(color: colGov)),
                            Flexible(child: SegmentedButton<String>(
                              segments: const [
                                ButtonSegment(value: 'societa', label: Text('Soc.', style: TextStyle(fontSize: 10))),
                                ButtonSegment(value: 'redistribuito', label: Text('Ridist.', style: TextStyle(fontSize: 10))),
                              ],
                              selected: {options.vestingBadLeaver},
                              onSelectionChanged: (v) => n.updateVestingBadLeaver(v.first),
                              style: ButtonStyle(
                                visualDensity: VisualDensity.compact,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? colGov.withAlpha(30) : null),
                                foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? colGov : null),
                              ),
                            )),
                          ]),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: _VestingTimeline(
                            years: options.vestingYears,
                            cliffMonths: options.vestingCliffMonths,
                            schedule: options.vestingSchedule,
                          ),
                        ),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colGov,
                      title: 'ROFR',
                      subtitle: 'Prelazione vendita quote fondatori',
                      icon: Icons.front_hand,
                      enabled: options.rofrEnabled,
                      onToggle: n.toggleRofr,
                      extraWidgets: [],
                    ),
                    const SizedBox(height: 6),
                    _CompactOptionTile(
                      accentColor: colGov,
                      title: 'Conversion Rights',
                      subtitle: 'Preferred \u2192 common',
                      icon: Icons.swap_horiz,
                      enabled: options.conversionRightsEnabled,
                      onToggle: n.toggleConversionRights,
                      extraWidgets: options.conversionRightsEnabled ? [
                        _MiniSlider(label: 'Rapporto', value: options.conversionRatio, min: 0.5, max: 2.0, suffix: ':1', onChanged: n.updateConversionRatio, accentColor: colGov),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    // ── Protective Provisions / Veto Rights ──
                    _CompactOptionTile(
                      accentColor: colGov,
                      title: 'Protective Provisions',
                      subtitle: 'Diritti di veto investitore',
                      icon: Icons.shield,
                      enabled: options.protectiveProvisionsEnabled,
                      onToggle: n.toggleProtectiveProvisions,
                      extraWidgets: options.protectiveProvisionsEnabled ? [
                        _SubToggle(label: 'Veto emissione nuove quote', value: options.vetoNewShares, onChanged: n.toggleVetoNewShares, accentColor: colGov),
                        _MiniSlider(label: 'Veto debito sopra', value: options.vetoDebtAbove, min: 10000, max: 500000, suffix: '€', onChanged: n.updateVetoDebtAbove, accentColor: colGov),
                        _SubToggle(label: 'Veto cessione asset', value: options.vetoAssetSale, onChanged: n.toggleVetoAssetSale, accentColor: colGov),
                        _SubToggle(label: 'Veto cambio business', value: options.vetoBusinessChange, onChanged: n.toggleVetoBusinessChange, accentColor: colGov),
                        _SubToggle(label: 'Veto nomina C-Level', value: options.vetoCLevel, onChanged: n.toggleVetoCLevel, accentColor: colGov),
                        _SubToggle(label: 'Veto dividendi', value: options.vetoDividends, onChanged: n.toggleVetoDividends, accentColor: colGov),
                        _MiniSlider(label: 'Veto spese sopra', value: options.vetoExpenseAbove, min: 5000, max: 200000, suffix: '€', onChanged: n.updateVetoExpenseAbove, accentColor: colGov),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    // ── Reserved Matters ──
                    _CompactOptionTile(
                      accentColor: colGov,
                      title: 'Reserved Matters',
                      subtitle: 'Materie riservate assemblea',
                      icon: Icons.gavel,
                      enabled: options.reservedMattersEnabled,
                      onToggle: n.toggleReservedMatters,
                      extraWidgets: options.reservedMattersEnabled ? [
                        _SubToggle(label: 'Modifica statuto', value: options.rmStatuteChange, onChanged: n.toggleRmStatuteChange, accentColor: colGov),
                        _SubToggle(label: 'Fusioni / acquisizioni', value: options.rmMergerAcquisition, onChanged: n.toggleRmMergerAcquisition, accentColor: colGov),
                        _SubToggle(label: 'Liquidazione volontaria', value: options.rmVoluntaryLiquidation, onChanged: n.toggleRmVoluntaryLiquidation, accentColor: colGov),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    // ── Reporting Obligations ──
                    _CompactOptionTile(
                      accentColor: colGov,
                      title: 'Reporting Obligations',
                      subtitle: 'Obblighi di reportistica',
                      icon: Icons.assessment,
                      enabled: options.reportingEnabled,
                      onToggle: n.toggleReporting,
                      extraWidgets: options.reportingEnabled ? [
                        _SubToggle(label: 'Report mensile', value: options.reportMonthly, onChanged: n.toggleReportMonthly, accentColor: colGov),
                        _SubToggle(label: 'Report trimestrale', value: options.reportQuarterly, onChanged: n.toggleReportQuarterly, accentColor: colGov),
                        _SubToggle(label: 'Bilancio certificato annuale', value: options.reportAnnualCertified, onChanged: n.toggleReportAnnualCertified, accentColor: colGov),
                        _SubToggle(label: 'Approvazione budget', value: options.reportBudgetApproval, onChanged: n.toggleReportBudgetApproval, accentColor: colGov),
                        _SubToggle(label: 'Eventi materiali', value: options.reportMaterialEvents, onChanged: n.toggleReportMaterialEvents, accentColor: colGov),
                      ] : [],
                    ),
                    const SizedBox(height: 6),
                    // ── D&O Insurance ──
                    _CompactOptionTile(
                      accentColor: colGov,
                      title: 'D&O Insurance',
                      subtitle: 'Assicurazione amministratori',
                      icon: Icons.health_and_safety,
                      enabled: options.dnoInsuranceEnabled,
                      onToggle: n.toggleDnoInsurance,
                    ),
                    ...options.customGovernance.asMap().entries.map((e) =>
                      _CustomConditionChip(
                        condition: e.value,
                        accentColor: colGov,
                        onRemove: () => n.removeCustomGovernance(e.key),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _AddConditionButton(
                      accentColor: colGov,
                      onAdd: n.addCustomGovernance,
                    ),
                  ],
                )),
              ],
            );
            }),
          ],
        ),
      ),
    ),
    );
  }
}

// ═══════════════════════════════════════════════════
// BOX 3: Preview Conversione
// ═══════════════════════════════════════════════════
class _PreviewBox extends StatelessWidget {
  const _PreviewBox({
    required this.convParams,
    required this.convertibleAmount,
    required this.equityPercent,
    required this.isConvertible,
    required this.eurFormat,
    required this.accent,
    this.isSafe = false,
  });

  final ConvertibleParams convParams;
  final double convertibleAmount;
  final double equityPercent;
  final bool isConvertible;
  final bool isSafe;
  final NumberFormat eurFormat;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withAlpha(60)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormSectionHeader(
              title: 'Preview Conversione',
              icon: Icons.transform,
              gradientColors: [accent, accent],
              titleColor: accent,
            ),
            if (!isConvertible)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.info_outline,
                          size: 32, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text(
                        'Seleziona "Equity + Conv." per\nvedere la preview conversione',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              // Table header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: accent.withAlpha(15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(children: [
                  const Expanded(flex: 2, child: Text('Seed Val.', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700))),
                  const Expanded(child: Text('Discount', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700), textAlign: TextAlign.right)),
                  const Expanded(child: Text('Cap', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700), textAlign: TextAlign.right)),
                  const Expanded(child: Text('Applicato', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700), textAlign: TextAlign.right)),
                  const Expanded(child: Text('Totale', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700), textAlign: TextAlign.right)),
                ]),
              ),
              const SizedBox(height: 4),
              ...(isSafe
                  ? [2000000.0, 4000000.0, 6000000.0]
                  : [8000000.0, 12000000.0, 15000000.0])
                  .map((seedVal) {
                final noteAmount = convertibleAmount;
                final accruedInterest = isSafe
                    ? 0.0
                    : noteAmount * convParams.interestRate * (convParams.maturityMonths / 12);
                final totalOwed = noteAmount + accruedInterest;

                final discountedVal = seedVal * (1 - convParams.discountRate);
                final capVal = convParams.valuationCap.toDouble();

                final discountPct = totalOwed / (discountedVal + totalOwed) * 100;
                final capPct = totalOwed / (capVal + totalOwed) * 100;
                final useCap = capVal < discountedVal;
                final appliedPct = useCap ? capPct : discountPct;
                final totalPct = equityPercent + appliedPct;

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant.withAlpha(60))),
                  ),
                  child: Row(children: [
                    Expanded(flex: 2, child: Text(eurFormat.format(seedVal), style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600))),
                    Expanded(child: Text('${discountPct.toStringAsFixed(1)}%', style: theme.textTheme.bodySmall, textAlign: TextAlign.right)),
                    Expanded(child: Text('${capPct.toStringAsFixed(1)}%', style: theme.textTheme.bodySmall, textAlign: TextAlign.right)),
                    Expanded(child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: (useCap ? Colors.orange : Colors.blue).withAlpha(20),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${appliedPct.toStringAsFixed(1)}% ${useCap ? "(Cap)" : "(Disc.)"}',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: useCap ? Colors.orange[800] : Colors.blue[800]),
                        textAlign: TextAlign.right,
                      ),
                    )),
                    Expanded(child: Text(
                      '${totalPct.toStringAsFixed(1)}%',
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800, color: accent),
                      textAlign: TextAlign.right,
                    )),
                  ]),
                );
              }),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withAlpha(10),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: accent.withAlpha(30)),
                ),
                child: Row(children: [
                  Icon(Icons.info_outline, size: 14, color: accent),
                  const SizedBox(width: 6),
                  Expanded(child: Text(
                    isSafe
                        ? 'Conversione SAFE: si applica il metodo migliore per il fondo (discount vs cap). Nessun interesse.'
                        : 'Totale = Equity diretta (${equityPercent.toStringAsFixed(1)}%) + Conversione nota. Si applica il metodo migliore per il fondo (discount vs cap).',
                    style: theme.textTheme.labelSmall?.copyWith(color: Colors.grey[600]),
                  )),
                ]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// BOX 4: Riepilogo in Tempo Reale
// ═══════════════════════════════════════════════════
class _RiepilogoBox extends StatelessWidget {
  const _RiepilogoBox({
    required this.config,
    required this.postMoney,
    required this.equityPercent,
    required this.equityAmount,
    required this.convertibleAmount,
    required this.isConvertible,
    required this.eurFormat,
    required this.accent,
  });

  final DealConfig config;
  final double postMoney;
  final double equityPercent;
  final double equityAmount;
  final double convertibleAmount;
  final bool isConvertible;
  final NumberFormat eurFormat;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withAlpha(60)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormSectionHeader(
              title: 'Riepilogo',
              icon: Icons.speed,
              gradientColors: [accent, accent],
              titleColor: accent,
            ),
            _CalcRow(
              label: 'Post-Money Valuation',
              value: eurFormat.format(postMoney),
              bold: true,
            ),
            const Divider(height: 16),
            _CalcRow(
              label: 'Equity %',
              value: '${equityPercent.toStringAsFixed(2)}%',
            ),
            const SizedBox(height: 4),
            _CalcRow(
              label: 'Importo Equity',
              value: eurFormat.format(equityAmount),
            ),
            if (isConvertible) ...[
              const SizedBox(height: 4),
              _CalcRow(
                label: 'Importo Convertibile',
                value: eurFormat.format(convertibleAmount),
              ),
            ],
            const Divider(height: 16),
            _CalcRow(
              label: 'Ticket Totale',
              value: eurFormat.format(config.ticketEur),
              bold: true,
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// BOX 5: Scenario Builder
// ═══════════════════════════════════════════════════
class _ScenarioBuilderBox extends StatefulWidget {
  const _ScenarioBuilderBox({
    required this.scenario,
    required this.projections,
    required this.breakEvenMonth,
    required this.eurFormat,
    required this.ref,
    required this.accent,
    this.expandAll,
  });

  final GrowthScenario scenario;
  final List<YearlyProjection> projections;
  final int? breakEvenMonth;
  final NumberFormat eurFormat;
  final WidgetRef ref;
  final Color accent;
  final bool? expandAll;

  @override
  State<_ScenarioBuilderBox> createState() => _ScenarioBuilderBoxState();
}

class _ScenarioBuilderBoxState extends State<_ScenarioBuilderBox>
    with SingleTickerProviderStateMixin {
  bool _expanded = true;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void didUpdateWidget(covariant _ScenarioBuilderBox old) {
    super.didUpdateWidget(old);
    if (widget.expandAll != null && widget.expandAll != old.expandAll) {
      setState(() => _expanded = widget.expandAll!);
    }
  }

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scenario = widget.scenario;
    final projections = widget.projections;
    final breakEvenMonth = widget.breakEvenMonth;
    final eurFormat = widget.eurFormat;
    final ref = widget.ref;
    final accent = widget.accent;

    final scenarioName = scenario.name;

    return AnimatedSize(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: accent.withAlpha(60)),
        ),
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: EdgeInsets.all(_expanded ? 16 : 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header with collapse ──
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              behavior: HitTestBehavior.opaque,
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [accent, accent.withValues(alpha: 0.7)]),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Icon(Icons.science, color: Colors.white, size: 13),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text('Scenario Builder', style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold, color: accent, letterSpacing: 0.3,
                      )),
                    ),
                    const SizedBox(width: 16),
                    // ── Chips when collapsed ──
                    if (!_expanded) Expanded(
                      child: GestureDetector(
                        onTap: () {},  // absorb tap to prevent collapse toggle
                        child: Padding(
                          padding: const EdgeInsets.only(left: 16),
                          child: Row(
                            children: [
                              Expanded(child: _PresetButton(
                                label: 'Conservativo',
                                icon: Icons.shield,
                                isSelected: scenarioName == 'Conservative',
                                color: Colors.blue,
                                compact: true,
                                onTap: () => ref.read(activeScenarioProvider.notifier).selectPreset('conservative'),
                              )),
                              const SizedBox(width: 8),
                              Expanded(child: _PresetButton(
                                label: 'Base',
                                icon: Icons.balance,
                                isSelected: scenarioName == 'Base',
                                color: const Color(0xFF4CAF50),
                                compact: true,
                                onTap: () => ref.read(activeScenarioProvider.notifier).selectPreset('base'),
                              )),
                              const SizedBox(width: 8),
                              Expanded(child: _PresetButton(
                                label: 'Ottimistico',
                                icon: Icons.rocket_launch,
                                isSelected: scenarioName == 'Optimistic',
                                color: Colors.amber.shade700,
                                compact: true,
                                onTap: () => ref.read(activeScenarioProvider.notifier).selectPreset('optimistic'),
                              )),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_expanded) const Spacer(),
                    const _SectionCommsBox(sectionKey: 'scenario'),
                    const SizedBox(width: 8),
                    ScaleTransition(
                      scale: _pulseAnim,
                      child: AnimatedRotation(
                        turns: _expanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: accent.withAlpha(20),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: accent.withAlpha(60)),
                          ),
                          child: Icon(Icons.expand_more, color: accent, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
            ),

            // ── Content (only when expanded) ──
            if (_expanded) ...[
            const SizedBox(height: 10),
            // Preset buttons
            Row(
              children: [
                Expanded(
                  child: _PresetButton(
                    label: 'Conservativo',
                    icon: Icons.shield,
                    isSelected: scenario.name == 'Conservative',
                    color: Colors.blue,
                    onTap: () => ref
                        .read(activeScenarioProvider.notifier)
                        .selectPreset('conservative'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PresetButton(
                    label: 'Base',
                    icon: Icons.balance,
                    isSelected: scenario.name == 'Base',
                    color: const Color(0xFF4CAF50),
                    onTap: () => ref
                        .read(activeScenarioProvider.notifier)
                        .selectPreset('base'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PresetButton(
                    label: 'Ottimistico',
                    icon: Icons.rocket_launch,
                    isSelected: scenario.name == 'Optimistic',
                    color: Colors.amber.shade700,
                    onTap: () => ref
                        .read(activeScenarioProvider.notifier)
                        .selectPreset('optimistic'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Sliders in 2 columns on wide, 1 on narrow
            LayoutBuilder(
              builder: (context, constraints) {
                final sliders = [
                  _ScenarioSlider(
                    label: 'Crescita Utenti',
                    value: scenario.userGrowthRate * 100,
                    min: 5,
                    max: 300,
                    suffix: '%',
                    onChanged: (v) => ref
                        .read(activeScenarioProvider.notifier)
                        .updateUserGrowth(v),
                  ),
                  _ScenarioSlider(
                    label: 'Churn Mensile',
                    value: scenario.monthlyChurn * 100,
                    min: 1,
                    max: 10,
                    suffix: '%',
                    onChanged: (v) => ref
                        .read(activeScenarioProvider.notifier)
                        .updateChurn(v),
                  ),
                  _ScenarioSlider(
                    label: 'Utenti Anno 1',
                    value: scenario.usersYear1.toDouble(),
                    min: 100,
                    max: 5000,
                    suffix: '',
                    divisions: 49,
                    onChanged: (v) => ref
                        .read(activeScenarioProvider.notifier)
                        .updateInitialUsers(v),
                  ),
                  _ScenarioSlider(
                    label: 'ARPU D2C',
                    value: scenario.avgMonthlyPriceD2C,
                    min: 5,
                    max: 50,
                    suffix: '\u20AC',
                    onChanged: (v) => ref
                        .read(activeScenarioProvider.notifier)
                        .updateArpu(v),
                  ),
                  _ScenarioSlider(
                    label: 'CAC D2C',
                    value: scenario.cacD2C,
                    min: 10,
                    max: 100,
                    suffix: '\u20AC',
                    onChanged: (v) => ref
                        .read(activeScenarioProvider.notifier)
                        .updateCac(v),
                  ),
                  _ScenarioSlider(
                    label: 'Contratti B2B/Anno',
                    value: scenario.corporateContractsPerYear.toDouble(),
                    min: 0,
                    max: 50,
                    suffix: '',
                    divisions: 50,
                    onChanged: (v) => ref
                        .read(activeScenarioProvider.notifier)
                        .updateCorporateContracts(v),
                  ),
                  _ScenarioSlider(
                    label: 'Valore Contratto B2B',
                    value: scenario.avgCorporateContractValue,
                    min: 10000,
                    max: 100000,
                    suffix: '\u20AC',
                    divisions: 18,
                    onChanged: (v) => ref
                        .read(activeScenarioProvider.notifier)
                        .updateAvgContractValue(v),
                  ),
                  _ScenarioSlider(
                    label: 'CAC B2B',
                    value: scenario.cacB2B,
                    min: 500,
                    max: 5000,
                    suffix: '\u20AC',
                    divisions: 18,
                    onChanged: (v) => ref
                        .read(activeScenarioProvider.notifier)
                        .updateCacB2B(v),
                  ),
                  _ScenarioSlider(
                    label: 'Costi Fissi/Mese',
                    value: scenario.monthlyFixedCosts,
                    min: 5000,
                    max: 100000,
                    suffix: '\u20AC',
                    divisions: 95,
                    onChanged: (v) => ref
                        .read(activeScenarioProvider.notifier)
                        .updateFixedCosts(v),
                  ),
                  _ScenarioSlider(
                    label: 'Gross Margin D2C',
                    value: scenario.grossMarginD2C * 100,
                    min: 40,
                    max: 90,
                    suffix: '%',
                    onChanged: (v) => ref
                        .read(activeScenarioProvider.notifier)
                        .updateGrossMargin(v),
                  ),
                  _ScenarioSlider(
                    label: 'Gross Margin B2B',
                    value: scenario.grossMarginB2B * 100,
                    min: 40,
                    max: 90,
                    suffix: '%',
                    onChanged: (v) => ref
                        .read(activeScenarioProvider.notifier)
                        .updateGrossMarginB2B(v),
                  ),
                ];

                if (constraints.maxWidth > 700) {
                  // 2 columns
                  final rows = <Widget>[];
                  for (var i = 0; i < sliders.length; i += 2) {
                    rows.add(Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: sliders[i]),
                        const SizedBox(width: 16),
                        if (i + 1 < sliders.length)
                          Expanded(child: sliders[i + 1])
                        else
                          const Expanded(child: SizedBox.shrink()),
                      ],
                    ));
                  }
                  return Column(children: rows);
                }
                return Column(children: sliders);
              },
            ),
            ], // end if (_expanded)
            SizedBox(height: _expanded ? 20 : 8),

            // P&L Table + Summary cards side by side
            LayoutBuilder(
              builder: (context, constraints) {
                final headerStyle = theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: accent,
                  letterSpacing: 0.5,
                );
                final cellStyle = theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                );
                final numFormat = NumberFormat('#,##0');

                final pnlCard = Card(
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: accent.withAlpha(40)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header row with title
                      Container(
                        color: accent.withAlpha(20),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        child: Row(
                          children: [
                            SizedBox(width: 28, child: Text('P/L', style: headerStyle?.copyWith(fontWeight: FontWeight.w800))),
                            Expanded(child: Text('Utenti', style: headerStyle, textAlign: TextAlign.right)),
                            Expanded(child: Text('Rev D2C', style: headerStyle, textAlign: TextAlign.right)),
                            Expanded(child: Text('Rev B2B', style: headerStyle, textAlign: TextAlign.right)),
                            Expanded(child: Text('Totale', style: headerStyle, textAlign: TextAlign.right)),
                            Expanded(child: Text('Costi', style: headerStyle, textAlign: TextAlign.right)),
                            Expanded(child: Text('EBITDA', style: headerStyle, textAlign: TextAlign.right)),
                          ],
                        ),
                      ),
                      // Data rows
                      ...projections.asMap().entries.map((entry) {
                        final int i = entry.key;
                        final YearlyProjection p = entry.value;
                        final isEven = i.isEven;
                        TextStyle? valStyle(double v) => cellStyle?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: v < 0 ? Colors.red : null,
                        );
                        return Container(
                          color: isEven ? Colors.transparent : accent.withAlpha(8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 28,
                                child: Text(
                                  'Y${i + 1}',
                                  style: cellStyle?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: accent,
                                  ),
                                ),
                              ),
                              Expanded(child: Text(numFormat.format(p.endUsers), style: cellStyle, textAlign: TextAlign.right)),
                              Expanded(child: Text(eurFormat.format(p.revenueD2C), style: valStyle(p.revenueD2C), textAlign: TextAlign.right)),
                              Expanded(child: Text(eurFormat.format(p.revenueB2B), style: valStyle(p.revenueB2B), textAlign: TextAlign.right)),
                              Expanded(child: Text(eurFormat.format(p.totalRevenue), style: cellStyle?.copyWith(fontWeight: FontWeight.w600), textAlign: TextAlign.right)),
                              Expanded(child: Text(eurFormat.format(p.opex), style: valStyle(-p.opex), textAlign: TextAlign.right)),
                              Expanded(
                                child: Text(
                                  eurFormat.format(p.ebitda),
                                  style: cellStyle?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: p.ebitda >= 0
                                        ? const Color(0xFF4CAF50)
                                        : Colors.red,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                );

                Widget buildCards() {
                  final metrics = ref.watch(returnMetricsProvider);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(children: [
                        Expanded(child: ScaleOnHover(child: _SummaryCard(
                          title: 'Breakeven',
                          value: breakEvenMonth != null ? '$breakEvenMonth mesi' : 'N/A',
                          icon: Icons.trending_flat,
                          color: Colors.blue,
                        ))),
                        const SizedBox(width: 6),
                        Expanded(child: ScaleOnHover(child: _SummaryCard(
                          title: 'Burn Rate',
                          value: eurFormat.format(SimulatorEngine.burnRate(scenario)),
                          icon: Icons.local_fire_department,
                          color: Colors.orange,
                        ))),
                      ]),
                      const SizedBox(height: 6),
                      Row(children: [
                        Expanded(child: ScaleOnHover(child: _SummaryCard(
                          title: 'Runway',
                          value: '${SimulatorEngine.runwayMonths(scenario, 500000).toStringAsFixed(0)} mesi',
                          icon: Icons.access_time,
                          color: const Color(0xFF4CAF50),
                        ))),
                        const SizedBox(width: 6),
                        Expanded(child: ScaleOnHover(child: _SummaryCard(
                          title: 'Revenue Y5',
                          value: eurFormat.format(
                            projections.isNotEmpty ? projections.last.totalRevenue : 0,
                          ),
                          icon: Icons.euro,
                          color: Colors.purple,
                        ))),
                      ]),
                      const SizedBox(height: 6),
                      Row(children: [
                        Expanded(child: ScaleOnHover(child: _SummaryCard(
                          title: 'MOIC',
                          value: '${metrics.moic.toStringAsFixed(1)}x',
                          icon: Icons.stacked_line_chart,
                          color: const Color(0xFF1565C0),
                        ))),
                        const SizedBox(width: 6),
                        Expanded(child: ScaleOnHover(child: _SummaryCard(
                          title: 'IRR',
                          value: '${(metrics.irr * 100).toStringAsFixed(1)}%',
                          icon: Icons.speed,
                          color: const Color(0xFF6A1B9A),
                        ))),
                        const SizedBox(width: 6),
                        Expanded(child: ScaleOnHover(child: _SummaryCard(
                          title: 'DPI',
                          value: '${metrics.dpi.toStringAsFixed(2)}x',
                          icon: Icons.paid,
                          color: const Color(0xFFE65100),
                        ))),
                      ]),
                    ],
                  );
                }

                if (constraints.maxWidth > 700) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: pnlCard),
                      const SizedBox(width: 12),
                      Expanded(flex: 2, child: buildCards()),
                    ],
                  );
                }
                return Column(
                  children: [
                    pnlCard,
                    const SizedBox(height: 12),
                    buildCards(),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
    );
  }
}

// ═══════════════════════════════════════════════════
// BOX 6: Cap Table
// ═══════════════════════════════════════════════════
class _CapTableBox extends StatefulWidget {
  const _CapTableBox({
    required this.evolution,
    required this.stages,
    required this.eurFormat,
    required this.ref,
    required this.accent,
    this.expandAll,
  });

  final CapTableEvolution evolution;
  final List<CapTableStage> stages;
  final NumberFormat eurFormat;
  final WidgetRef ref;
  final Color accent;
  final bool? expandAll;

  @override
  State<_CapTableBox> createState() => _CapTableBoxState();
}

class _CapTableBoxState extends State<_CapTableBox>
    with SingleTickerProviderStateMixin {
  bool _expanded = true;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void didUpdateWidget(covariant _CapTableBox old) {
    super.didUpdateWidget(old);
    if (widget.expandAll != null && widget.expandAll != old.expandAll) {
      setState(() => _expanded = widget.expandAll!);
    }
  }

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Widget _capChip(String label, Color color, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(label,
          style: theme.textTheme.labelSmall
              ?.copyWith(color: color, fontWeight: FontWeight.w600)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = widget.accent;
    final evolution = widget.evolution;
    final stages = widget.stages;
    final eurFormat = widget.eurFormat;
    final ref = widget.ref;

    // Dilution
    final firstHolding = stages.isNotEmpty
        ? (stages.first.percentFor('Holding') ?? 100)
        : 100.0;
    final lastHolding = stages.length > 1
        ? (stages.last.percentFor('Holding') ?? 100)
        : firstHolding;
    final dilution = firstHolding - lastHolding;

    return AnimatedSize(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: accent.withAlpha(60)),
        ),
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: EdgeInsets.all(_expanded ? 16 : 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Custom header ──
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              behavior: HitTestBehavior.opaque,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [accent, accent.withValues(alpha: 0.7)]),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: const Icon(Icons.pie_chart, color: Colors.white, size: 13),
                  ),
                  const SizedBox(width: 10),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text('Cap Table Evolution', style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold, color: accent, letterSpacing: 0.3,
                    )),
                  ),
                  const SizedBox(width: 16),
                  if (!_expanded) Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16, right: 8),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        alignment: WrapAlignment.center,
                        children: [
                          _capChip('Seed Raise ${eurFormat.format(evolution.seedRaise)}', accent, theme),
                          _capChip('Seed Pre ${eurFormat.format(evolution.seedPreMoney)}', accent, theme),
                          _capChip('Series A ${eurFormat.format(evolution.seriesARaise)}', const Color(0xFF7E57C2), theme),
                          _capChip('SerA Pre ${eurFormat.format(evolution.seriesAPreMoney)}', const Color(0xFF7E57C2), theme),
                          _capChip('ESOP ${evolution.esopPercent.toStringAsFixed(1)}%', Colors.orange.shade700, theme),
                        ],
                      ),
                    ),
                  ),
                  if (_expanded) const Spacer(),
                  const _SectionCommsBox(sectionKey: 'cap-table'),
                  const SizedBox(width: 8),
                  ScaleTransition(
                    scale: _pulseAnim,
                    child: AnimatedRotation(
                      turns: _expanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: accent.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: accent.withAlpha(60)),
                        ),
                        child: Icon(Icons.expand_more, color: accent, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: _expanded ? 10 : 8),

            // ── Collapsible: sliders + dilution warning ──
            if (_expanded) ...[
              // Round sliders in 2 columns
              LayoutBuilder(
                builder: (context, constraints) {
                  final sliders = [
                    _CapSlider(
                      label: 'Seed Raise',
                      value: evolution.seedRaise,
                      min: 1000000,
                      max: 5000000,
                      eurFormat: eurFormat,
                      onChanged: (v) => ref
                          .read(capTableEvolutionProvider.notifier)
                          .updateSeedRaise(v),
                    ),
                    _CapSlider(
                      label: 'Seed Pre-Money',
                      value: evolution.seedPreMoney,
                      min: 5000000,
                      max: 20000000,
                      eurFormat: eurFormat,
                      onChanged: (v) => ref
                          .read(capTableEvolutionProvider.notifier)
                          .updateSeedPreMoney(v),
                    ),
                    _CapSlider(
                      label: 'Series A Raise',
                      value: evolution.seriesARaise,
                      min: 3000000,
                      max: 15000000,
                      eurFormat: eurFormat,
                      onChanged: (v) => ref
                          .read(capTableEvolutionProvider.notifier)
                          .updateSeriesARaise(v),
                    ),
                    _CapSlider(
                      label: 'Series A Pre-Money',
                      value: evolution.seriesAPreMoney,
                      min: 15000000,
                      max: 80000000,
                      eurFormat: eurFormat,
                      onChanged: (v) => ref
                          .read(capTableEvolutionProvider.notifier)
                          .updateSeriesAPreMoney(v),
                    ),
                  ];

                  final esopSlider = _CapSlider(
                    label: 'ESOP Pool',
                    value: evolution.esopPercent,
                    min: 0,
                    max: 15,
                    eurFormat: NumberFormat('##0.0%'),
                    suffix: '%',
                    onChanged: (v) => ref
                        .read(capTableEvolutionProvider.notifier)
                        .updateEsopPercent(v),
                  );

                  if (constraints.maxWidth > 700) {
                    return Column(
                      children: [
                        Row(children: [
                          Expanded(child: sliders[0]),
                          const SizedBox(width: 16),
                          Expanded(child: sliders[1]),
                        ]),
                        Row(children: [
                          Expanded(child: sliders[2]),
                          const SizedBox(width: 16),
                          Expanded(child: sliders[3]),
                        ]),
                        Row(children: [
                          Expanded(child: esopSlider),
                          const SizedBox(width: 16),
                          const Expanded(child: SizedBox.shrink()),
                        ]),
                      ],
                    );
                  }
                  return Column(children: [...sliders, esopSlider]);
                },
              ),

              // Dilution warning
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.red.withAlpha(15),
                  border: Border.all(color: Colors.red.withAlpha(40)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber, color: Colors.red[400], size: 20),
                    const SizedBox(width: 12),
                    Text(
                      'Diluizione Fondatori: ',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${dilution.toStringAsFixed(1)}%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.red[600],
                      ),
                    ),
                    Text(
                      '  (100% → ${lastHolding.toStringAsFixed(1)}%)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Stage cards — always visible
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 800) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: stages
                        .map((stage) => Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: _CapStageCard(stage: stage),
                              ),
                            ))
                        .toList(),
                  );
                }
                return Column(
                  children: stages
                      .map((stage) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _CapStageCard(stage: stage),
                          ))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _MiniDonut extends StatelessWidget {
  const _MiniDonut({
    required this.label,
    required this.value,
    required this.percent,
    required this.color,
  });

  final String label;
  final String value;
  final double percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clamped = percent.clamp(0.0, 1.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: CustomPaint(
            painter: _DonutPainter(percent: clamped, color: color),
            child: Center(
              child: Text(
                '${(clamped * 100).round()}',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 9,
                  color: color,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(value,
            style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700, fontSize: 9, color: color)),
        Text(label,
            style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 8, color: Colors.grey[500])),
      ],
    );
  }
}

class _DonutSegment {
  const _DonutSegment({required this.percent, required this.color});
  final double percent;
  final Color color;
}

class _MultiDonutPainter extends CustomPainter {
  _MultiDonutPainter({required this.segments});

  final List<_DonutSegment> segments;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    const strokeWidth = 14.0;
    const gap = 0.03; // small gap between segments in radians

    // Background track
    final bgPaint = Paint()
      ..color = Colors.grey.withAlpha(25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    double startAngle = -1.5708; // -π/2 (top)
    final totalPercent = segments.fold<double>(0, (s, e) => s + e.percent);
    if (totalPercent <= 0) return;

    for (final seg in segments) {
      final sweepAngle = (seg.percent / totalPercent) * 6.2832 - gap;
      if (sweepAngle <= 0) continue;
      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle + gap;
    }
  }

  @override
  bool shouldRepaint(_MultiDonutPainter oldDelegate) => true;
}

class _DonutLabel {
  const _DonutLabel({required this.name, required this.percentText, this.shortValue = ''});
  final String name;
  final String percentText;
  final String shortValue; // e.g. "2.5M", "100K"

  static String formatShort(double value) {
    if (value <= 0) return '';
    if (value >= 1000000) {
      final m = value / 1000000;
      return m >= 10 ? '${m.round()}M' : '${m.toStringAsFixed(1)}M';
    }
    if (value >= 1000) {
      final k = value / 1000;
      return k >= 10 ? '${k.round()}K' : '${k.toStringAsFixed(1)}K';
    }
    return value.round().toString();
  }
}

class _LabeledDonutPainter extends CustomPainter {
  _LabeledDonutPainter({
    required this.segments,
    required this.labels,
    required this.brightness,
  });

  final List<_DonutSegment> segments;
  final List<_DonutLabel> labels;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const donutRadius = 48.0;
    const strokeWidth = 21.0;
    const gap = 0.04;

    // Background track
    final bgPaint = Paint()
      ..color = Colors.grey.withAlpha(25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, donutRadius, bgPaint);

    final totalPercent = segments.fold<double>(0, (s, e) => s + e.percent);
    if (totalPercent <= 0) return;

    // Draw arcs and collect midpoint angles
    double startAngle = -1.5708; // -π/2 (top)
    final midAngles = <double>[];

    for (final seg in segments) {
      final sweepAngle = (seg.percent / totalPercent) * 6.2832 - gap;
      if (sweepAngle <= 0) {
        midAngles.add(startAngle);
        startAngle += gap;
        continue;
      }
      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: donutRadius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      midAngles.add(startAngle + sweepAngle / 2);
      startAngle += sweepAngle + gap;
    }

    // Draw percent labels INSIDE the donut arcs
    for (int i = 0; i < segments.length; i++) {
      if (segments[i].percent < 5) continue; // only show % if segment big enough
      final angle = midAngles[i];
      final labelPos = Offset(
        center.dx + donutRadius * _cos(angle),
        center.dy + donutRadius * _sin(angle),
      );
      final pctPainter = TextPainter(
        text: TextSpan(
          text: '${segments[i].percent.round()}%',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      pctPainter.paint(canvas, Offset(
        labelPos.dx - pctPainter.width / 2,
        labelPos.dy - pctPainter.height / 2,
      ));
    }

    // Draw leader lines + callout labels
    const leaderStart = donutRadius + strokeWidth / 2 + 3;
    const leaderEnd = donutRadius + strokeWidth / 2 + 16;
    final maxLabelW = size.width / 2 - leaderEnd - 16;

    for (int i = 0; i < segments.length && i < labels.length; i++) {
      if (segments[i].percent < 0.5) continue;
      final angle = midAngles[i];
      final cos = _cos(angle);
      final sin = _sin(angle);

      final p1 = Offset(center.dx + leaderStart * cos, center.dy + leaderStart * sin);
      final p2 = Offset(center.dx + leaderEnd * cos, center.dy + leaderEnd * sin);
      final isRight = cos >= 0;
      final p3 = Offset(isRight ? p2.dx + 12 : p2.dx - 12, p2.dy);

      final linePaint = Paint()
        ..color = segments[i].color.withAlpha(160)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      canvas.drawLine(p1, p2, linePaint);
      canvas.drawLine(p2, p3, linePaint);
      canvas.drawCircle(p1, 2, Paint()..color = segments[i].color);

      // Name — bold, colored, no truncation
      final namePainter = TextPainter(
        text: TextSpan(
          text: labels[i].name,
          style: TextStyle(
            color: segments[i].color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 2,
      )..layout(maxWidth: maxLabelW.clamp(50, 250));

      // Short value underneath (e.g. "2.5M")
      final hasValue = labels[i].shortValue.isNotEmpty;
      final valPainter = hasValue ? (TextPainter(
        text: TextSpan(
          text: '€${labels[i].shortValue}',
          style: TextStyle(
            color: segments[i].color.withAlpha(180),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout()) : null;

      final nameY = p3.dy - (hasValue ? namePainter.height + 1 : namePainter.height / 2);
      if (isRight) {
        namePainter.paint(canvas, Offset(p3.dx + 3, nameY));
        valPainter?.paint(canvas, Offset(p3.dx + 3, nameY + namePainter.height + 1));
      } else {
        namePainter.paint(canvas, Offset(p3.dx - 3 - namePainter.width, nameY));
        valPainter?.paint(canvas, Offset(p3.dx - 3 - (valPainter.width), nameY + namePainter.height + 1));
      }
    }
  }

  static double _cos(double radians) => math.cos(radians);
  static double _sin(double radians) => math.sin(radians);

  @override
  bool shouldRepaint(_LabeledDonutPainter oldDelegate) => true;
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.percent, required this.color});

  final double percent;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;
    const strokeWidth = 4.0;

    // Background track
    final bgPaint = Paint()
      ..color = color.withAlpha(30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    // Foreground arc
    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    const startAngle = -1.5708; // -π/2 (top)
    final sweepAngle = 6.2832 * percent; // 2π * percent
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) =>
      oldDelegate.percent != percent || oldDelegate.color != color;
}

class _CapSlider extends StatelessWidget {
  const _CapSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.eurFormat,
    required this.onChanged,
    this.suffix,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final NumberFormat eurFormat;
  final ValueChanged<double> onChanged;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayValue = suffix != null
        ? '${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1)}$suffix'
        : eurFormat.format(value);
    final divs = suffix != null
        ? (max - min).round().clamp(1, 100)
        : ((max - min) / 50000).round().clamp(1, 200);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: Colors.grey[600])),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 3,
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape:
                    const RoundSliderOverlayShape(overlayRadius: 14),
              ),
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                divisions: divs,
                onChanged: onChanged,
              ),
            ),
          ),
          SizedBox(
            width: 70,
            child: Text(
              displayValue,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _CapStageCard extends StatelessWidget {
  const _CapStageCard({required this.stage});

  final CapTableStage stage;

  static const _stageColors = [
    Color(0xFF4CAF50),  // Holding — green
    Color(0xFF2196F3),  // Fondo Equity / Fondo Pre-Seed — blue
    Color(0xFFFF9800),  // Fondo Conv. — orange
    Color(0xFF78909C),  // Investitori Seed — blue grey
    Color(0xFFE91E63),  // Investitori Series A — pink
    Color(0xFF9C27B0),  // ESOP — purple (last = between SerA and Holding in circle)
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final segments = stage.entries.asMap().entries.map((entry) {
      final i = entry.key;
      final e = entry.value;
      return _DonutSegment(
        percent: e.percent,
        color: _stageColors[i % _stageColors.length],
      );
    }).toList();

    final labels = stage.entries.asMap().entries.map((entry) {
      final e = entry.value;
      final eurValue = stage.postMoneyValuation > 0
          ? stage.postMoneyValuation * e.percent / 100
          : 0.0;
      return _DonutLabel(
        name: e.name,
        percentText: '${e.percent.toStringAsFixed(1)}%',
        shortValue: _DonutLabel.formatShort(eurValue),
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stage.stageName,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          // Donut chart with callout labels
          SizedBox(
            width: double.infinity,
            height: 180,
            child: CustomPaint(
              painter: _LabeledDonutPainter(
                segments: segments,
                labels: labels,
                brightness: theme.brightness,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Text.rich(TextSpan(children: [
        TextSpan(text: '$label ', style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
        TextSpan(text: value, style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w800)),
      ])),
    );
  }
}

class _MetricBadge extends StatelessWidget {
  const _MetricBadge({required this.icon, required this.label, required this.value, required this.color});
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: TextStyle(fontSize: 9, color: color.withValues(alpha: 0.7), fontWeight: FontWeight.w500, height: 1)),
              Text(value, style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w800, height: 1.2)),
            ],
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// BOX 8: Sensitivity Analysis
// ═══════════════════════════════════════════════════
class _SensitivityBox extends StatefulWidget {
  const _SensitivityBox({required this.accent, required this.ref});
  final Color accent;
  final WidgetRef ref;

  @override
  State<_SensitivityBox> createState() => _SensitivityBoxState();
}

class _SensitivityBoxState extends State<_SensitivityBox> {
  static const _variableKeys = {
    'Churn': 'churn',
    'Growth': 'growth',
    'CAC': 'cac',
    'Price': 'price',
    'Exit Multiple': 'exit_multiple',
    'Exit Year': 'exit_year',
    'Gross Margin': 'gross_margin',
  };
  static const _variables = ['Churn', 'Growth', 'CAC', 'Price', 'Exit Multiple', 'Exit Year', 'Gross Margin'];
  String _xVar = 'Growth';
  String _yVar = 'Exit Multiple';

  static const _varValues = <String, List<double>>{
    'churn': [0.01, 0.02, 0.03, 0.04, 0.05, 0.07, 0.10],
    'growth': [0.50, 0.80, 1.00, 1.50, 2.00, 2.50, 3.00],
    'cac': [15, 25, 35, 45, 55, 70, 90],
    'price': [8, 12, 18, 25, 32, 40, 50],
    'exit_multiple': [3, 5, 7, 10, 12, 15, 20],
    'exit_year': [3, 4, 5, 6, 7, 8, 10],
    'gross_margin': [0.40, 0.50, 0.55, 0.60, 0.65, 0.70, 0.80],
  };

  List<List<double>> _computeMatrix() {
    final ref = widget.ref;
    final scenario = ref.read(activeScenarioProvider);
    final dealConfig = ref.read(dealConfigProvider);
    final convParams = ref.read(convertibleParamsProvider);
    final exitParams = ref.read(exitParamsProvider);
    final capStages = ref.read(capTableStagesProvider);
    final capPercents = <String, double>{};
    if (capStages.isNotEmpty) {
      for (final e in capStages.last.entries) {
        final key = e.name.startsWith('Fondo Pre-Seed') ? 'Fondo Pre-Seed' : e.name;
        capPercents[key] = (capPercents[key] ?? 0) + e.percent;
      }
    }

    final xKey = _variableKeys[_xVar]!;
    final yKey = _variableKeys[_yVar]!;

    return SimulatorEngine.sensitivityMatrix(
      baseScenario: scenario,
      dealConfig: dealConfig,
      convertibleParams: convParams,
      exitParams: exitParams,
      varX: xKey,
      varY: yKey,
      valuesX: _varValues[xKey]!,
      valuesY: _varValues[yKey]!.reversed.toList(),
      capTablePercents: capPercents,
    );
  }

  List<String> get _xLabels {
    switch (_xVar) {
      case 'Churn': return ['1%','2%','3%','4%','5%','7%','10%'];
      case 'Growth': return ['50%','80%','100%','150%','200%','250%','300%'];
      case 'CAC': return ['\u20AC15','\u20AC25','\u20AC35','\u20AC45','\u20AC55','\u20AC70','\u20AC90'];
      case 'Price': return ['\u20AC8','\u20AC12','\u20AC18','\u20AC25','\u20AC32','\u20AC40','\u20AC50'];
      case 'Exit Multiple': return ['3x','5x','7x','10x','12x','15x','20x'];
      case 'Exit Year': return ['Y3','Y4','Y5','Y6','Y7','Y8','Y10'];
      case 'Gross Margin': return ['40%','50%','55%','60%','65%','70%','80%'];
      default: return List.generate(7, (i) => '${i + 1}');
    }
  }

  List<String> get _yLabels {
    switch (_yVar) {
      case 'Churn': return ['10%','7%','5%','4%','3%','2%','1%'];
      case 'Growth': return ['300%','250%','200%','150%','100%','80%','50%'];
      case 'CAC': return ['\u20AC90','\u20AC70','\u20AC55','\u20AC45','\u20AC35','\u20AC25','\u20AC15'];
      case 'Price': return ['\u20AC50','\u20AC40','\u20AC32','\u20AC25','\u20AC18','\u20AC12','\u20AC8'];
      case 'Exit Multiple': return ['20x','15x','12x','10x','7x','5x','3x'];
      case 'Exit Year': return ['Y10','Y8','Y7','Y6','Y5','Y4','Y3'];
      case 'Gross Margin': return ['80%','70%','65%','60%','55%','50%','40%'];
      default: return List.generate(7, (i) => '${7 - i}');
    }
  }

  Color _moicColor(double m) {
    if (m < 2) return const Color(0xFFEF5350);
    if (m < 4) return const Color(0xFFFF7043);
    if (m < 6) return const Color(0xFFFFB74D);
    if (m < 8) return const Color(0xFFFFD54F);
    if (m < 10) return const Color(0xFFAED581);
    if (m < 13) return const Color(0xFF66BB6A);
    return const Color(0xFF43A047);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = widget.accent;
    final matrix = _computeMatrix();
    final yLabels = _yLabels;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withAlpha(60)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [accent, accent.withValues(alpha: 0.7)]),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Icon(Icons.grid_on, color: Colors.white, size: 13),
                  ),
                  const SizedBox(width: 10),
                  Text('Sensitivity', style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold, color: accent, letterSpacing: 0.3,
                  )),
                  const Spacer(),
                  const _SectionCommsBox(sectionKey: 'sensitivity'),
                  const SizedBox(width: 12),
                  Text('X', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: accent)),
                  const SizedBox(width: 4),
                  _CompactAxisDropdown(
                    value: _xVar,
                    items: _variables.where((v) => v != _yVar).toList(),
                    accent: accent,
                    onChanged: (v) => setState(() => _xVar = v),
                  ),
                  const SizedBox(width: 12),
                  Text('Y', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: accent)),
                  const SizedBox(width: 4),
                  _CompactAxisDropdown(
                    value: _yVar,
                    items: _variables.where((v) => v != _xVar).toList(),
                    accent: accent,
                    onChanged: (v) => setState(() => _yVar = v),
                  ),
                ],
              ),
            ),
            // Heatmap — full width
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  children: [
                    const SizedBox(width: 40),
                    ..._xLabels.map((l) => Expanded(
                      child: Text(l, style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600), textAlign: TextAlign.center),
                    )),
                  ],
                ),
                const SizedBox(height: 2),
                ...matrix.asMap().entries.map((re) {
                  final ri = re.key;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Row(children: [
                      SizedBox(width: 40, child: Text(yLabels[ri], style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600))),
                      ...re.value.map((m) => Expanded(
                        child: Container(
                          height: 27,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(color: _moicColor(m), borderRadius: BorderRadius.circular(4)),
                          alignment: Alignment.center,
                          child: Text('${m.toStringAsFixed(1)}x', style: TextStyle(
                            color: m < 4 ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w700, fontSize: 11,
                          )),
                        ),
                      )),
                    ]),
                  );
                }),
                const SizedBox(height: 6),
                // Legend
                Row(
                  children: [
                    const SizedBox(width: 40),
                    Expanded(child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      alignment: WrapAlignment.center,
                      children: const [
                        _LegendDot(color: Color(0xFFEF5350), label: '<2x'),
                        _LegendDot(color: Color(0xFFFF7043), label: '2-4x'),
                        _LegendDot(color: Color(0xFFFFB74D), label: '4-6x'),
                        _LegendDot(color: Color(0xFFFFD54F), label: '6-8x'),
                        _LegendDot(color: Color(0xFFAED581), label: '8-10x'),
                        _LegendDot(color: Color(0xFF66BB6A), label: '10-13x'),
                        _LegendDot(color: Color(0xFF43A047), label: '>13x'),
                      ],
                    )),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 3),
      Text(label, style: Theme.of(context).textTheme.labelSmall),
    ]);
  }
}

// ═══════════════════════════════════════════════════
// BOX 9: Exit Simulator
// ═══════════════════════════════════════════════════
class _ExitSimulatorBox extends StatelessWidget {
  const _ExitSimulatorBox({
    required this.exitParams,
    required this.valuations,
    required this.eurFormat,
    required this.ref,
    required this.accent,
  });

  final ExitParams exitParams;
  final List<ExitValuation> valuations;
  final NumberFormat eurFormat;
  final WidgetRef ref;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // ── Left column: Exit Mode + Anno + Liq Pref + Founder Bonus ──
    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Exit Mode selector
        _ExitModeSelector(exitParams: exitParams, accent: accent, ref: ref),
        const SizedBox(height: 6),
        // Mode-specific panel
        _ExitModePanel(exitParams: exitParams, accent: accent, ref: ref),
        const SizedBox(height: 6),
        // Anno di Exit minibox
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: accent.withAlpha(10),
            border: Border.all(color: accent.withAlpha(45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.calendar_today, size: 13, color: accent),
                    const SizedBox(width: 5),
                    Text('Anno di Exit', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: accent)),
                  ]),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: accent.withAlpha(25), borderRadius: BorderRadius.circular(12)),
                    child: Text('Y${exitParams.exitYear}', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800, color: accent)),
                  ),
                ],
              ),
              SliderTheme(
                data: SliderThemeData(
                  trackHeight: 2,
                  activeTrackColor: accent,
                  inactiveTrackColor: accent.withAlpha(40),
                  thumbColor: accent,
                  overlayColor: accent.withAlpha(30),
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                ),
                child: Slider(
                  value: exitParams.exitYear.toDouble(),
                  min: 3, max: 7, divisions: 4,
                  onChanged: (v) => ref.read(exitParamsProvider.notifier).updateExitYear(v.round()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        // Liq Pref minibox
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: accent.withAlpha(10),
            border: Border.all(color: accent.withAlpha(45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.shield, size: 13, color: accent),
                const SizedBox(width: 5),
                Text('Liquidation Preference', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: accent)),
              ]),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [1.0, 1.5, 2.0].map((v) {
                  final sel = exitParams.liquidationPreference == v;
                  return ChoiceChip(
                    label: Text('${v == 1.0 ? '1' : v}x'),
                    selected: sel,
                    onSelected: (_) => ref.read(exitParamsProvider.notifier).updateLiquidationPreference(v),
                    selectedColor: accent.withAlpha(40),
                    backgroundColor: Colors.transparent,
                    side: BorderSide(color: sel ? accent : accent.withAlpha(60)),
                    labelStyle: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: sel ? FontWeight.w800 : FontWeight.w500,
                      color: accent,
                    ),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                    showCheckmark: false,
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        // Founder Bonus
        _CompactOptionTile(
          title: 'Founder Bonus',
          subtitle: 'Bonus ai founder sopra soglia',
          icon: Icons.card_giftcard,
          enabled: exitParams.founderBonusEnabled,
          onToggle: (v) => ref.read(exitParamsProvider.notifier).toggleFounderBonus(v),
          accentColor: accent,
          extraWidgets: [
            _CompactSlider(
              label: 'Percentuale Bonus',
              displayValue: '${(exitParams.founderBonusPercent * 100).toStringAsFixed(1)}%',
              value: (exitParams.founderBonusPercent * 100).clamp(0.5, 10),
              min: 0.5,
              max: 10,
              divisions: 19,
              minLabel: '0.5%',
              maxLabel: '10%',
              accent: accent,
              onChanged: (v) => ref.read(exitParamsProvider.notifier).updateFounderBonusPercent(v / 100),
            ),
          ],
        ),
      ],
    );

    // ── Right column: Valuation method cards ──
    final rightColumn = Column(
      children: [
        _ValuationMethodCard(
          icon: Icons.trending_up,
          label: 'ARR Multiple',
          eurValue: valuations.isNotEmpty ? eurFormat.format(valuations[0].value) : '—',
          baseMetric: valuations.isNotEmpty ? eurFormat.format(valuations[0].baseMetric) : '—',
          multiple: exitParams.arrMultiple,
          min: 1, max: 15, divisions: 28,
          accent: accent,
          selected: exitParams.primaryMethod == ExitMethod.arr,
          onSelect: () => ref.read(exitParamsProvider.notifier).updatePrimaryMethod(ExitMethod.arr),
          onChanged: (v) => ref.read(exitParamsProvider.notifier).updateArrMultiple(v),
        ),
        const SizedBox(height: 6),
        _ValuationMethodCard(
          icon: Icons.account_balance_wallet,
          label: 'EBITDA Multiple',
          eurValue: valuations.length > 1 ? eurFormat.format(valuations[1].value) : '—',
          baseMetric: valuations.length > 1 ? eurFormat.format(valuations[1].baseMetric) : '—',
          multiple: exitParams.ebitdaMultiple,
          min: 3, max: 30, divisions: 54,
          accent: accent,
          selected: exitParams.primaryMethod == ExitMethod.ebitda,
          onSelect: () => ref.read(exitParamsProvider.notifier).updatePrimaryMethod(ExitMethod.ebitda),
          onChanged: (v) => ref.read(exitParamsProvider.notifier).updateEbitdaMultiple(v),
        ),
        const SizedBox(height: 6),
        _ValuationMethodCard(
          icon: Icons.show_chart,
          label: 'Revenue Multiple',
          eurValue: valuations.length > 2 ? eurFormat.format(valuations[2].value) : '—',
          baseMetric: valuations.length > 2 ? eurFormat.format(valuations[2].baseMetric) : '—',
          multiple: exitParams.revenueMultiple,
          min: 1, max: 10, divisions: 18,
          accent: accent,
          selected: exitParams.primaryMethod == ExitMethod.revenue,
          onSelect: () => ref.read(exitParamsProvider.notifier).updatePrimaryMethod(ExitMethod.revenue),
          onChanged: (v) => ref.read(exitParamsProvider.notifier).updateRevenueMultiple(v),
        ),
      ],
    );

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withAlpha(60)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormSectionHeader(
              title: 'Exit Simulator',
              icon: Icons.exit_to_app,
              gradientColors: [accent, accent],
              titleColor: accent,
              trailing: const _SectionCommsBox(sectionKey: 'exit'),
            ),
            leftColumn,
            const SizedBox(height: 8),
            rightColumn,
          ],
        ),
      ),
    );
  }
}

class _ExitModeSelector extends StatelessWidget {
  const _ExitModeSelector({required this.exitParams, required this.accent, required this.ref});
  final ExitParams exitParams;
  final Color accent;
  final WidgetRef ref;

  static const _modes = [
    (ExitMode.strategicAcquisition, Icons.handshake, 'Acquisizione'),
    (ExitMode.secondarySale, Icons.swap_horiz, 'Secondary'),
    (ExitMode.ipo, Icons.public, 'IPO'),
    (ExitMode.managementBuyback, Icons.person_outline, 'Buyback'),
    (ExitMode.liquidation, Icons.warning_amber, 'Liquidaz.'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: accent.withAlpha(10),
        border: Border.all(color: accent.withAlpha(45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.route, size: 13, color: accent),
            const SizedBox(width: 5),
            Text('Modalità di Exit', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: accent)),
          ]),
          const SizedBox(height: 6),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: _modes.map((m) {
              final sel = exitParams.exitMode == m.$1;
              return ChoiceChip(
                avatar: Icon(m.$2, size: 13, color: sel ? Colors.white : accent),
                label: Text(m.$3),
                selected: sel,
                onSelected: (_) => ref.read(exitParamsProvider.notifier).updateExitMode(m.$1),
                selectedColor: accent,
                backgroundColor: Colors.transparent,
                side: BorderSide(color: sel ? accent : accent.withAlpha(60)),
                labelStyle: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                  color: sel ? Colors.white : accent,
                  fontSize: 10,
                ),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                showCheckmark: false,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ExitModePanel extends StatelessWidget {
  const _ExitModePanel({required this.exitParams, required this.accent, required this.ref});
  final ExitParams exitParams;
  final Color accent;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notifier = ref.read(exitParamsProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: accent.withAlpha(8),
        border: Border.all(color: accent.withAlpha(35)),
      ),
      child: switch (exitParams.exitMode) {
        ExitMode.strategicAcquisition => _buildAcquisition(theme, notifier),
        ExitMode.secondarySale => _buildSecondary(theme, notifier),
        ExitMode.ipo => _buildIpo(theme, notifier),
        ExitMode.managementBuyback => _buildBuyback(theme, notifier),
        ExitMode.liquidation => _buildLiquidation(theme, notifier),
      },
    );
  }

  Widget _buildAcquisition(ThemeData theme, ExitParamsNotifier notifier) {
    const types = [
      (AcquirerType.strategicCorporate, Icons.business, 'Strategic Corp', '3-5x rev'),
      (AcquirerType.techPlatform, Icons.devices, 'Tech/Platform', '5-8x rev'),
      (AcquirerType.impactPlatform, Icons.eco, 'Impact/ESG', '4-6x rev'),
      (AcquirerType.privateEquity, Icons.account_balance, 'Private Equity', '8-12x EBITDA'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tipo Acquirente', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: accent)),
        const SizedBox(height: 6),
        ...types.map((t) {
          final sel = exitParams.acquirerType == t.$1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => notifier.updateAcquirerType(t.$1),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: sel ? accent.withAlpha(25) : Colors.transparent,
                  border: Border.all(color: sel ? accent : accent.withAlpha(40)),
                ),
                child: Row(children: [
                  Icon(t.$2, size: 14, color: sel ? accent : Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(child: Text(t.$3, style: TextStyle(fontSize: 11, fontWeight: sel ? FontWeight.w700 : FontWeight.w500, color: sel ? accent : Colors.grey[700]))),
                  Text(t.$4, style: TextStyle(fontSize: 9, color: accent.withAlpha(180), fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSecondary(ThemeData theme, ExitParamsNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Round di Vendita', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: accent)),
        const SizedBox(height: 4),
        Wrap(spacing: 6, children: ['seed', 'seriesA', 'seriesB'].map((r) {
          final sel = exitParams.secondaryRound == r;
          final label = switch (r) { 'seed' => 'Seed', 'seriesA' => 'Series A', _ => 'Series B' };
          return ChoiceChip(
            label: Text(label),
            selected: sel,
            onSelected: (_) => notifier.updateSecondaryRound(r),
            selectedColor: accent.withAlpha(40),
            backgroundColor: Colors.transparent,
            side: BorderSide(color: sel ? accent : accent.withAlpha(60)),
            labelStyle: TextStyle(fontSize: 10, fontWeight: sel ? FontWeight.w700 : FontWeight.w500, color: accent),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            showCheckmark: false,
          );
        }).toList()),
        const SizedBox(height: 8),
        Text('Sconto NAV: ${(exitParams.secondaryDiscount * 100).toStringAsFixed(0)}%', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: accent)),
        SliderTheme(
          data: SliderThemeData(trackHeight: 2, activeTrackColor: accent, inactiveTrackColor: accent.withAlpha(40), thumbColor: accent, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6)),
          child: Slider(value: exitParams.secondaryDiscount, min: 0.10, max: 0.30, divisions: 20, onChanged: (v) => notifier.updateSecondaryDiscount(v)),
        ),
      ],
    );
  }

  Widget _buildIpo(ThemeData theme, ExitParamsNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Mercato', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: accent)),
        const SizedBox(height: 4),
        Wrap(spacing: 6, children: [
          ('euronextGrowth', 'Euronext Growth'),
          ('euronextAmsterdam', 'Euronext AMS'),
          ('londonAim', 'London AIM'),
        ].map((m) {
          final sel = exitParams.ipoMarket == m.$1;
          return ChoiceChip(
            label: Text(m.$2),
            selected: sel,
            onSelected: (_) => notifier.updateIpoMarket(m.$1),
            selectedColor: accent.withAlpha(40),
            backgroundColor: Colors.transparent,
            side: BorderSide(color: sel ? accent : accent.withAlpha(60)),
            labelStyle: TextStyle(fontSize: 10, fontWeight: sel ? FontWeight.w700 : FontWeight.w500, color: accent),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            showCheckmark: false,
          );
        }).toList()),
        const SizedBox(height: 8),
        Text('Flottante: ${(exitParams.ipoFlottante * 100).toStringAsFixed(0)}%', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: accent)),
        SliderTheme(
          data: SliderThemeData(trackHeight: 2, activeTrackColor: accent, inactiveTrackColor: accent.withAlpha(40), thumbColor: accent, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6)),
          child: Slider(value: exitParams.ipoFlottante, min: 0.25, max: 0.35, divisions: 10, onChanged: (v) => notifier.updateIpoFlottante(v)),
        ),
        Text('Lock-up: ${exitParams.ipoLockupMonths} mesi', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: accent)),
        SliderTheme(
          data: SliderThemeData(trackHeight: 2, activeTrackColor: accent, inactiveTrackColor: accent.withAlpha(40), thumbColor: accent, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6)),
          child: Slider(value: exitParams.ipoLockupMonths.toDouble(), min: 6, max: 12, divisions: 6, onChanged: (v) => notifier.updateIpoLockupMonths(v.round())),
        ),
      ],
    );
  }

  Widget _buildBuyback(ThemeData theme, ExitParamsNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Anno Buyback: Y${exitParams.buybackYear}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: accent)),
        SliderTheme(
          data: SliderThemeData(trackHeight: 2, activeTrackColor: accent, inactiveTrackColor: accent.withAlpha(40), thumbColor: accent, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6)),
          child: Slider(value: exitParams.buybackYear.toDouble(), min: 3, max: 7, divisions: 4, onChanged: (v) => notifier.updateBuybackYear(v.round())),
        ),
        const SizedBox(height: 4),
        Text('Rate di Pagamento', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: accent)),
        const SizedBox(height: 4),
        Wrap(spacing: 6, children: [1, 2, 3].map((v) {
          final sel = exitParams.buybackInstallments == v;
          return ChoiceChip(
            label: Text(v == 1 ? 'Unica' : '$v rate'),
            selected: sel,
            onSelected: (_) => notifier.updateBuybackInstallments(v),
            selectedColor: accent.withAlpha(40),
            backgroundColor: Colors.transparent,
            side: BorderSide(color: sel ? accent : accent.withAlpha(60)),
            labelStyle: TextStyle(fontSize: 10, fontWeight: sel ? FontWeight.w700 : FontWeight.w500, color: accent),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            showCheckmark: false,
          );
        }).toList()),
      ],
    );
  }

  Widget _buildLiquidation(ThemeData theme, ExitParamsNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Recovery Asset: ${(exitParams.liquidationAssetRecovery * 100).toStringAsFixed(0)}%', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: accent)),
        const SizedBox(height: 2),
        Text('Cassa residua + IP + stock prodotti', style: TextStyle(fontSize: 9, color: Colors.grey[500])),
        SliderTheme(
          data: SliderThemeData(trackHeight: 2, activeTrackColor: accent, inactiveTrackColor: accent.withAlpha(40), thumbColor: accent, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6)),
          child: Slider(value: exitParams.liquidationAssetRecovery, min: 0.05, max: 0.40, divisions: 35, onChanged: (v) => notifier.updateLiquidationAssetRecovery(v)),
        ),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: const Color(0xFFFFF3E0)),
          child: Row(children: [
            const Icon(Icons.info_outline, size: 12, color: Color(0xFFE65100)),
            const SizedBox(width: 4),
            Expanded(child: Text('Conv. ha priorità → Liq Pref 1x → Pro-rata', style: TextStyle(fontSize: 9, color: Colors.orange[900], fontWeight: FontWeight.w500))),
          ]),
        ),
      ],
    );
  }
}

class _ExitComparisonBox extends StatelessWidget {
  const _ExitComparisonBox({required this.ref, required this.accent, required this.eurFormat});
  final WidgetRef ref;
  final Color accent;
  final NumberFormat eurFormat;

  static const _modeColors = <ExitMode, Color>{
    ExitMode.strategicAcquisition: Color(0xFF4CAF50),
    ExitMode.secondarySale: Color(0xFFFF9800),
    ExitMode.ipo: Color(0xFF2196F3),
    ExitMode.managementBuyback: Color(0xFF9C27B0),
    ExitMode.liquidation: Color(0xFFEF5350),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final comparison = ref.watch(exitComparisonProvider);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withAlpha(60)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [accent, accent.withValues(alpha: 0.7)]),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Icon(Icons.compare, color: Colors.white, size: 13),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text('Exit Comparison', style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold, color: accent, letterSpacing: 0.3,
                  )),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Comparison table
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1.5),
                1: FlexColumnWidth(1.5),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
                4: FlexColumnWidth(1),
                5: FlexColumnWidth(1),
              },
              children: [
                // Header row
                TableRow(
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: accent.withAlpha(40)))),
                  children: ['Modalità', 'Exit Value', 'Fund Return', 'MOIC', 'IRR', 'Prob.']
                      .map((h) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(h, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: accent)),
                          ))
                      .toList(),
                ),
                // Data rows
                ...comparison.map((r) {
                  final color = _modeColors[r.mode] ?? Colors.grey;
                  return TableRow(
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.withAlpha(20)))),
                    children: [
                      _labelCell(r.label, color, theme),
                      _valueCell(eurFormat.format(r.exitValue)),
                      _valueCell(eurFormat.format(r.fundReturn)),
                      _moicCell('${r.moic.toStringAsFixed(1)}x', r.moic),
                      _valueCell('${(r.irr * 100).toStringAsFixed(0)}%'),
                      _probCell(r.probability, color),
                    ],
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _labelCell(String label, Color color, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Container(width: 4, height: 14, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 4),
        Expanded(child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey[800]))),
      ]),
    );
  }

  Widget _valueCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Text(text, style: TextStyle(fontSize: 10, color: Colors.grey[700])),
    );
  }

  Widget _moicCell(String text, double moic) {
    final color = moic >= 5 ? const Color(0xFF43A047) : moic >= 2 ? const Color(0xFFFF9800) : const Color(0xFFEF5350);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
    );
  }

  Widget _probCell(int dots, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: List.generate(5, (i) => Container(
          width: 6, height: 6, margin: const EdgeInsets.only(right: 2),
          decoration: BoxDecoration(shape: BoxShape.circle, color: i < dots ? color : Colors.grey.withAlpha(40)),
        )),
      ),
    );
  }
}

class _ValuationMethodCard extends StatelessWidget {
  const _ValuationMethodCard({
    required this.icon,
    required this.label,
    required this.eurValue,
    required this.baseMetric,
    required this.multiple,
    required this.min,
    required this.max,
    required this.divisions,
    required this.accent,
    required this.onChanged,
    required this.selected,
    required this.onSelect,
  });

  final IconData icon;
  final String label;
  final String eurValue;
  final String baseMetric;
  final double multiple;
  final double min;
  final double max;
  final int divisions;
  final Color accent;
  final ValueChanged<double> onChanged;
  final bool selected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onSelect,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: selected ? accent.withAlpha(25) : accent.withAlpha(8),
          border: Border.all(
            color: selected ? accent : accent.withAlpha(40),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                if (selected)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(Icons.check_circle, size: 14, color: accent),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(Icons.radio_button_unchecked, size: 14, color: accent.withAlpha(80)),
                  ),
                Icon(icon, size: 14, color: accent),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(label, style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? accent : accent.withAlpha(180),
                  )),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: selected ? accent.withAlpha(35) : accent.withAlpha(15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: accent.withAlpha(selected ? 80 : 40), width: 0.5),
                  ),
                  child: Text(eurValue, style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800, color: accent, fontSize: 12,
                  )),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: accent.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('${multiple.toStringAsFixed(1)}x', style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800, color: accent,
                  )),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 2,
                      activeTrackColor: accent,
                      inactiveTrackColor: accent.withAlpha(40),
                      thumbColor: accent,
                      overlayColor: accent.withAlpha(30),
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                    ),
                    child: Slider(
                      value: multiple.clamp(min, max),
                      min: min, max: max, divisions: divisions,
                      onChanged: onChanged,
                    ),
                  ),
                ),
                Text('base $baseMetric', style: theme.textTheme.labelSmall?.copyWith(
                  color: accent.withAlpha(140), fontSize: 10,
                )),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WaterfallBar extends StatelessWidget {
  const _WaterfallBar({required this.label, required this.value, required this.color, this.eurAmount});
  final String label;
  final double value;
  final Color color;
  final String? eurAmount;

  static const _labelIcons = <String, IconData>{
    'Holding': Icons.business,
    'Fondo Pre-Seed': Icons.account_balance,
    'Fondo Pre-Seed (Equity)': Icons.account_balance,
    'Fondo Pre-Seed (Conv.)': Icons.swap_horiz,
    'Fondo': Icons.account_balance,
    'Investitori Seed': Icons.groups,
    'Investitori Series A': Icons.rocket_launch,
    'Seed': Icons.groups,
    'Series A': Icons.rocket_launch,
    'ESOP': Icons.people,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayText = eurAmount ?? '${(value * 100).toStringAsFixed(0)}%';
    final icon = _labelIcons[label] ?? Icons.circle;
    return Expanded(child: Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // EUR chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.35), width: 0.5),
          ),
          child: Text(displayText, style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w800, fontSize: 13, color: color, letterSpacing: -0.3,
          ), textAlign: TextAlign.center),
        ),
        const SizedBox(height: 4),
        // Bar
        Flexible(child: FractionallySizedBox(
          heightFactor: value.clamp(0.05, 1.0),
          alignment: Alignment.bottomCenter,
          child: Container(
            decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
          ),
        )),
        const SizedBox(height: 4),
        // Label chip with icon
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.30), width: 0.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 11, color: color),
              const SizedBox(width: 3),
              Flexible(child: Text(label, style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 9, fontWeight: FontWeight.w700, color: color,
              ), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis)),
            ],
          ),
        ),
      ],
    ));
  }
}

class _WaterfallFullBox extends StatelessWidget {
  const _WaterfallFullBox({required this.ref, required this.accent, required this.eurFormat});
  final WidgetRef ref;
  final Color accent;
  final NumberFormat eurFormat;

  static const _barColors = <String, Color>{
    'Holding': Color(0xFFFFB74D),
    'Fondo Pre-Seed': Color(0xFF42A5F5),
    'Fondo Pre-Seed (Equity)': Color(0xFF42A5F5),
    'Fondo Pre-Seed (Conv.)': Color(0xFF64B5F6),
    'Investitori Seed': Color(0xFF66BB6A),
    'Investitori Series A': Color(0xFF81C784),
    'ESOP': Color(0xFFAB47BC),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final waterfallResult = ref.watch(waterfallProvider);
    final maxDist = waterfallResult.distributions.values.fold(0.0, (a, b) => a > b ? a : b);
    final metrics = ref.watch(returnMetricsProvider);
    final exitParams = ref.watch(exitParamsProvider);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withAlpha(60)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            // Header row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [accent, accent.withValues(alpha: 0.7)]),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Icon(Icons.waterfall_chart, color: Colors.white, size: 13),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text('Waterfall Distribution', style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold, color: accent, letterSpacing: 0.3,
                  )),
                ),
                const Spacer(),
                Flexible(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    alignment: WrapAlignment.end,
                    children: [
                      _MetricBadge(icon: Icons.trending_up, label: 'MOIC', value: '${metrics.moic.toStringAsFixed(1)}x', color: const Color(0xFF4CAF50)),
                      _MetricBadge(icon: Icons.show_chart, label: 'IRR', value: '${(metrics.irr * 100).toStringAsFixed(1)}%', color: const Color(0xFF2196F3)),
                      _MetricBadge(icon: Icons.account_balance_wallet, label: 'DPI', value: '${metrics.dpi.toStringAsFixed(2)}x', color: const Color(0xFFFF9800)),
                      _MetricBadge(icon: Icons.calendar_today, label: 'Exit', value: 'Anno ${exitParams.exitYear}', color: const Color(0xFF9C27B0)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Waterfall bars
            SizedBox(
              height: 200,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: waterfallResult.distributions.entries.where((e) => e.value > 0).map((e) {
                  final ratio = maxDist > 0 ? e.value / maxDist : 0.0;
                  final color = _barColors[e.key] ?? Colors.grey;
                  return _WaterfallBar(
                    label: e.key,
                    value: ratio,
                    eurAmount: eurFormat.format(e.value),
                    color: color,
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// ADVANCED ANALYTICS — Monte Carlo + Tornado + Weighted
// ═══════════════════════════════════════════════════
class _AdvancedAnalyticsBox extends StatelessWidget {
  const _AdvancedAnalyticsBox({
    required this.ref,
    required this.accent,
    required this.eurFormat,
  });

  final WidgetRef ref;
  final Color accent;
  final NumberFormat eurFormat;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: accent.withValues(alpha: 0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormSectionHeader(
              title: 'ADVANCED ANALYTICS',
              icon: Icons.analytics_rounded,
              subtitle: 'Monte Carlo · Tornado · Scenario Weighting',
              gradientColors: [accent, accent.withValues(alpha: 0.7)],
              trailing: const _SectionCommsBox(sectionKey: 'analytics'),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(builder: (context, constraints) {
              if (constraints.maxWidth > 900) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 40, child: _MonteCarloSection(ref: ref)),
                      const SizedBox(width: 12),
                      Expanded(flex: 35, child: _TornadoSection(ref: ref)),
                      const SizedBox(width: 12),
                      Expanded(flex: 25, child: _WeightedScenarioSection(ref: ref, eurFormat: eurFormat)),
                    ],
                  ),
                );
              }
              return Column(children: [
                _MonteCarloSection(ref: ref),
                const SizedBox(height: 12),
                _TornadoSection(ref: ref),
                const SizedBox(height: 12),
                _WeightedScenarioSection(ref: ref, eurFormat: eurFormat),
              ]);
            }),
          ],
        ),
      ),
    );
  }
}

// ── Monte Carlo Histogram ──
class _MonteCarloSection extends StatelessWidget {
  const _MonteCarloSection({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final mc = ref.watch(monteCarloProvider);
    final theme = Theme.of(context);
    final maxBucket = mc.buckets.reduce((a, b) => a > b ? a : b).clamp(1, 999999);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.casino_rounded, size: 14, color: Colors.blueGrey[600]),
              const SizedBox(width: 6),
              Text(
                'Monte Carlo (5.000 runs)',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Stats row
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _McStat('Media', '${mc.meanMoic.toStringAsFixed(1)}x', Colors.blue),
              _McStat('Mediana', '${mc.medianMoic.toStringAsFixed(1)}x', Colors.teal),
              _McStat('P10', '${mc.p10.toStringAsFixed(1)}x', Colors.orange),
              _McStat('P90', '${mc.p90.toStringAsFixed(1)}x', Colors.green),
            ],
          ),
          const SizedBox(height: 8),
          // Probability badges
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              _ProbBadge('>1x', mc.probAbove1x, Colors.grey[700]!),
              _ProbBadge('>3x', mc.probAbove3x, Colors.blue[700]!),
              _ProbBadge('>5x', mc.probAbove5x, Colors.green[700]!),
            ],
          ),
          const SizedBox(height: 10),
          // Histogram
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(mc.buckets.length, (i) {
                final fraction = mc.buckets[i] / maxBucket;
                final isMean = i == (mc.meanMoic / (mc.bucketLabels.length > 0
                    ? double.tryParse(mc.bucketLabels.last.replaceAll('x', '')) ?? 1
                    : 1) * mc.bucketLabels.length).floor().clamp(0, mc.buckets.length - 1);
                return Expanded(
                  child: Tooltip(
                    message: '${mc.bucketLabels[i]}: ${mc.buckets[i]} runs',
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 0.5),
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                        color: isMean
                            ? Colors.amber[700]
                            : Colors.blueGrey.withValues(alpha: 0.25 + fraction * 0.55),
                      ),
                      height: 120 * fraction,
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 4),
          // X-axis labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0x', style: theme.textTheme.labelSmall?.copyWith(fontSize: 9, color: Colors.grey)),
              Text(mc.bucketLabels.isNotEmpty ? mc.bucketLabels[mc.bucketLabels.length ~/ 2] : '', style: theme.textTheme.labelSmall?.copyWith(fontSize: 9, color: Colors.grey)),
              Text(mc.bucketLabels.isNotEmpty ? mc.bucketLabels.last : '', style: theme.textTheme.labelSmall?.copyWith(fontSize: 9, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}

class _McStat extends StatelessWidget {
  const _McStat(this.label, this.value, this.color);
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
          const SizedBox(width: 4),
          Text(value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}

class _ProbBadge extends StatelessWidget {
  const _ProbBadge(this.label, this.prob, this.color);
  final String label;
  final double prob;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '$label: ${(prob * 100).toStringAsFixed(0)}%',
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

// ── Tornado Chart ──
class _TornadoSection extends StatelessWidget {
  const _TornadoSection({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final bars = ref.watch(tornadoProvider);
    final theme = Theme.of(context);

    if (bars.isEmpty) {
      return const SizedBox.shrink();
    }

    // Find max extent for scaling
    final allValues = bars.expand((b) => [b.lowMoic, b.highMoic, b.baseMoic]);
    final minVal = allValues.reduce((a, b) => a < b ? a : b);
    final maxVal = allValues.reduce((a, b) => a > b ? a : b);
    final range = (maxVal - minVal).clamp(0.1, double.infinity);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tornado_rounded, size: 14, color: Colors.deepOrange[600]),
              const SizedBox(width: 6),
              Text(
                'Tornado Chart',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange[700],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Base: ${bars.first.baseMoic.toStringAsFixed(1)}x',
                  style: TextStyle(fontSize: 10, color: Colors.grey[700], fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...bars.take(8).map((bar) => _TornadoBarWidget(
            bar: bar,
            minVal: minVal,
            range: range,
          )),
        ],
      ),
    );
  }
}

class _TornadoBarWidget extends StatelessWidget {
  const _TornadoBarWidget({
    required this.bar,
    required this.minVal,
    required this.range,
  });

  final TornadoBar bar;
  final double minVal;
  final double range;

  @override
  Widget build(BuildContext context) {
    // Normalize positions to 0-1
    final lowNorm = ((bar.lowMoic - minVal) / range).clamp(0.0, 1.0);
    final highNorm = ((bar.highMoic - minVal) / range).clamp(0.0, 1.0);
    final baseNorm = ((bar.baseMoic - minVal) / range).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              bar.label,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: SizedBox(
              height: 18,
              child: LayoutBuilder(builder: (context, constraints) {
                final totalWidth = constraints.maxWidth;
                final leftPos = lowNorm * totalWidth;
                final rightPos = highNorm * totalWidth;
                final basePos = baseNorm * totalWidth;

                return Stack(
                  children: [
                    // Background
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    // Low-to-base bar (red)
                    Positioned(
                      left: leftPos,
                      width: (basePos - leftPos).clamp(0, totalWidth),
                      top: 3,
                      bottom: 3,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.5),
                          borderRadius: const BorderRadius.horizontal(left: Radius.circular(2)),
                        ),
                      ),
                    ),
                    // Base-to-high bar (green)
                    Positioned(
                      left: basePos,
                      width: (rightPos - basePos).clamp(0, totalWidth),
                      top: 3,
                      bottom: 3,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.5),
                          borderRadius: const BorderRadius.horizontal(right: Radius.circular(2)),
                        ),
                      ),
                    ),
                    // Base line
                    Positioned(
                      left: basePos - 0.5,
                      width: 1,
                      top: 0,
                      bottom: 0,
                      child: Container(color: Colors.blueGrey[700]),
                    ),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 42,
            child: Text(
              '${bar.lowMoic.toStringAsFixed(1)}-${bar.highMoic.toStringAsFixed(1)}x',
              style: TextStyle(fontSize: 9, color: Colors.grey[600]),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Weighted Scenario ──
class _WeightedScenarioSection extends StatelessWidget {
  const _WeightedScenarioSection({required this.ref, required this.eurFormat});
  final WidgetRef ref;
  final NumberFormat eurFormat;

  @override
  Widget build(BuildContext context) {
    final scenarios = ref.watch(weightedScenariosProvider);
    final theme = Theme.of(context);

    // Weighted average
    final weightedMoic = scenarios.fold(0.0, (sum, s) => sum + s.moic * s.weight);
    final weightedIrr = scenarios.fold(0.0, (sum, s) => sum + s.irr * s.weight);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.balance_rounded, size: 14, color: Colors.indigo[600]),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Scenario Weighting',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo[700],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Scenario bars
          ...scenarios.map((s) {
            final color = switch (s.scenarioName) {
              'Conservative' => Colors.orange,
              'Optimistic' => Colors.green,
              _ => Colors.blue,
            };
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          s.scenarioName,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        '${(s.weight * 100).toStringAsFixed(0)}%',
                        style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  // Progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: (s.moic / 10).clamp(0, 1),
                      backgroundColor: Colors.grey.withValues(alpha: 0.1),
                      color: color.withValues(alpha: 0.6),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        '${s.moic.toStringAsFixed(1)}x MOIC',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
                      ),
                      const Spacer(),
                      Text(
                        '${(s.irr * 100).toStringAsFixed(0)}% IRR',
                        style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          const Divider(height: 16),
          // Weighted average
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.indigo.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.indigo.withValues(alpha: 0.15)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weighted Average',
                        style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${weightedMoic.toStringAsFixed(1)}x MOIC',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo[700],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'IRR',
                      style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${(weightedIrr * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo[700],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// COMPARABLES — Timeline + Tabelle Dettagliate
// ═══════════════════════════════════════════════════

/// Data model for a comparable event on the timeline.
class _TimelineEvent {
  const _TimelineEvent({
    required this.year,
    required this.company,
    required this.event,
    required this.isSuccess,
    this.valuation,
    this.revenue,
    this.multiple,
    this.acquirer,
    this.description = '',
    this.lesson = '',
    this.source = '',
    this.link,
    this.isCustom = false,
  });

  final int year;
  final String company;
  final String event;
  final bool isSuccess;
  final String? valuation;
  final String? revenue;
  final String? multiple;
  final String? acquirer;
  final String description;
  final String lesson;
  final String source;
  final String? link;
  final bool isCustom;
}

class _ComparablesBox extends StatefulWidget {
  const _ComparablesBox({required this.accent});
  final Color accent;

  @override
  State<_ComparablesBox> createState() => _ComparablesBoxState();
}

class _ComparablesBoxState extends State<_ComparablesBox>
    with SingleTickerProviderStateMixin {
  int? _selectedEventIdx;
  final _customEvents = <_TimelineEvent>[];
  final _deletedPresets = <String>{}; // "company|event|year" keys
  late final List<(String, String, String, String, String, String, String)> _successiData;
  late final List<(String, String, String, String, String, String, String)> _fallimentiData;
  late final AnimationController _detailSlideCtrl;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _detailSlideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _detailSlideCtrl, curve: Curves.easeOutCubic));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _detailSlideCtrl, curve: Curves.easeOut));
    _successiData = List.of(_successi);
    _fallimentiData = List.of(_fallimenti);
  }

  @override
  void dispose() {
    _detailSlideCtrl.dispose();
    super.dispose();
  }

  void _selectEvent(int? idx) {
    if (idx == _selectedEventIdx) {
      // Toggle off — animate out, then remove widget
      _detailSlideCtrl.reverse().then((_) {
        if (mounted) setState(() => _selectedEventIdx = null);
      });
    } else {
      final wasNull = _selectedEventIdx == null;
      setState(() => _selectedEventIdx = idx);
      if (wasNull) {
        _detailSlideCtrl.forward();
      } else {
        // Quick switch: brief fade and slide
        _detailSlideCtrl.forward(from: 0.3);
      }
    }
  }

  String _eventKey(_TimelineEvent e) => '${e.company}|${e.event}|${e.year}';

  List<_TimelineEvent> get _events {
    final filtered = _presetEvents.where((e) => !_deletedPresets.contains(_eventKey(e)));
    final all = [...filtered, ..._customEvents];
    all.sort((a, b) {
      final cmp = a.year.compareTo(b.year);
      if (cmp != 0) return cmp;
      // successes first
      if (a.isSuccess && !b.isSuccess) return -1;
      if (!a.isSuccess && b.isSuccess) return 1;
      return 0;
    });
    return all;
  }

  static const _presetEvents = <_TimelineEvent>[
    // 2011
    _TimelineEvent(year: 2011, company: 'HelloFresh', event: 'Fondata a Berlino', isSuccess: true,
      description: 'Richter e Griesel consegnano a mano i primi 10 pasti. Nasce il concetto meal kit in abbonamento in Europa.'),
    // 2012
    _TimelineEvent(year: 2012, company: 'Blue Apron', event: 'Fondata a New York', isSuccess: true,
      description: 'Primo meal kit USA, cresce rapidissimo. Diventerà il primo meal kit quotato al mondo.'),
    _TimelineEvent(year: 2012, company: 'Cortilia', event: 'Fondata a Milano', isSuccess: true,
      description: 'Marco Porcaro fonda il marketplace farm-to-home per produttori locali premium. 400+ produttori, B Corp certificata.'),
    _TimelineEvent(year: 2012, company: 'Farmdrop', event: 'Fondata a Londra', isSuccess: true,
      description: 'Connette consumatori con produttori locali premium. Raccoglierà £35M da Atomico (Niklas Zennström, fondatore Skype).'),
    // 2013
    _TimelineEvent(year: 2013, company: 'Tannico', event: 'Fondata a Milano', isSuccess: true,
      description: 'E-commerce vino premium italiano. 14.000 etichette, 7M visitatori unici, espansione in 20+ mercati.'),
    _TimelineEvent(year: 2013, company: 'Factor75', event: 'Fondata a Chicago', isSuccess: true,
      description: 'Pasti preparati heat-and-eat con focus diete specifiche (keto, paleo, vegetariano).'),
    // 2014
    _TimelineEvent(year: 2014, company: 'Marley Spoon', event: 'Fondata a Berlino', isSuccess: true,
      description: 'Meal kit con partnership Martha Stewart. Opererà in USA, Europa e Australia.'),
    // 2015
    _TimelineEvent(year: 2015, company: 'Getir', event: 'Fondata a Istanbul', isSuccess: true,
      description: 'Consegna spesa ultrarapida. Diventerà un decacorno da \$12B prima del crollo.'),
    _TimelineEvent(year: 2015, company: 'Frichti', event: 'Fondata a Parigi', isSuccess: true,
      description: 'Food delivery premium a Parigi. Raccoglierà circa €110M di funding.'),
    _TimelineEvent(year: 2015, company: 'Mindful Chef', event: 'Fondata in UK', isSuccess: true,
      description: 'Recipe box healthy/premium, focus su ingredienti di qualità.'),
    // 2017
    _TimelineEvent(year: 2017, company: 'Blue Apron', event: 'IPO NYSE a \$1.9B', isSuccess: false,
      description: 'Prima IPO meal kit al mondo. Il titolo scende dal giorno 1 e non si riprenderà mai. Nessun vantaggio competitivo difendibile, churn devastante (<10% resta dopo 6 mesi), competizione feroce da HelloFresh.',
      valuation: '\$1.9B', revenue: '~\$800M', multiple: '2.4x rev',
      lesson: 'Il moat è tutto. Blue Apron vendeva ingredienti generici sostituibili. Our Company vende DOP tracciabili con connessione emotiva.',
      source: 'Morgan & Westfield, 24/06/2024; Tracxn'),
    _TimelineEvent(year: 2017, company: 'HelloFresh', event: 'IPO Francoforte a €1.7B', isSuccess: true,
      description: 'IPO food-tech di riferimento in Europa. Parte meglio di Blue Apron. Arriverà a €11B durante il Covid.',
      valuation: '€1.7B', revenue: '~€1B', multiple: '1.7x rev',
      source: 'Dealroom.co; PitchBook Feb 2026'),
    // 2019
    _TimelineEvent(year: 2019, company: 'Cortilia', event: 'Series B €8.5M', isSuccess: true,
      description: 'Five Seasons Ventures + Indaco. Fatturato €18.7M. Path to scale.'),
    // 2020 — Anno del Covid
    _TimelineEvent(year: 2020, company: 'Freshly', event: 'Acquisita da Nestlé \$950M-1.5B', isSuccess: true,
      valuation: '\$950M-1.5B', revenue: '\$430M', multiple: '2.2-3.5x rev', acquirer: 'Nestlé',
      description: 'D2C pasti pronti heat-and-eat, 1M pasti/settimana, 48 stati USA. Nestlé aveva già il 16% dalla Series C 2017. Deal guidato dal boom e-commerce Covid e strategia Nestlé di rafforzarsi nel D2C.',
      lesson: 'Le food corporation pagano premium per piattaforme D2C con base utenti attiva. Comparable più grande del settore.',
      source: 'Grocery Dive, 30/10/2020; Fox Business; MergerSight Group'),
    _TimelineEvent(year: 2020, company: 'Mindful Chef', event: 'Acquisita da Nestlé UK', isSuccess: true,
      valuation: '~£50-80M', revenue: '~£30M', multiple: '~2-2.5x rev', acquirer: 'Nestlé UK',
      description: 'Recipe box healthy/premium UK. Nestlé l\'ha acquisita una settimana dopo Freshly — doppio colpo D2C per raccogliere dati comportamentali.',
      lesson: 'Le food corp comprano anche player piccoli/medi nel premium D2C. Rilevante per Our Company come modello.',
      source: 'Food Navigator, 10/11/2020; PitchBook; Just Food'),
    _TimelineEvent(year: 2020, company: 'Factor75', event: 'Acquisita da HelloFresh \$277M', isSuccess: true,
      valuation: '\$177-277M', revenue: '\$100M', multiple: '1.8-2.8x rev', acquirer: 'HelloFresh',
      description: 'Pasti heat-and-eat con focus diete. HelloFresh diversifica oltre il meal kit classico. Multiplo più basso perché acquirente tech paga in efficienza operativa.',
      lesson: 'Benchmark acquisizione tech-to-tech nel food.',
      source: 'Built In Chicago, 24/11/2020; HelloFresh/Tracxn'),
    _TimelineEvent(year: 2020, company: 'Tannico', event: 'Acquisita 49% da Campari €23.4M', isSuccess: true,
      valuation: '€47.8M impl.', revenue: '€20.6M', multiple: '2.3x rev', acquirer: 'Campari',
      description: 'Leader italiano e-commerce vino, 30% market share, 14.000 etichette, 7M visitatori. Campari ha preso il 49% con opzione 100% dal 2025. Deal guidato dall\'accelerazione e-commerce Covid.',
      lesson: 'Modello ideale per Our Company: italiana, D2C+B2B, premium, exit a corporation italiana. P101 ha accompagnato dal seed all\'exit.',
      source: 'FinSMEs, 05/06/2020; Italianfood.net; WineNews'),
    _TimelineEvent(year: 2020, company: 'Gorillas', event: 'Fondata a Berlino — consegna 10 min', isSuccess: false,
      description: 'Da zero a 35 città in 4 paesi in meno di 2 anni. 41% ordini sussidiati. Burn rate insostenibile.',
      lesson: 'Zero moat difendibile, dipendenza da sussidi, modello funzionava solo durante lockdown.'),
    // 2021 — Picco bolla
    _TimelineEvent(year: 2021, company: 'HelloFresh', event: 'Picco €11B market cap', isSuccess: true,
      valuation: '€11B', description: '6x dall\'IPO durante il Covid. 75% market share globale meal kit. Ma il churn resta devastante: <10% resta dopo 6 mesi.',
      source: 'PitchBook; Quartr Nov 2025; Grizzly Research'),
    _TimelineEvent(year: 2021, company: 'Gorillas', event: 'Series C €860M, val. €2.5B', isSuccess: false,
      valuation: '€2.5B', description: 'Raccoglie €860M in Series C. Coatue, DST Global, Tencent. Il 41% degli ordini è sussidiato. Rider protestano. Burn rate folle.',
      source: 'Wikipedia Gorillas; Sifted'),
    _TimelineEvent(year: 2021, company: 'Cortilia', event: 'Series C €34M (Renzo Rosso)', isSuccess: true,
      valuation: '~€80-100M', revenue: '€33M', description: 'Red Circle Investments (Diesel). Fatturato €33M (+175% YoY). Funding totale €80.5M.',
      source: 'Five Seasons Ventures; EU-Startups'),
    _TimelineEvent(year: 2021, company: 'Farmdrop', event: 'Insolvenza — £35M bruciati', isSuccess: false,
      valuation: '£35M funding', description: 'Insolvenza nonostante il boom Covid. La logistica del fresco superava i margini. Volume insufficiente per economie di scala. Premium pricing limitava il mercato.',
      lesson: 'Our Company NON fa logistica di fresco. DOP trasformati viaggiano con corriere standard a €6-8/pacco. 60% gross margin vs insolvenza.',
      source: 'TechCrunch; Crunchbase'),
    // 2022
    _TimelineEvent(year: 2022, company: 'Getir', event: 'Series E \$768M, val. \$12B', isSuccess: false,
      valuation: '\$12B', description: 'Decacorno turco. Perdita attesa \$1B per l\'anno. 4.500 licenziamenti. L\'inizio della fine.',
      source: 'CNBC; Wikipedia Getir'),
    _TimelineEvent(year: 2022, company: 'Gorillas', event: 'Acquisita da Getir €1.2B (downround)', isSuccess: false,
      valuation: '€1.2B', description: 'Da €2.5B a €1.2B in meno di un anno. Già un downround mascherato. Centinaia di licenziamenti.',
      source: 'TechCrunch, 09/12/2022'),
    // 2023
    _TimelineEvent(year: 2023, company: 'Blue Apron', event: 'Venduta a Wonder \$103M (-95%)', isSuccess: false,
      valuation: '\$103M', revenue: '~\$350M', multiple: '0.3x rev', acquirer: 'Wonder Group',
      description: 'Da \$1.9B IPO a \$103M. Asset operativi venduti a FreshRealm per \$25M. Il 95% del valore distrutto.',
      lesson: 'Cautionary tale: senza moat difendibile il valore evapora. Our Company ha DOP + tracciabilità + ESG che Blue Apron non aveva.',
      source: 'Morgan & Westfield; Supermarket News, 25/03/2025'),
    _TimelineEvent(year: 2023, company: 'Frichti', event: 'Bancarotta — €110M di funding persi', isSuccess: false,
      valuation: '~€110M funding', revenue: '€69M',
      description: 'Passata di mano 3 volte in 2 anni (Frichti → Gorillas → Getir → La Belle Vie). Debiti €17.6M. Tribunale di Parigi la manda in amministrazione controllata. La Belle Vie tiene 168 dipendenti su 408.',
      lesson: 'Non dipendere da un singolo partner. Our Company ha 3 canali indipendenti (D2C, B2B, partnership).',
      source: 'TechCrunch, 27/09/2023'),
    _TimelineEvent(year: 2023, company: 'Getir', event: 'Esce da FR, IT, ES, PT — val. \$2.5B (-79%)', isSuccess: false,
      valuation: '\$2.5B', description: 'Da \$12B a \$2.5B. Uscita da 4 mercati europei. Il quick commerce europeo inizia a morire.',
      source: 'The Next Web'),
    _TimelineEvent(year: 2023, company: 'Instacart', event: 'IPO a \$10B (-74% dal picco)', isSuccess: true,
      valuation: '\$10B', revenue: '\$2.5B', multiple: '4x rev',
      description: 'Unica IPO food-tech significativa del 2023. Forte ridimensionamento dal picco di \$39B (-74%) ma exit riuscita per investitori early stage. Multiplo 4x revenue su piattaforma profittevole.',
      lesson: 'Benchmark per valutazioni food-tech mature. IPO possibile anche in mercato difficile se il business è profittevole.',
      source: 'DigitalFoodLab FoodTech Unicorns 2024; PitchBook'),
    // 2024
    _TimelineEvent(year: 2024, company: 'Getir + Gorillas', event: 'Chiusura totale Europa', isSuccess: false,
      description: 'Getir chiude UK, DE, NL, USA (aprile-maggio). Gorillas chiusa definitivamente. 1.800 licenziamenti in Germania. Quick commerce morto in Europa. Mubadala compra 100% residua (solo Turchia) azzerando il valore per gli investitori precedenti.',
      lesson: 'Our Company scala gradualmente, no infrastruttura pesante, prodotto shelf-stable. Modello strutturalmente opposto.',
      source: 'CNBC, 29/04/2024; The Local Germany'),
    _TimelineEvent(year: 2024, company: 'Marley Spoon', event: 'Asset sale USA \$24M', isSuccess: false,
      valuation: '\$24M', description: 'Da \$71M di funding a \$24M asset sale. Anche con Martha Stewart (celebrity brand), senza unit economics sani il nome non basta.',
      lesson: 'Il nome di Gennaro è un asset, ma deve essere combinato con modello profittevole. DOP shelf-stable = costi logistici inferiori.',
      source: 'Supply Chain Dive; Tracxn, 13/12/2025'),
    _TimelineEvent(year: 2024, company: 'HelloFresh', event: 'Crolla a €849M (-92% dal picco)', isSuccess: false,
      valuation: '€849M', revenue: '€7.9B', multiple: '0.1x rev',
      description: 'Da €11B a €849M. Ricerche Google -80%, traffico web -61%, app fuori da top 100. Indagini lavoro minorile, E.Coli, multa \$14M pubblicità ingannevole.',
      lesson: 'Anche con 75% market share mondiale, senza legame emotivo il business è fragile. "Nutre chi amo" non è un payoff — è strategia anti-churn.',
      source: 'PitchBook; Quartr; Grizzly Research Nov 2025'),
    _TimelineEvent(year: 2024, company: 'Siete Foods', event: 'Acquisita da PepsiCo \$1.2B', isSuccess: true,
      valuation: '\$1.2B', revenue: '~\$500M', multiple: '2.4x rev', acquirer: 'PepsiCo',
      description: 'Brand food texano-messicano fondato da una famiglia, prodotti senza cereali/glutine (tortillas, chips, salse). PepsiCo l\'ha comprata per entrare nel segmento "better-for-you" etnico.',
      lesson: 'Le corporation pagano premium per brand autentici con identità culturale forte — esattamente come Our Company con l\'identità campana e il DOP.',
      source: 'Food Navigator USA, 12/03/2025; Crunchbase News, 12/06/2025'),
    _TimelineEvent(year: 2024, company: 'Mars', event: 'Acquisisce Kellanova \$35.9B', isSuccess: true,
      valuation: '\$35.9B', revenue: '~\$13B', multiple: '2.8x rev', acquirer: 'Mars Inc.',
      description: 'La più grande acquisizione nella storia del food. Mars compra Kellanova (Pringles, Pop-Tarts, Cheez-It). Dimostra che il settore food è in piena fase M&A e le corporation hanno cassa da spendere.',
      lesson: 'Le corporation food sono in modalità acquisizione aggressiva. Il mercato M&A è attivo.',
      source: 'Food Navigator USA, 09/01/2025'),
    _TimelineEvent(year: 2024, company: 'Picnic', event: 'Mega-round €355M (Edeka + Gates)', isSuccess: true,
      valuation: '~€3-4B', revenue: '~€1.25B', acquirer: 'Edeka + Gates Foundation',
      description: 'Supermercato online olandese, van elettrici, 2M clienti in 200 città. Edeka (il più grande retailer tedesco) investe €230M+. Partnership corporation-startup come modello.',
      lesson: 'Le corporation grocery investono nel D2C online. Our Company può replicare con Esselunga, Conad, Eataly.',
      source: 'Tech.eu, 11/01/2024; ESM Magazine, 24/11/2025'),
    _TimelineEvent(year: 2024, company: 'Foreverland', event: 'Round €3.4M (Eatable Adventures)', isSuccess: true,
      valuation: '€3.4M round',
      description: 'Startup italiana, alternativa sostenibile al cioccolato basata sulla carruba. Finanziata da Eatable Adventures.',
      lesson: 'Eatable Adventures investe attivamente in startup food italiane. Round piccolo (€3.4M) nella fascia Our Company.',
      source: 'Eatable Adventures portfolio, 06/11/2024'),
    _TimelineEvent(year: 2024, company: 'Rohlik Group', event: 'Unicorno attivo, €700M+ revenue', isSuccess: true,
      valuation: '\$1.2B', revenue: '€700M+', multiple: '~1.7x rev',
      description: 'Grocery online Centro Europa (Cechia, Germania, Austria, Ungheria). Profittabilità operativa raggiunta prima di espandersi. Opera come Rohlik, Knuspr, Gurkerl, Kifli.',
      lesson: 'Crescere con disciplina e raggiungere il profitto prima di scalare funziona nel food-tech.',
      source: 'Tracxn; Vestbee insights; Startbase'),
    // 2025
    _TimelineEvent(year: 2025, company: 'Cortilia', event: 'Revenue €41.9M, path to breakeven 2027', isSuccess: true,
      revenue: '€41.9M', description: 'Fatturato €41.9M (+14.9%), perdite dimezzate a €7.6M. Partnership Amazon Italia, corner fisici Viaggiator Goloso. Obiettivo breakeven 2027.',
      lesson: 'Comparable italiano più diretto: marketplace farm-to-home, prodotti locali premium, 400+ produttori, B Corp. Our Company ha modello più leggero (no fresh, no magazzino) + ESG corporate.',
      source: 'ESM Magazine, 06/11/2025; Blog Mario Sassi'),
    _TimelineEvent(year: 2025, company: 'Simple Mills', event: 'Acquisita da Flowers Foods \$795M', isSuccess: true,
      valuation: '\$795M', revenue: '\$240M', multiple: '3.3x rev', acquirer: 'Flowers Foods',
      description: 'Cracker, biscotti e mix biologici/senza glutine, venduti in 30.000+ negozi USA. Flowers Foods (Wonder Bread, Dave\'s Killer Bread) diversifica oltre il pane. Exit per VC (Vestar Capital Partners).',
      lesson: 'Multiplo 3.3x revenue su brand food premium profittevole — benchmark molto rilevante per valutazione exit Our Company.',
      source: 'Food Navigator USA, 09/01/2025; New Hope, 17/01/2025'),
    _TimelineEvent(year: 2025, company: 'LesserEvil', event: 'Acquisita da Hershey \$750M', isSuccess: true,
      valuation: '\$750M', revenue: '~\$175M', multiple: '~4.3x rev', acquirer: 'Hershey',
      description: 'Snack "better-for-you" (popcorn, puff) con ingredienti puliti. Hershey paga premium significativo per entrare nel segmento snack salutari.',
      lesson: 'I giganti food pagano multipli alti per brand premium con storia autentica. Multiplo elevato riflette posizionamento premium.',
      source: 'Crunchbase News, 12/06/2025'),
    _TimelineEvent(year: 2025, company: 'Poppi', event: 'Acquisita da PepsiCo \$1.95B', isSuccess: true,
      valuation: '\$1.95B', revenue: '~\$350M', multiple: '~5.6x rev', acquirer: 'PepsiCo',
      description: 'Bevande frizzanti probiotiche. Multiplo altissimo (5-6.5x) per crescita esplosiva e trend salute intestinale. PepsiCo fa due mega-acquisizioni in 6 mesi (Siete + Poppi) per ~\$3B totali.',
      lesson: 'Le corporation food sono in modalità acquisizione aggressiva per il segmento premium/salute. Multipli in crescita: 2.4-5.6x revenue nel 2024-2025.',
      source: 'Crunchbase News, 12/06/2025'),
    _TimelineEvent(year: 2025, company: 'Picnic', event: 'Nuovo round €430M (Edeka + Gates)', isSuccess: true,
      valuation: '~€3-4B', revenue: '€1.25B+', acquirer: 'Edeka + Gates Foundation',
      description: 'Secondo mega-round consecutivo dagli stessi investitori. Funding totale quasi €2B. Conferma modello partnership corporation-startup.',
      source: 'Tech.eu, 21/11/2025'),
    _TimelineEvent(year: 2025, company: 'LANCH', event: 'Round €26M (Felix Capital)', isSuccess: true,
      valuation: '€26M round',
      description: 'Piattaforma berlinese che crea e scala brand food con creator e celebrity. "Loco Chicken" con rapper Luciano, 350 punti delivery in 14 mesi.',
      lesson: 'Il modello celebrity + food + tech funziona. Our Company ha Gennaro Esposito.',
      source: 'EU-Startups, 12/02/2025'),
    // 2026
    _TimelineEvent(year: 2026, company: 'Our Company', event: 'Pre-seed round €500K-1M', isSuccess: true,
      description: 'Brand live, piattaforma funzionante, chef 2 stelle Michelin, professor Sapienza advisor, investor portal con simulatore. Timing perfetto: mercato ripulito, modelli insostenibili morti, CSRD crea domanda obbligatoria.',
      lesson: 'Entra nel mercato dopo che la bolla è scoppiata. Restano solo i business con margini reali, prodotto differenziato, modello leggero. Our Company ha tutte e tre.'),
  ];

  // Successi table
  static const _successi = [
    ('Poppi', 'Acquisizione', '2025', '\$1.95B', '~\$350M', '~5.6x rev', 'PepsiCo'),
    ('Siete Foods', 'Acquisizione', '2024', '\$1.2B', '~\$500M', '2.4x rev', 'PepsiCo'),
    ('Simple Mills', 'Acquisizione', '2025', '\$795M', '\$240M', '3.3x rev', 'Flowers Foods'),
    ('LesserEvil', 'Acquisizione', '2025', '\$750M', '~\$175M', '~4.3x rev', 'Hershey'),
    ('Freshly', 'Acquisizione', '2020', '\$950M-1.5B', '\$430M', '2.2-3.5x rev', 'Nestlé'),
    ('Tannico', 'Acquisizione 49%', '2020', '€47.8M impl.', '€20.6M', '2.3x rev', 'Campari'),
    ('Factor75', 'Acquisizione', '2020', '\$177-277M', '\$100M', '1.8-2.8x rev', 'HelloFresh'),
    ('Mindful Chef', 'Acquisizione', '2020', '~£50-80M', '~£30M', '~2-2.5x rev', 'Nestlé UK'),
    ('Instacart', 'IPO', '2023', '\$10B', '\$2.5B', '4x rev', 'Pubblica'),
    ('Mars/Kellanova', 'Acquisizione', '2024', '\$35.9B', '~\$13B', '2.8x rev', 'Mars Inc.'),
    ('Cortilia', 'Ultimo round', '2021', '~€80-100M', '€42M (2025)', '~2.5-3x rev', 'Non uscita'),
    ('Rohlik Group', 'Unicorno', '2022', '\$1.2B', '€700M+', '~1.7x rev', 'Attivo'),
    ('Picnic', 'Mega-round', '2024', '~€3-4B', '€1.25B', '~3x rev', 'Edeka/Gates'),
  ];

  static const _fallimenti = [
    ('Gorillas', 'Chiusa', '2024', '€2.5B picco', 'n/a', 'Zero', 'Perso quasi tutto'),
    ('Getir (EU)', 'Uscita totale', '2024', '\$12B picco', 'n/a', 'Zero in EU', 'Perso quasi tutto'),
    ('Frichti', 'Bancarotta', '2023', '€110M funding', '€69M', 'Venduta a pezzi', 'Perso quasi tutto'),
    ('Blue Apron', 'Acq. distressed', '2023', '\$1.9B IPO', '~\$350M', '0.3x rev', 'Perso 95%'),
    ('HelloFresh', 'In crisi', '2024', '€11B picco', '€7.9B', '0.1x rev', 'Perso 92%'),
    ('Marley Spoon', 'Asset sale', '2024', '\$71M funding', 'n/a', '\$24M', 'Perso maggior parte'),
    ('Farmdrop', 'Insolvenza', '2021', '£35M funding', 'n/a', 'Zero', 'Perso tutto'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = widget.accent;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: accent.withValues(alpha: 0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            FormSectionHeader(
              title: 'COMPARABLES FOOD-TECH',
              icon: Icons.compare_arrows_rounded,
              subtitle: 'Storie di successo e fallimento · 2011-2026',
              gradientColors: [accent, accent.withValues(alpha: 0.7)],
              trailing: const _SectionCommsBox(sectionKey: 'comparables'),
            ),
            const SizedBox(height: 6),

            // Timeline + Detail side-by-side
            ClipRect(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Timeline (takes available space, shrinks when detail opens)
                  Expanded(child: _buildTimeline(theme)),
                  // Detail panel slides in from right
                  if (_selectedEventIdx != null)
                    SlideTransition(
                      position: _slideAnimation,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Container(
                          width: 300,
                          margin: const EdgeInsets.only(left: 10),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Close button row
                              Align(
                                alignment: Alignment.topRight,
                                child: InkWell(
                                  onTap: () => _selectEvent(_selectedEventIdx),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[200],
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.close, size: 12, color: Colors.grey[600]),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              _buildEventDetail(theme, _events[_selectedEventIdx!]),
                              if (_events[_selectedEventIdx!].company == 'Our Company') ...[
                                const SizedBox(height: 10),
                                _buildPositioningBox(theme),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            // Successi table
            _buildSuccessiTable(theme),
            const SizedBox(height: 14),
            // Fallimenti table
            _buildFallimentiTable(theme),
            const SizedBox(height: 14),
            // Multipli medi
            _buildMultipliMedi(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline(ThemeData theme) {
    // Group events by year, preserving original index
    final grouped = <int, List<int>>{};
    for (var i = 0; i < _events.length; i++) {
      grouped.putIfAbsent(_events[i].year, () => []).add(i);
    }
    final sortedYears = grouped.keys.toList()..sort();

    final scrollCtrl = ScrollController();
    return Scrollbar(
      controller: scrollCtrl,
      thumbVisibility: true,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: {
            PointerDeviceKind.touch,
            PointerDeviceKind.mouse,
            PointerDeviceKind.trackpad,
          },
        ),
        child: SingleChildScrollView(
          controller: scrollCtrl,
          scrollDirection: Axis.horizontal,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: 6),
                for (var yi = 0; yi < sortedYears.length; yi++) ...[
                  _buildYearColumn(theme, sortedYears[yi], grouped[sortedYears[yi]]!),
                  if (yi < sortedYears.length - 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 12, left: 2, right: 2),
                      child: Container(width: 24, height: 2, color: Colors.grey.withValues(alpha: 0.12)),
                    ),
                ],
                const SizedBox(width: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildYearColumn(ThemeData theme, int year, List<int> eventIndices) {
    final isOurCompanyYear = _events[eventIndices.first].company == 'Our Company';
    final yearColor = isOurCompanyYear ? const Color(0xFFFF8F00) : Colors.grey[600]!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Year badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: yearColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: yearColor.withValues(alpha: 0.2)),
          ),
          child: Text(
            '$year',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: yearColor, letterSpacing: 0.5),
          ),
        ),
        const SizedBox(height: 6),
        // Event cards stacked vertically
        ...eventIndices.map((idx) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: _buildEventCard(theme, idx),
        )),
        // Add card (animated dashed border + icon)
        _AddEventCard(onTap: () => _showEventDialog(prefillYear: year)),
      ],
    );
  }

  Widget _buildEventCard(ThemeData theme, int idx) {
    final e = _events[idx];
    final isSelected = _selectedEventIdx == idx;
    final isOurCompany = e.company == 'Our Company';
    final dotColor = isOurCompany
        ? const Color(0xFFFF8F00)
        : e.isSuccess
            ? const Color(0xFF4CAF50)
            : const Color(0xFFE53935);

    return _HoverEventCard(
      dotColor: dotColor,
      isSelected: isSelected,
      isOurCompany: isOurCompany,
      event: e,
      onTap: () => _selectEvent(idx),
      onDelete: () => _confirmDeleteEvent(e),
    );
  }

  void _showEventDialog({int? prefillYear}) {
    final companyCtrl = TextEditingController();
    final eventCtrl = TextEditingController();
    final yearCtrl = TextEditingController(text: '${prefillYear ?? DateTime.now().year}');
    final descCtrl = TextEditingController();
    final valuationCtrl = TextEditingController();
    final revenueCtrl = TextEditingController();
    final multipleCtrl = TextEditingController();
    final acquirerCtrl = TextEditingController();
    final sourceControllers = <TextEditingController>[TextEditingController()];
    final linkControllers = <TextEditingController>[TextEditingController()];
    var isSuccess = true;

    const successGreen = Color(0xFF43A047);
    const failRed = Color(0xFFE53935);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setDState) {
        final accent = widget.accent;
        return Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Header ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 16, 0),
                  child: Row(
                    children: [
                      Icon(Icons.add_circle_outline, size: 20, color: accent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Nuovo Evento',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: accent),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: Icon(Icons.close, size: 18, color: Colors.grey[400]),
                        splashRadius: 16,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      ),
                    ],
                  ),
                ),
                // ── Body ──
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Tipo toggle (prima di tutto) ──
                        Row(children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setDState(() => isSuccess = true),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSuccess ? successGreen.withValues(alpha: 0.08) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSuccess ? successGreen : Colors.grey[300]!,
                                    width: isSuccess ? 1.5 : 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(Icons.rocket_launch_outlined, size: 18,
                                        color: isSuccess ? successGreen : Colors.grey[400]),
                                    const SizedBox(height: 4),
                                    Text('Successo',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: isSuccess ? FontWeight.w700 : FontWeight.w500,
                                        color: isSuccess ? successGreen : Colors.grey[400],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setDState(() => isSuccess = false),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: !isSuccess ? failRed.withValues(alpha: 0.08) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: !isSuccess ? failRed : Colors.grey[300]!,
                                    width: !isSuccess ? 1.5 : 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(Icons.trending_down_rounded, size: 18,
                                        color: !isSuccess ? failRed : Colors.grey[400]),
                                    const SizedBox(height: 4),
                                    Text('Fallimento',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: !isSuccess ? FontWeight.w700 : FontWeight.w500,
                                        color: !isSuccess ? failRed : Colors.grey[400],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 18),
                        // Azienda + Anno
                        Row(children: [
                          Expanded(flex: 3, child: _dialogField(companyCtrl, 'Azienda', icon: Icons.apartment, required_: true)),
                          const SizedBox(width: 12),
                          Expanded(flex: 1, child: _dialogField(yearCtrl, 'Anno', icon: Icons.calendar_today, isNumber: true, required_: true)),
                        ]),
                        const SizedBox(height: 14),
                        _dialogField(eventCtrl, 'Evento / Sottotitolo', icon: Icons.label_outline, required_: true),
                        const SizedBox(height: 14),
                        _dialogField(descCtrl, 'Descrizione', icon: Icons.notes, maxLines: 3),
                        const SizedBox(height: 18),
                        // ── Separator ──
                        Row(
                          children: [
                            Text('METRICHE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.grey[400], letterSpacing: 1)),
                            const SizedBox(width: 8),
                            Expanded(child: Divider(color: Colors.grey[200], height: 1)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(child: _dialogField(valuationCtrl, 'Valutazione', icon: Icons.paid_outlined)),
                          const SizedBox(width: 12),
                          Expanded(child: _dialogField(revenueCtrl, 'Revenue', icon: Icons.show_chart)),
                        ]),
                        const SizedBox(height: 14),
                        Row(children: [
                          Expanded(child: _dialogField(multipleCtrl, 'Multiplo', icon: Icons.close_fullscreen)),
                          const SizedBox(width: 12),
                          Expanded(child: _dialogField(acquirerCtrl, 'Acquirente', icon: Icons.handshake_outlined)),
                        ]),
                        const SizedBox(height: 18),
                        // ── Separator ──
                        Row(
                          children: [
                            Text('FONTI', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.grey[400], letterSpacing: 1)),
                            const SizedBox(width: 8),
                            Expanded(child: Divider(color: Colors.grey[200], height: 1)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(sourceControllers.length, (i) => Padding(
                          padding: EdgeInsets.only(bottom: i < sourceControllers.length - 1 ? 10 : 0),
                          child: Row(children: [
                            Expanded(child: _dialogField(sourceControllers[i], 'Fonte ${sourceControllers.length > 1 ? '${i + 1}' : ''}', icon: Icons.source_outlined)),
                            const SizedBox(width: 12),
                            Expanded(child: _dialogField(linkControllers[i], 'Link ${sourceControllers.length > 1 ? '${i + 1}' : ''}', icon: Icons.open_in_new)),
                            if (sourceControllers.length > 1) ...[
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () => setDState(() {
                                  sourceControllers.removeAt(i);
                                  linkControllers.removeAt(i);
                                }),
                                borderRadius: BorderRadius.circular(4),
                                child: Icon(Icons.remove_circle_outline, size: 16, color: Colors.grey[400]),
                              ),
                            ],
                          ]),
                        )),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => setDState(() {
                            sourceControllers.add(TextEditingController());
                            linkControllers.add(TextEditingController());
                          }),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!, style: BorderStyle.solid),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add, size: 14, color: Colors.grey[500]),
                                const SizedBox(width: 4),
                                Text('Aggiungi fonte', style: TextStyle(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // ── Actions ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                  child: Row(
                    children: [
                      Text(
                        '* obbligatori',
                        style: TextStyle(fontSize: 9, color: Colors.grey[400]),
                      ),
                      const Spacer(),
                      OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          side: BorderSide(color: Colors.grey[300]!),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text('Annulla', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        onPressed: () {
                          final company = companyCtrl.text.trim();
                          final event = eventCtrl.text.trim();
                          final year = int.tryParse(yearCtrl.text.trim());
                          if (company.isEmpty || event.isEmpty || year == null) return;
                          final newEvent = _TimelineEvent(
                            year: year,
                            company: company,
                            event: event,
                            isSuccess: isSuccess,
                            isCustom: true,
                            description: descCtrl.text.trim(),
                            valuation: valuationCtrl.text.trim().isEmpty ? null : valuationCtrl.text.trim(),
                            revenue: revenueCtrl.text.trim().isEmpty ? null : revenueCtrl.text.trim(),
                            multiple: multipleCtrl.text.trim().isEmpty ? null : multipleCtrl.text.trim(),
                            acquirer: acquirerCtrl.text.trim().isEmpty ? null : acquirerCtrl.text.trim(),
                            source: sourceControllers.map((c) => c.text.trim()).where((s) => s.isNotEmpty).join(' | '),
                            link: linkControllers.map((c) => c.text.trim()).where((s) => s.isNotEmpty).join(' | ').isEmpty
                                ? null
                                : linkControllers.map((c) => c.text.trim()).where((s) => s.isNotEmpty).join(' | '),
                          );
                          setState(() {
                            _customEvents.add(newEvent);
                            _selectedEventIdx = null;
                            _detailSlideCtrl.reset();
                          });
                          Navigator.pop(ctx);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.add_circle_outline, size: 15),
                        label: const Text(
                          'Aggiungi',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  void _confirmDeleteEvent(_TimelineEvent event) {
    final color = event.isSuccess ? const Color(0xFF2E7D32) : const Color(0xFFC62828);
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Red header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFE53935), Color(0xFFEF5350)],
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.delete_forever, color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Conferma Eliminazione',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
                child: Column(
                  children: [
                    // Event summary card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: color.withValues(alpha: 0.15)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8, height: 8,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(event.company,
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
                                Text('${event.event} · ${event.year}',
                                    style: TextStyle(fontSize: 9.5, color: Colors.grey[600])),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Sei sicuro di voler eliminare questo evento?\nQuesta azione non può essere annullata.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11.5, color: Colors.grey[700], height: 1.4),
                    ),
                  ],
                ),
              ),
              // Actions
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: Row(
                  children: [
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        foregroundColor: Colors.grey[600],
                      ),
                      child: const Text('Annulla', style: TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _detailSlideCtrl.reverse().then((_) {
                          if (mounted) {
                            setState(() {
                              if (event.isCustom) {
                                _customEvents.removeWhere((e) =>
                                    e.company == event.company && e.event == event.event && e.year == event.year);
                              } else {
                                _deletedPresets.add(_eventKey(event));
                              }
                              _selectedEventIdx = null;
                            });
                          }
                        });
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFE53935),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(Icons.delete_outline, size: 15),
                      label: const Text('Elimina', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _dialogField(
    TextEditingController ctrl,
    String label, {
    int maxLines = 1,
    bool isNumber = false,
    IconData? icon,
    bool required_ = false,
  }) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: required_ ? '$label *' : label,
        hintStyle: TextStyle(fontSize: 11.5, color: Colors.grey[600], fontWeight: FontWeight.w400),
        prefixIcon: icon != null
            ? Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Icon(icon, size: 15, color: widget.accent.withValues(alpha: 0.6)),
              )
            : null,
        prefixIconConstraints: const BoxConstraints(minWidth: 22, minHeight: 0),
        isDense: true,
        contentPadding: const EdgeInsets.only(bottom: 8, top: 4),
        border: UnderlineInputBorder(borderSide: BorderSide(color: widget.accent.withValues(alpha: 0.3))),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: widget.accent.withValues(alpha: 0.3))),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: widget.accent, width: 2)),
      ),
    );
  }

  Widget _buildEventDetail(ThemeData theme, _TimelineEvent event) {
    final isSuccess = event.isSuccess;
    final color = event.company == 'Our Company'
        ? const Color(0xFFFF8F00)
        : isSuccess
            ? const Color(0xFF2E7D32)
            : const Color(0xFFC62828);

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isSuccess ? Icons.trending_up : Icons.trending_down,
                  size: 14,
                  color: color,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${event.company} — ${event.event}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text('${event.year}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
                ),
              ],
            ),
            if (event.valuation != null || event.revenue != null || event.multiple != null) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (event.valuation != null) _detailBadge('Val.', event.valuation!, color),
                  if (event.revenue != null) _detailBadge('Rev.', event.revenue!, Colors.blueGrey),
                  if (event.multiple != null) _detailBadge('Mult.', event.multiple!, Colors.indigo),
                  if (event.acquirer != null) _detailBadge('Acquirente', event.acquirer!, Colors.teal),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Text(event.description, style: TextStyle(fontSize: 11, color: Colors.grey[700], height: 1.4)),
            if (event.lesson.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF8F00).withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFFF8F00).withValues(alpha: 0.15)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lightbulb_outline, size: 13, color: Colors.amber[700]),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        event.lesson,
                        style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: Colors.grey[800], height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (event.link != null && event.link!.isNotEmpty) ...[
              const SizedBox(height: 4),
              InkWell(
                onTap: () {
                  // Copy link — in web could use url_launcher
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Link: ${event.link}'), duration: const Duration(seconds: 3)),
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.link, size: 11, color: Colors.blue[600]),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        event.link!,
                        style: TextStyle(fontSize: 9, color: Colors.blue[600], decoration: TextDecoration.underline),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (event.source.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Fonte: ${event.source}', style: TextStyle(fontSize: 9, color: Colors.grey[400])),
            ],
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () => _confirmDeleteEvent(event),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.playlist_remove, size: 13, color: Colors.red[400]),
                      const SizedBox(width: 5),
                      Text('Rimuovi dalla timeline', style: TextStyle(fontSize: 10, color: Colors.red[400], fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailBadge(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label ', style: TextStyle(fontSize: 9, color: Colors.grey[500])),
          Text(value, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  Widget _buildPositioningBox(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFFFF8F00).withValues(alpha: 0.06), const Color(0xFFFF8F00).withValues(alpha: 0.02)],
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFF8F00).withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.star_rounded, size: 14, color: Colors.amber[700]),
              const SizedBox(width: 6),
              Text('Dove si posiziona Our Company', style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber[800],
              )),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Our Company entra nel mercato dopo che la bolla è scoppiata e i modelli insostenibili sono stati eliminati. '
            'Il settore è stato ripulito. Restano in piedi solo i business con margini reali, prodotto differenziato e modello leggero. '
            'Our Company ha tutte e tre queste caratteristiche: prodotto DOP non replicabile, tracciabilità unica, componente ESG/CSRD, '
            'logistica leggera (shelf-stable), margini sani dal giorno 1.',
            style: TextStyle(fontSize: 10, color: Colors.grey[700], height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessiTable(ThemeData theme) {
    const color = Color(0xFF2E7D32);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTag(label: 'Storie di Successo', icon: Icons.emoji_events, color: color),
        const SizedBox(height: 6),
        Table(
          columnWidths: const {
            0: FlexColumnWidth(2.0),
            1: FlexColumnWidth(1.6),
            2: FlexColumnWidth(0.8),
            3: FlexColumnWidth(1.8),
            4: FlexColumnWidth(1.4),
            5: FlexColumnWidth(1.6),
            6: FlexColumnWidth(1.5),
            7: FixedColumnWidth(28),
          },
          children: [
            TableRow(
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: color.withValues(alpha: 0.3)))),
              children: [...['Azienda', 'Tipo', 'Anno', 'Valutazione', 'Revenue', 'Multiplo', 'Acquirente']
                  .map((h) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(h, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: color)),
                  )),
                const SizedBox.shrink(), // header for delete col
              ],
            ),
            for (var i = 0; i < _successiData.length; i++)
              TableRow(
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.08)))),
                children: [
                  _tCell(_successiData[i].$1, bold: true),
                  _tCell(_successiData[i].$2),
                  _tCell(_successiData[i].$3),
                  _tCell(_successiData[i].$4, color: color),
                  _tCell(_successiData[i].$5),
                  _tCell(_successiData[i].$6, color: Colors.indigo),
                  _tCell(_successiData[i].$7),
                  _tableDeleteBtn(() => _confirmRemoveTableRow(
                    _successiData[i].$1, _successiData[i].$2, _successiData[i].$3,
                    isSuccess: true, index: i,
                  )),
                ],
              ),
          ],
        ),
        const SizedBox(height: 6),
        _tableAddRow(
          color: color,
          onTap: () => _showAddTableRowDialog(isSuccess: true),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'Pattern successo: brand forte e differenziato, canale D2C con cliente fedele, prodotto premium non sostituibile, acquisizione da corporation strategica.',
            style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: Colors.grey[700]),
          ),
        ),
      ],
    );
  }

  Widget _buildFallimentiTable(ThemeData theme) {
    const color = Color(0xFFC62828);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTag(label: 'Storie di Fallimento', icon: Icons.warning_amber, color: color),
        const SizedBox(height: 6),
        Table(
          columnWidths: const {
            0: FlexColumnWidth(2.0),
            1: FlexColumnWidth(1.6),
            2: FlexColumnWidth(0.8),
            3: FlexColumnWidth(1.8),
            4: FlexColumnWidth(1.2),
            5: FlexColumnWidth(1.6),
            6: FlexColumnWidth(2.0),
            7: FixedColumnWidth(28),
          },
          children: [
            TableRow(
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: color.withValues(alpha: 0.3)))),
              children: [...['Azienda', 'Tipo', 'Anno', 'Picco Val.', 'Revenue', 'Esito', 'Investitori']
                  .map((h) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(h, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: color)),
                  )),
                const SizedBox.shrink(),
              ],
            ),
            for (var i = 0; i < _fallimentiData.length; i++)
              TableRow(
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.08)))),
                children: [
                  _tCell(_fallimentiData[i].$1, bold: true),
                  _tCell(_fallimentiData[i].$2),
                  _tCell(_fallimentiData[i].$3),
                  _tCell(_fallimentiData[i].$4, color: color),
                  _tCell(_fallimentiData[i].$5),
                  _tCell(_fallimentiData[i].$6, color: Colors.red[800]),
                  _tCell(_fallimentiData[i].$7, color: Colors.red[400]),
                  _tableDeleteBtn(() => _confirmRemoveTableRow(
                    _fallimentiData[i].$1, _fallimentiData[i].$2, _fallimentiData[i].$3,
                    isSuccess: false, index: i,
                  )),
                ],
              ),
          ],
        ),
        const SizedBox(height: 6),
        _tableAddRow(
          color: color,
          onTap: () => _showAddTableRowDialog(isSuccess: false),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'Pattern fallimento: prodotto generico sostituibile, dipendenza da sussidi e promozioni, logistica del fresco pesantissima, espansione folle senza unit economics, zero moat difendibile.',
            style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: Colors.grey[700]),
          ),
        ),
      ],
    );
  }

  Widget _buildMultipliMedi(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.blueGrey.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blueGrey.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('MULTIPLI MEDI DI SETTORE', style: TextStyle(
            fontSize: 10, fontWeight: FontWeight.w700, color: Colors.blueGrey[700], letterSpacing: 0.5,
          )),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _multBadge('Food Corp', '2.4-5.6x rev', const Color(0xFF2E7D32)),
              _multBadge('Tech/Platform', '1.5-4x rev', const Color(0xFF1565C0)),
              _multBadge('IPO listing', '1.7-4x rev', const Color(0xFF6A1B9A)),
              _multBadge('Distressed', '0.1-0.5x rev', const Color(0xFFC62828)),
              _multBadge('EBITDA (profitable)', '10-15x', const Color(0xFF00838F)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Range possibile Our Company: 2-4x revenue (premium per moat DOP + ESG/CSRD)',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFFFF8F00)),
          ),
        ],
      ),
    );
  }

  Widget _multBadge(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: TextStyle(fontSize: 9, color: Colors.grey[600])),
          Text(value, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }

  Widget _tCell(String text, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Text(text, style: TextStyle(
        fontSize: 10,
        fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
        color: color ?? Colors.grey[700],
      ), overflow: TextOverflow.ellipsis),
    );
  }

  Widget _tableDeleteBtn(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Container(
          width: 16,
          height: 16,
          decoration: const BoxDecoration(
            color: Colors.red,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.close, size: 10, color: Colors.white),
        ),
      ),
    );
  }

  Widget _tableAddRow({required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        decoration: BoxDecoration(
          border: Border.all(color: color.withValues(alpha: 0.25), style: BorderStyle.solid),
          borderRadius: BorderRadius.circular(6),
          color: color.withValues(alpha: 0.04),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_circle_outline, size: 13, color: color.withValues(alpha: 0.6)),
            const SizedBox(width: 5),
            Text('Aggiungi', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }

  void _showAddTableRowDialog({required bool isSuccess}) {
    final cols = isSuccess
        ? ['Azienda', 'Tipo', 'Anno', 'Valutazione', 'Revenue', 'Multiplo', 'Acquirente']
        : ['Azienda', 'Tipo', 'Anno', 'Picco Val.', 'Revenue', 'Esito', 'Investitori'];
    final controllers = List.generate(7, (_) => TextEditingController());
    final color = isSuccess ? const Color(0xFF2E7D32) : const Color(0xFFC62828);

    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(isSuccess ? Icons.emoji_events : Icons.warning_amber, size: 18, color: color),
                    const SizedBox(width: 8),
                    Text(
                      isSuccess ? 'Aggiungi Successo' : 'Aggiungi Fallimento',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < 7; i++) ...[
                  TextField(
                    controller: controllers[i],
                    style: const TextStyle(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: cols[i],
                      hintStyle: TextStyle(fontSize: 11.5, color: Colors.grey[600]),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      border: UnderlineInputBorder(borderSide: BorderSide(color: color.withValues(alpha: 0.3))),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: color.withValues(alpha: 0.3))),
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: color, width: 2)),
                    ),
                  ),
                  if (i < 6) const SizedBox(height: 6),
                ],
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text('Annulla', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        final vals = controllers.map((c) => c.text.trim().isEmpty ? '-' : c.text.trim()).toList();
                        setState(() {
                          final row = (vals[0], vals[1], vals[2], vals[3], vals[4], vals[5], vals[6]);
                          if (isSuccess) {
                            _successiData.add(row);
                          } else {
                            _fallimentiData.add(row);
                          }
                        });
                        Navigator.pop(ctx);
                      },
                      style: FilledButton.styleFrom(backgroundColor: color),
                      child: const Text('Aggiungi', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).then((_) {
      for (final c in controllers) {
        c.dispose();
      }
    });
  }

  void _confirmRemoveTableRow(
    String company, String type, String year, {
    required bool isSuccess,
    required int index,
  }) {
    final color = isSuccess ? const Color(0xFF2E7D32) : const Color(0xFFC62828);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: Row(
          children: [
            Icon(Icons.delete_outline, size: 18, color: color),
            const SizedBox(width: 8),
            const Expanded(child: Text('Rimuovi riga', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
          ],
        ),
        content: Text(
          'Rimuovere "$company ($type, $year)" dalla tabella?',
          style: const TextStyle(fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Annulla', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                if (isSuccess) {
                  _successiData.removeAt(index);
                } else {
                  _fallimentiData.removeAt(index);
                }
                // adjust selected event index if needed
              });
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: color),
            child: const Text('Rimuovi', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _HoverEventCard extends StatefulWidget {
  const _HoverEventCard({
    required this.dotColor,
    required this.isSelected,
    required this.isOurCompany,
    required this.event,
    required this.onTap,
    required this.onDelete,
  });

  final Color dotColor;
  final bool isSelected;
  final bool isOurCompany;
  final _TimelineEvent event;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  State<_HoverEventCard> createState() => _HoverEventCardState();
}

class _HoverEventCardState extends State<_HoverEventCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final dotColor = widget.dotColor;
    final isSelected = widget.isSelected;
    final isOurCompany = widget.isOurCompany;
    final e = widget.event;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 110,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: isSelected
                ? dotColor.withValues(alpha: 0.08)
                : dotColor.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isSelected
                  ? dotColor.withValues(alpha: 0.4)
                  : _hovered
                      ? dotColor.withValues(alpha: 0.3)
                      : dotColor.withValues(alpha: 0.12),
            ),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Container(
                        width: isOurCompany ? 12 : 8,
                        height: isOurCompany ? 12 : 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dotColor,
                          boxShadow: isSelected || isOurCompany
                              ? [BoxShadow(color: dotColor.withValues(alpha: 0.4), blurRadius: 4)]
                              : null,
                        ),
                        child: isOurCompany ? const Icon(Icons.star, size: 7, color: Colors.white) : null,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.company,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? dotColor : Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            e.event,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 7.5,
                              height: 1.2,
                              color: isSelected ? dotColor.withValues(alpha: 0.8) : Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Hover overlay — eye icon only
              if (_hovered)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Center(
                      child: Icon(Icons.visibility_outlined, size: 18, color: dotColor),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddEventCard extends StatefulWidget {
  const _AddEventCard({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_AddEventCard> createState() => _AddEventCardState();
}

class _AddEventCardState extends State<_AddEventCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _hovering = false;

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
            final offset = _ctrl.value * (5.0 + 3.0); // dashLength + gapLength
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: _hovering
                    ? Colors.grey.withValues(alpha: 0.06)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: CustomPaint(
                painter: _DashedBorderPainter(
                  color: _hovering
                      ? Colors.blueGrey.withValues(alpha: 0.5)
                      : Colors.grey.withValues(alpha: 0.3),
                  strokeWidth: _hovering ? 1.2 : 1.0,
                  borderRadius: 6,
                  dashOffset: offset,
                ),
                child: SizedBox(
                  width: 110,
                  height: 28,
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.add_rounded,
                        key: ValueKey(_hovering),
                        size: _hovering ? 18 : 14,
                        color: _hovering ? Colors.blueGrey : Colors.grey,
                      ),
                    ),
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

class _SectionTag extends StatelessWidget {
  const _SectionTag({required this.label, required this.icon, required this.color});
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.3)),
        const SizedBox(width: 6),
        Expanded(child: Divider(color: color.withAlpha(40), thickness: 0.5)),
      ],
    );
  }
}

class _PresetButton extends StatefulWidget {
  const _PresetButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.color,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;
  final bool compact;

  @override
  State<_PresetButton> createState() => _PresetButtonState();
}

class _PresetButtonState extends State<_PresetButton> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sel = widget.isSelected;
    final accent = widget.color;
    final cpt = widget.compact;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(cpt ? 10 : 14),
          gradient: sel
              ? LinearGradient(
                  colors: [accent.withAlpha(30), accent.withAlpha(15)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: sel ? null : (_hovering ? theme.colorScheme.surfaceContainerHighest : Colors.transparent),
          border: Border.all(
            color: sel ? accent : (_hovering ? accent.withAlpha(100) : theme.colorScheme.outlineVariant),
            width: sel ? 2 : 1,
          ),
          boxShadow: sel
              ? [BoxShadow(color: accent.withAlpha(30), blurRadius: 8, offset: const Offset(0, 2))]
              : [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(cpt ? 10 : 14),
            onTap: widget.onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: cpt ? 6 : 12, horizontal: cpt ? 8 : 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.all(cpt ? 4 : 7),
                    decoration: BoxDecoration(
                      gradient: sel
                          ? LinearGradient(colors: [accent, accent.withAlpha(180)])
                          : null,
                      color: sel ? null : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(cpt ? 8 : 10),
                      boxShadow: sel
                          ? [BoxShadow(color: accent.withAlpha(60), blurRadius: 6)]
                          : [],
                    ),
                    child: Icon(
                      widget.icon,
                      size: cpt ? 14 : 18,
                      color: sel ? Colors.white : Colors.grey[500],
                    ),
                  ),
                  SizedBox(width: cpt ? 6 : 12),
                  Flexible(
                    child: Text(
                      widget.label,
                      style: (cpt ? theme.textTheme.bodySmall : theme.textTheme.bodyMedium)?.copyWith(
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                        color: sel ? accent : theme.colorScheme.onSurfaceVariant,
                        letterSpacing: sel ? 0.2 : 0,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScenarioSlider extends StatelessWidget {
  const _ScenarioSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.suffix,
    required this.onChanged,
    this.divisions,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String suffix;
  final ValueChanged<double> onChanged;
  final int? divisions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double clampedValue = value.clamp(min, max);
    final String displayValue = clampedValue >= 1000
        ? NumberFormat('#,##0').format(clampedValue)
        : clampedValue.toStringAsFixed(
            clampedValue == clampedValue.roundToDouble() ? 0 : 1);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: Colors.grey[600])),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 3,
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape:
                    const RoundSliderOverlayShape(overlayRadius: 14),
              ),
              child: Slider(
                value: clampedValue,
                min: min,
                max: max,
                divisions: divisions ?? (max - min).toInt(),
                onChanged: onChanged,
              ),
            ),
          ),
          SizedBox(
            width: 60,
            child: Text(
              '$displayValue$suffix',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(45)),
        color: color.withAlpha(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: color.withAlpha(28),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 15),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  title,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// Compact helper widgets
// ═══════════════════════════════════════════════════

class _CompactSlider extends StatefulWidget {
  const _CompactSlider({
    required this.label,
    required this.displayValue,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.minLabel,
    required this.maxLabel,
    required this.onChanged,
    this.accent,
  });

  final String label;
  final String displayValue;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String minLabel;
  final String maxLabel;
  final ValueChanged<double> onChanged;
  final Color? accent;

  @override
  State<_CompactSlider> createState() => _CompactSliderState();
}

class _CompactSliderState extends State<_CompactSlider> {
  bool _editing = false;
  late TextEditingController _controller;
  double? _valueBeforeEdit;
  bool _syncingFromSlider = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _CompactSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Two-way sync: when slider moves, update text field
    if (_editing && !_syncingFromSlider && oldWidget.value != widget.value) {
      _controller.text = _formatRaw(widget.value);
    }
  }

  String _formatRaw(double v) {
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
  }

  void _startEditing() {
    _valueBeforeEdit = widget.value;
    _controller.text = _formatRaw(widget.value);
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    });
  }

  void _commitEdit() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      final parsed = double.tryParse(text);
      if (parsed != null) {
        widget.onChanged(parsed.clamp(widget.min, widget.max));
      }
    }
    setState(() {
      _editing = false;
      _valueBeforeEdit = null;
    });
  }

  void _cancelEdit() {
    if (_valueBeforeEdit != null) {
      widget.onChanged(_valueBeforeEdit!);
    }
    setState(() {
      _editing = false;
      _valueBeforeEdit = null;
    });
  }

  void _onSliderChanged(double v) {
    _syncingFromSlider = true;
    widget.onChanged(v);
    if (_editing) {
      _controller.text = _formatRaw(v);
    }
    _syncingFromSlider = false;
  }

  void _onTextChanged(String text) {
    final parsed = double.tryParse(text.trim());
    if (parsed != null) {
      final clamped = parsed.clamp(widget.min, widget.max);
      _syncingFromSlider = true;
      widget.onChanged(clamped);
      _syncingFromSlider = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accentColor = widget.accent ?? colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(widget.label,
                style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600, color: Colors.grey[600]),
                overflow: TextOverflow.ellipsis)),
            if (_editing)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 100,
                    height: 28,
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide(color: accentColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide(color: accentColor, width: 2),
                        ),
                      ),
                      onChanged: _onTextChanged,
                      onSubmitted: (_) => _commitEdit(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 5),
                    child: GestureDetector(
                      onTap: _commitEdit,
                      child: const Icon(Icons.check_circle, size: 20, color: Color(0xFF4CAF50)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 2, bottom: 5),
                    child: GestureDetector(
                      onTap: _cancelEdit,
                      child: const Icon(Icons.cancel, size: 20, color: Color(0xFFEF5350)),
                    ),
                  ),
                ],
              )
            else
              GestureDetector(
                onTap: _startEditing,
                child: MouseRegion(
                  cursor: SystemMouseCursors.text,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.displayValue,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.edit, size: 14, color: accentColor),
                    ],
                  ),
                ),
              ),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          ),
          child: Slider(
            value: widget.value,
            min: widget.min,
            max: widget.max,
            divisions: widget.divisions,
            onChanged: _onSliderChanged,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.minLabel,
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: colorScheme.onSurfaceVariant)),
              Text(widget.maxLabel,
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }
}

class _StructureChip extends StatefulWidget {
  const _StructureChip({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final Color accent;
  final VoidCallback onTap;

  @override
  State<_StructureChip> createState() => _StructureChipState();
}

class _StructureChipState extends State<_StructureChip> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sel = widget.isSelected;
    final accent = widget.accent;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: sel
              ? LinearGradient(
                  colors: [accent.withAlpha(30), accent.withAlpha(15)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: sel ? null : (_hovering ? theme.colorScheme.surfaceContainerHighest : Colors.transparent),
          border: Border.all(
            color: sel ? accent : (_hovering ? accent.withAlpha(100) : theme.colorScheme.outlineVariant),
            width: sel ? 2 : 1,
          ),
          boxShadow: sel
              ? [BoxShadow(color: accent.withAlpha(30), blurRadius: 8, offset: const Offset(0, 2))]
              : [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      gradient: sel
                          ? LinearGradient(colors: [accent, accent.withAlpha(180)])
                          : null,
                      color: sel ? null : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: sel
                          ? [BoxShadow(color: accent.withAlpha(60), blurRadius: 6)]
                          : [],
                    ),
                    child: Icon(
                      widget.icon,
                      size: 18,
                      color: sel ? Colors.white : Colors.grey[500],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      widget.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                        color: sel ? accent : theme.colorScheme.onSurfaceVariant,
                        letterSpacing: sel ? 0.2 : 0,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactOptionTile extends StatelessWidget {
  const _CompactOptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.enabled,
    required this.onToggle,
    this.extraWidgets = const [],
    this.accentColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool enabled;
  final ValueChanged<bool> onToggle;
  final List<Widget> extraWidgets;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final ac = accentColor ?? colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: enabled ? ac : colorScheme.outlineVariant,
          width: enabled ? 1.5 : 1,
        ),
        color: enabled ? ac.withAlpha(8) : Colors.transparent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: enabled
                      ? ac.withAlpha(35)
                      : colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(
                  icon,
                  color: enabled ? ac : Colors.grey,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: enabled ? ac : null,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 28,
                width: 40,
                child: FittedBox(
                  child: Switch(
                    value: enabled,
                    onChanged: onToggle,
                    activeColor: ac,
                    activeTrackColor: ac.withAlpha(80),
                  ),
                ),
              ),
            ],
          ),
          if (enabled && extraWidgets.isNotEmpty) ...[
            const SizedBox(height: 6),
            ...extraWidgets,
          ],
        ],
      ),
    );
  }
}

class _OptionDelta extends StatelessWidget {
  const _OptionDelta({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: color.withAlpha(15),
        border: Border.all(color: color.withAlpha(40)),
      ),
      child: Row(
        children: [
          Icon(Icons.arrow_forward, size: 12, color: color),
          const SizedBox(width: 6),
          Expanded(child: Text(
            text,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
          )),
        ],
      ),
    );
  }
}

class _MiniSlider extends StatefulWidget {
  const _MiniSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.suffix,
    required this.onChanged,
    this.accentColor,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String suffix;
  final ValueChanged<double> onChanged;
  final Color? accentColor;

  @override
  State<_MiniSlider> createState() => _MiniSliderState();
}

class _MiniSliderState extends State<_MiniSlider> {
  bool _editing = false;
  late TextEditingController _controller;
  bool _syncingFromSlider = false;

  static final _eurFmt = NumberFormat.currency(locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _MiniSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_editing && !_syncingFromSlider && oldWidget.value != widget.value) {
      _controller.text = _rawValue(widget.value);
    }
  }

  String _rawValue(double v) {
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  }

  String _displayValue(double v) {
    final s = widget.suffix;
    if (s == '%') return '${_rawValue(v)}%';
    if (s == ' anni') return '${v.round()} anni';
    if (s == ' mesi') return '${v.round()} mesi';
    if (s == ':1') return '${_rawValue(v)}:1';
    if (s.contains('\u20AC')) {
      // K€ or M€
      if (s.startsWith('K')) return _eurFmt.format(v * 1000);
      if (s.startsWith('M')) return _eurFmt.format(v * 1000000);
      return _eurFmt.format(v);
    }
    if (s.isEmpty && v >= 1000) return _eurFmt.format(v);
    return '${_rawValue(v)}$s';
  }

  void _startEditing() {
    _controller.text = _rawValue(widget.value);
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.selection = TextSelection(baseOffset: 0, extentOffset: _controller.text.length);
    });
  }

  void _commitEdit() {
    final parsed = double.tryParse(_controller.text.trim());
    if (parsed != null) {
      widget.onChanged(parsed.clamp(widget.min, widget.max));
    }
    setState(() => _editing = false);
  }

  void _cancelEdit() {
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ac = widget.accentColor ?? theme.colorScheme.primary;
    final clamped = widget.value.clamp(widget.min, widget.max);

    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(widget.label, style: theme.textTheme.labelSmall?.copyWith(color: ac)),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 2,
              activeTrackColor: ac,
              thumbColor: ac,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
            ),
            child: Slider(
              value: clamped,
              min: widget.min,
              max: widget.max,
              divisions: ((widget.max - widget.min) * 2).round().clamp(1, 100),
              onChanged: (v) {
                _syncingFromSlider = true;
                widget.onChanged(v);
                if (_editing) _controller.text = _rawValue(v);
                _syncingFromSlider = false;
              },
            ),
          ),
        ),
        SizedBox(
          width: 80,
          child: _editing
              ? SizedBox(
                  height: 24,
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: ac),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: ac)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: ac, width: 1.5)),
                    ),
                    onSubmitted: (_) => _commitEdit(),
                    onChanged: (text) {
                      final parsed = double.tryParse(text.trim());
                      if (parsed != null) {
                        _syncingFromSlider = true;
                        widget.onChanged(parsed.clamp(widget.min, widget.max));
                        _syncingFromSlider = false;
                      }
                    },
                    onTapOutside: (_) => _commitEdit(),
                  ),
                )
              : GestureDetector(
                  onTap: _startEditing,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.text,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: Text(
                            _displayValue(clamped),
                            style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: ac),
                            textAlign: TextAlign.end,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(Icons.edit, size: 10, color: ac),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _CalcRow extends StatelessWidget {
  const _CalcRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: bold
                ? theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600)
                : theme.textTheme.bodySmall,
          ),
          Text(
            value,
            style: bold
                ? theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  )
                : theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// Section label for option groups
// ═══════════════════════════════════════════════════
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.icon, required this.color});
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Divider(color: color.withAlpha(40), thickness: 1)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// Vesting timeline visual
// ═══════════════════════════════════════════════════
class _VestingTimeline extends StatelessWidget {
  const _VestingTimeline({
    required this.years,
    required this.cliffMonths,
    required this.schedule,
  });
  final int years;
  final int cliffMonths;
  final String schedule;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalMonths = years * 12;
    final cliffPercent = (1 / years * 100).toStringAsFixed(0);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFF1565C0).withAlpha(10),
        border: Border.all(color: const Color(0xFF1565C0).withAlpha(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Timeline Vesting', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: const Color(0xFF1565C0))),
          const SizedBox(height: 8),
          // Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 20,
              child: Row(
                children: [
                  // Cliff period (no vesting)
                  Expanded(
                    flex: cliffMonths,
                    child: Container(
                      color: Colors.grey[300],
                      alignment: Alignment.center,
                      child: Text('Cliff', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600, color: Colors.grey[600])),
                    ),
                  ),
                  // Cliff vest
                  Container(width: 2, color: const Color(0xFF4CAF50)),
                  // Post-cliff vesting
                  Expanded(
                    flex: totalMonths - cliffMonths,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF81C784), Color(0xFF4CAF50)],
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text('$schedule', style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('M0', style: theme.textTheme.labelSmall?.copyWith(fontSize: 9)),
              Text('M$cliffMonths: $cliffPercent% cliff', style: theme.textTheme.labelSmall?.copyWith(fontSize: 9, fontWeight: FontWeight.w600, color: const Color(0xFF4CAF50))),
              Text('M$totalMonths: 100%', style: theme.textTheme.labelSmall?.copyWith(fontSize: 9, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Bad leaver: quote non maturate tornano alla societ\u00E0',
            style: theme.textTheme.labelSmall?.copyWith(fontSize: 9, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

class _CompactAxisDropdown extends StatelessWidget {
  const _CompactAxisDropdown({
    required this.value,
    required this.items,
    required this.accent,
    required this.onChanged,
  });

  final String value;
  final List<String> items;
  final Color accent;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
        color: accent.withValues(alpha: 0.06),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          icon: Icon(Icons.arrow_drop_down, size: 16, color: accent),
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: accent),
          dropdownColor: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          focusColor: Colors.transparent,
          items: items
              .map((v) => DropdownMenuItem(value: v, child: Text(v)))
              .toList(),
          onChanged: (v) { if (v != null) onChanged(v); },
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// Sub-Toggle for nested boolean options
// ═══════════════════════════════════════════════════
class _SubToggle extends StatelessWidget {
  const _SubToggle({
    required this.label,
    required this.value,
    required this.onChanged,
    this.accentColor,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final ac = accentColor ?? Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            height: 22,
            width: 34,
            child: FittedBox(
              child: Switch(
                value: value,
                onChanged: onChanged,
                activeColor: ac,
                activeTrackColor: ac.withAlpha(80),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: value ? ac : Colors.grey[600],
                fontWeight: value ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// Add Custom Condition Button (dashed border + hover animation)
// ═══════════════════════════════════════════════════
class _AddConditionButton extends StatefulWidget {
  const _AddConditionButton({
    required this.accentColor,
    required this.onAdd,
  });

  final Color accentColor;
  final void Function(CustomCondition) onAdd;

  @override
  State<_AddConditionButton> createState() => _AddConditionButtonState();
}

class _AddConditionButtonState extends State<_AddConditionButton>
    with TickerProviderStateMixin {
  bool _hovered = false;
  bool _editing = false;
  late final AnimationController _animCtrl;
  late final Animation<double> _scaleAnim;
  late final AnimationController _marchCtrl;
  final _nameCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic),
    );
    _marchCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _marchCtrl.dispose();
    _nameCtrl.dispose();
    _noteCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isNotEmpty) {
      widget.onAdd(CustomCondition(name: name, description: _noteCtrl.text.trim()));
      _nameCtrl.clear();
      _noteCtrl.clear();
    }
    setState(() => _editing = false);
  }

  void _cancel() {
    setState(() {
      _editing = false;
      _nameCtrl.clear();
      _noteCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ac = widget.accentColor;

    if (_editing) {
      return Container(
        margin: const EdgeInsets.only(top: 2),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: ac.withAlpha(100)),
          color: ac.withAlpha(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 30,
              child: TextField(
                controller: _nameCtrl,
                focusNode: _focusNode,
                autofocus: true,
                style: TextStyle(fontSize: 11, color: ac, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  hintText: 'Nome condizione *',
                  hintStyle: TextStyle(fontSize: 11, color: ac.withAlpha(100)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: ac.withAlpha(80)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: ac, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _noteCtrl,
              minLines: 2,
              maxLines: null,
              style: TextStyle(fontSize: 11, color: Colors.grey[700]),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                hintText: 'Descrizione (opzionale)',
                hintStyle: TextStyle(fontSize: 11, color: Colors.grey[400]),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.withAlpha(80)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: ac.withAlpha(150)),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '* La condizione non avr\u00E0 impatto sul modello di calcolo',
                    style: TextStyle(fontSize: 9, color: Colors.grey[500], fontStyle: FontStyle.italic),
                  ),
                ),
                _MiniIconBtn(icon: Icons.check, color: ac, onTap: _submit),
                const SizedBox(width: 4),
                _MiniIconBtn(icon: Icons.close, color: Colors.grey, onTap: _cancel),
              ],
            ),
          ],
        ),
      );
    }

    return MouseRegion(
      onEnter: (_) {
        setState(() => _hovered = true);
        _animCtrl.forward();
        _marchCtrl.repeat();
      },
      onExit: (_) {
        setState(() => _hovered = false);
        _animCtrl.reverse();
        _marchCtrl.stop();
        _marchCtrl.reset();
      },
      cursor: SystemMouseCursors.click,
      child: AnimatedBuilder(
        animation: Listenable.merge([_animCtrl, _marchCtrl]),
        builder: (context, child) {
          final dashOffset = _marchCtrl.value * (5.0 + 3.0);
          return Transform.scale(
            scale: _scaleAnim.value,
            child: GestureDetector(
              onTap: () => setState(() => _editing = true),
              child: CustomPaint(
                painter: _DashedBorderPainter(
                  color: _hovered ? ac : ac.withAlpha(120),
                  strokeWidth: 1.5,
                  dashLength: 5,
                  gapLength: 3,
                  borderRadius: 10,
                  dashOffset: dashOffset,
                ),
                child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: (_hovered ? ac : ac.withAlpha(60)).withAlpha(35),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Icon(Icons.add, size: 16, color: _hovered ? ac : ac.withAlpha(150)),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Aggiungi condizione',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _hovered ? ac : ac.withAlpha(150),
                      ),
                    ),
                  ],
                ),
              ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Mini icon button for confirm/cancel in inline editing
class _MiniIconBtn extends StatelessWidget {
  const _MiniIconBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withAlpha(80)),
        ),
        child: Icon(icon, size: 14, color: color),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// Custom Condition Chip (removable)
// ═══════════════════════════════════════════════════
class _CustomConditionChip extends StatelessWidget {
  const _CustomConditionChip({
    required this.condition,
    required this.accentColor,
    required this.onRemove,
  });

  final CustomCondition condition;
  final Color accentColor;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: accentColor.withAlpha(80)),
          color: accentColor.withAlpha(8),
        ),
        child: Row(
          children: [
            Icon(Icons.edit_note, size: 14, color: accentColor),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    condition.name,
                    style: TextStyle(fontSize: 11, color: accentColor, fontWeight: FontWeight.w600),
                  ),
                  if (condition.description.isNotEmpty)
                    Text(
                      condition.description,
                      style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                    ),
                ],
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onRemove,
              child: Icon(Icons.close, size: 14, color: accentColor.withAlpha(150)),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// Dashed Border CustomPainter
// ═══════════════════════════════════════════════════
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

class _ActiveChipData {
  const _ActiveChipData(this.label, this.color, {this.custom = false});
  final String label;
  final Color color;
  final bool custom;
}

/// Small blue pill that groups the Notes + Chat buttons for a section header.
class _SectionCommsBox extends StatelessWidget {
  const _SectionCommsBox({required this.sectionKey});
  final String sectionKey;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1565C0).withValues(alpha: 0.18)
            : const Color(0xFF1565C0).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark
              ? const Color(0xFF1565C0).withValues(alpha: 0.25)
              : const Color(0xFF1565C0).withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SectionNotesButton(sectionKey: sectionKey, size: 24),
          const SizedBox(width: 8),
          SectionChatButton(sectionKey: sectionKey, size: 24),
        ],
      ),
    );
  }
}
