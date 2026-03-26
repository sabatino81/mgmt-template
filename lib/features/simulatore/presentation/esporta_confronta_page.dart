import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';
import 'package:mgmt_template/core/widgets/form/form.dart';

class EsportaConfrontaPage extends ConsumerStatefulWidget {
  const EsportaConfrontaPage({super.key});

  @override
  ConsumerState<EsportaConfrontaPage> createState() =>
      _EsportaConfrontaPageState();
}

class _EsportaConfrontaPageState extends ConsumerState<EsportaConfrontaPage> {
  // ── Salva & Confronta state ──
  final _nameController = TextEditingController();
  final _selectedForCompare = <int>{};
  bool _compareMode = false;

  final _savedScenarios = <_SavedScenario>[
    _SavedScenario(
      name: 'Base Case - \u20AC500K Equity',
      date: DateTime(2026, 3, 1),
      moic: '7.5x',
      irr: '68%',
    ),
    _SavedScenario(
      name: 'Conservative - \u20AC300K Mixed',
      date: DateTime(2026, 2, 28),
      moic: '3.2x',
      irr: '35%',
    ),
    _SavedScenario(
      name: 'Aggressive - \u20AC1M Equity',
      date: DateTime(2026, 2, 25),
      moic: '12.0x',
      irr: '95%',
    ),
  ];

  // ── Report state ──
  final _sections = <String, bool>{
    'Executive Summary': true,
    'Deal Structure': true,
    'Cap Table Evolution': true,
    'Scenario Analysis (P&L 5Y)': true,
    'Unit Economics': true,
    'Exit Simulation': true,
    'Return Analysis (MOIC/IRR)': true,
    'Sensitivity Matrix': false,
    'Comparables': false,
    'ESG Impact': true,
    'Data Room Summary': false,
    'Opzioni Speciali': false,
  };

  bool _generating = false;
  bool _generated = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormHeader(
              title: 'Esporta & Confronta',

              icon: Icons.save,
            ),
            const SizedBox(height: 24),

            // ═══════════════════════════════════
            // SECTION 1: Salva & Confronta
            // ═══════════════════════════════════
            _buildSalvaConfronta(theme, colorScheme),

            const SizedBox(height: 40),
            Divider(color: colorScheme.outlineVariant),
            const SizedBox(height: 24),

            // ═══════════════════════════════════
            // SECTION 2: Genera Report
            // ═══════════════════════════════════
            _buildGeneraReport(theme, colorScheme),
          ],
        ),
      ),
    );
  }

  // ── Salva & Confronta ──
  Widget _buildSalvaConfronta(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Save section
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Salva Scenario Attuale',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ModernTextField(
                        controller: _nameController,
                        label: 'Nome dello scenario',
                        hint: 'Nome dello scenario...',
                        prefixIcon: Icons.label,
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: () {
                        if (_nameController.text.isNotEmpty) {
                          setState(() {
                            _savedScenarios.insert(
                              0,
                              _SavedScenario(
                                name: _nameController.text,
                                date: DateTime.now(),
                                moic: '7.5x',
                                irr: '68%',
                              ),
                            );
                            _nameController.clear();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(AppLocalizations.of(context)!.scenarioSaved)),
                          );
                        }
                      },
                      icon: const Icon(Icons.save),
                      label: Text(AppLocalizations.of(context)!.save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Saved scenarios list
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Scenari Salvati',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: () {
                setState(() {
                  _compareMode = !_compareMode;
                  if (!_compareMode) _selectedForCompare.clear();
                });
              },
              icon: Icon(
                  _compareMode ? Icons.close : Icons.compare_arrows),
              label: Text(_compareMode ? AppLocalizations.of(context)!.cancel : AppLocalizations.of(context)!.compare),
            ),
          ],
        ),
        if (_compareMode)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Seleziona fino a 4 scenari da confrontare (${_selectedForCompare.length}/4)',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary,
              ),
            ),
          ),
        const SizedBox(height: 12),

        ..._savedScenarios.asMap().entries.map((entry) {
          final index = entry.key;
          final scenario = entry.value;
          final isSelected = _selectedForCompare.contains(index);

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              elevation: isSelected ? 2 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.outlineVariant,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                leading: _compareMode
                    ? Checkbox(
                        value: isSelected,
                        onChanged: (v) {
                          setState(() {
                            if (v == true &&
                                _selectedForCompare.length < 4) {
                              _selectedForCompare.add(index);
                            } else {
                              _selectedForCompare.remove(index);
                            }
                          });
                        },
                      )
                    : CircleAvatar(
                        backgroundColor: colorScheme.primaryContainer,
                        child: Icon(Icons.analytics,
                            color: colorScheme.primary),
                      ),
                title: Text(
                  scenario.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  '${scenario.date.day}/${scenario.date.month}/${scenario.date.year}',
                  style: theme.textTheme.bodySmall,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MetricChip(
                        label: 'MOIC',
                        value: scenario.moic,
                        color: const Color(0xFF4CAF50)),
                    const SizedBox(width: 8),
                    _MetricChip(
                        label: 'IRR',
                        value: scenario.irr,
                        color: const Color(0xFF2196F3)),
                    if (!_compareMode) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20),
                        onPressed: () {
                          setState(
                              () => _savedScenarios.removeAt(index));
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),

        // Compare view
        if (_compareMode && _selectedForCompare.length >= 2) ...[
          const SizedBox(height: 24),
          Text(
            'Confronto',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStatePropertyAll(
                  colorScheme.primaryContainer.withAlpha(80),
                ),
                columns: [
                  const DataColumn(label: Text('Metrica')),
                  ..._selectedForCompare.map((i) => DataColumn(
                        label: Text(
                          _savedScenarios[i].name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      )),
                ],
                rows: [
                  DataRow(cells: [
                    const DataCell(Text('MOIC')),
                    ..._selectedForCompare.map((i) =>
                        DataCell(Text(_savedScenarios[i].moic))),
                  ]),
                  DataRow(cells: [
                    const DataCell(Text('IRR')),
                    ..._selectedForCompare.map((i) =>
                        DataCell(Text(_savedScenarios[i].irr))),
                  ]),
                  DataRow(cells: [
                    const DataCell(Text('Struttura')),
                    ..._selectedForCompare.map((_) =>
                        const DataCell(Text('Equity'))),
                  ]),
                  DataRow(cells: [
                    const DataCell(Text('Exit Year')),
                    ..._selectedForCompare.map((_) =>
                        const DataCell(Text('Anno 5'))),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ── Genera Report ──
  Widget _buildGeneraReport(ThemeData theme, ColorScheme colorScheme) {
    final selectedCount = _sections.values.where((v) => v).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Genera Report',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Genera un report PDF professionale per gli investitori',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),

        // Section selection
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sezioni del Report',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$selectedCount/${_sections.length} selezionate',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => setState(() =>
                          _sections.updateAll((key, value) => true)),
                      child: Text(AppLocalizations.of(context)!.selectAll),
                    ),
                    TextButton(
                      onPressed: () => setState(() =>
                          _sections.updateAll((key, value) => false)),
                      child: Text(AppLocalizations.of(context)!.deselectAll),
                    ),
                  ],
                ),
                const Divider(),
                ..._sections.entries.map((entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: ModernSwitchTile(
                        title: entry.key,
                        value: entry.value,
                        onChanged: (v) {
                          setState(() => _sections[entry.key] = v);
                        },
                        compact: true,
                      ),
                    )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Report format
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Formato',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('PDF'),
                      selected: true,
                      onSelected: (_) {},
                    ),
                    ChoiceChip(
                      label: const Text('PowerPoint'),
                      selected: false,
                      onSelected: (_) {},
                    ),
                    ChoiceChip(
                      label: const Text('Excel'),
                      selected: false,
                      onSelected: (_) {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Generate button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton.icon(
            onPressed: selectedCount == 0 || _generating
                ? null
                : () async {
                    setState(() => _generating = true);
                    await Future<void>.delayed(
                        const Duration(seconds: 2));
                    setState(() {
                      _generating = false;
                      _generated = true;
                    });
                  },
            icon: _generating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.description),
            label: Text(
              _generating ? 'Generazione in corso...' : 'Genera Report',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),

        // Download area
        if (_generated) ...[
          const SizedBox(height: 24),
          Card(
            elevation: 2,
            color: colorScheme.primaryContainer.withAlpha(60),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFF4CAF50),
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Report Generato!',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Investment_Report.pdf',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.visibility),
                        label: const Text('Anteprima'),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.download),
                        label: Text(AppLocalizations.of(context)!.download),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.share),
                        label: const Text('Condividi'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 32),
      ],
    );
  }
}

class _SavedScenario {
  _SavedScenario({
    required this.name,
    required this.date,
    required this.moic,
    required this.irr,
  });

  final String name;
  final DateTime date;
  final String moic;
  final String irr;
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }
}
