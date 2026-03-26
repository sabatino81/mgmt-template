import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mgmt_template/l10n/app_localizations.dart';
import 'package:mgmt_template/features/deal_notes/models/deal_note.dart';
import 'package:mgmt_template/features/deal_notes/presentation/note_card.dart';
import 'package:mgmt_template/features/deal_notes/presentation/note_editor_dialog.dart';
import 'package:mgmt_template/features/deal_notes/presentation/note_status_badge.dart';
import 'package:mgmt_template/features/deal_notes/providers/deal_notes_providers.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';

class NotesPanel extends ConsumerWidget {
  const NotesPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final simId = ref.watch(activeSimulationIdProvider);
    final viewMode = ref.watch(notesViewModeProvider);
    final statusFilter = ref.watch(notesStatusFilterProvider);
    final sectionFilter = ref.watch(notesSectionFilterProvider);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(-4, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          _PanelHeader(
            onClose: () => ref.read(notesPanelOpenProvider.notifier).set(false),
          ),

          // View mode selector + filters
          _ViewModeBar(
            viewMode: viewMode,
            statusFilter: statusFilter,
            sectionFilter: sectionFilter,
          ),

          // Content
          Expanded(
            child: simId == null
                ? Center(child: Text(AppLocalizations.of(context)!.noSelectedDeal))
                : _NotesContent(
                    simulationId: simId,
                    viewMode: viewMode,
                    statusFilter: statusFilter,
                    sectionFilter: sectionFilter,
                  ),
          ),

          // FAB-like create button
          if (simId != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _showNoteEditor(context, simId, sectionFilter),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(AppLocalizations.of(context)!.newNote),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2D6A4F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showNoteEditor(BuildContext context, String simId, String? sectionKey) {
    showDialog<bool>(
      context: context,
      builder: (_) => NoteEditorDialog(
        simulationId: simId,
        initialSectionKey: sectionKey,
      ),
    );
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2D6A4F), Color(0xFF245A42)],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        children: [
          const Icon(Icons.sticky_note_2_rounded, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Note & Appunti',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white70, size: 20),
            onPressed: onClose,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _ViewModeBar extends ConsumerWidget {
  const _ViewModeBar({
    required this.viewMode,
    required this.statusFilter,
    required this.sectionFilter,
  });
  final NotesViewMode viewMode;
  final String? statusFilter;
  final String? sectionFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.3)),
        ),
      ),
      child: Column(
        children: [
          // View mode tabs
          Row(
            children: [
              _viewTab(ref, Icons.list, 'Lista', NotesViewMode.list, viewMode),
              _viewTab(ref, Icons.view_kanban, 'Kanban', NotesViewMode.kanban, viewMode),
              _viewTab(ref, Icons.folder_open, 'Sezione', NotesViewMode.section, viewMode),
              _viewTab(ref, Icons.timeline, 'Timeline', NotesViewMode.timeline, viewMode),
            ],
          ),
          const SizedBox(height: 4),
          // Filters
          Row(
            children: [
              // Status filter
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterChip(
                        ref,
                        'Tutti',
                        statusFilter == null,
                        () => ref.read(notesStatusFilterProvider.notifier).set(null),
                      ),
                      for (final s in NoteStatus.ordered)
                        _filterChip(
                          ref,
                          NoteStatus.labels[s]!,
                          statusFilter == s,
                          () => ref.read(notesStatusFilterProvider.notifier).set(s),
                        ),
                    ],
                  ),
                ),
              ),
              // Clear section filter
              if (sectionFilter != null)
                GestureDetector(
                  onTap: () => ref.read(notesSectionFilterProvider.notifier).set(null),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.filter_alt_off, size: 12, color: cs.primary),
                        const SizedBox(width: 2),
                        Text(
                          sectionFilter!,
                          style: TextStyle(fontSize: 10, color: cs.primary),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _viewTab(
    WidgetRef ref,
    IconData icon,
    String label,
    NotesViewMode mode,
    NotesViewMode current,
  ) {
    final active = mode == current;
    return Expanded(
      child: GestureDetector(
        onTap: () => ref.read(notesViewModeProvider.notifier).set(mode),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: active ? const Color(0xFF2D6A4F) : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 16, color: active ? const Color(0xFF2D6A4F) : Colors.grey),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: active ? FontWeight.bold : FontWeight.normal,
                  color: active ? const Color(0xFF2D6A4F) : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(WidgetRef ref, String label, bool active, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: active
                ? const Color(0xFF2D6A4F).withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: active
                  ? const Color(0xFF2D6A4F).withValues(alpha: 0.3)
                  : Colors.grey.withValues(alpha: 0.2),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              color: active ? const Color(0xFF2D6A4F) : Colors.grey[600],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotesContent extends ConsumerWidget {
  const _NotesContent({
    required this.simulationId,
    required this.viewMode,
    required this.statusFilter,
    required this.sectionFilter,
  });
  final String simulationId;
  final NotesViewMode viewMode;
  final String? statusFilter;
  final String? sectionFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(dealNotesProvider(simulationId));

    return notesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(AppLocalizations.of(context)!.errorGeneric(e.toString()))),
      data: (allNotes) {
        var notes = allNotes.toList();

        // Apply filters
        if (statusFilter != null) {
          notes = notes.where((n) => n.status == statusFilter).toList();
        }
        if (sectionFilter != null) {
          notes = notes.where((n) => n.sectionKey == sectionFilter).toList();
        }

        if (notes.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.note_outlined, size: 40, color: Colors.grey[300]),
                const SizedBox(height: 8),
                Text(
                  'Nessuna nota',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          );
        }

        switch (viewMode) {
          case NotesViewMode.list:
            return _NotesList(notes: notes, simulationId: simulationId);
          case NotesViewMode.kanban:
            return _NotesKanban(notes: notes, simulationId: simulationId);
          case NotesViewMode.section:
            return _NotesBySection(notes: notes, simulationId: simulationId);
          case NotesViewMode.timeline:
            return _NotesTimeline(notes: notes, simulationId: simulationId);
        }
      },
    );
  }
}

class _NotesList extends StatelessWidget {
  const _NotesList({required this.notes, required this.simulationId});
  final List<DealNote> notes;
  final String simulationId;

  @override
  Widget build(BuildContext context) {
    // Sort: blocking first, then by priority, then by date
    final sorted = [...notes]..sort((a, b) {
        if (a.status == NoteStatus.blocking && b.status != NoteStatus.blocking) return -1;
        if (b.status == NoteStatus.blocking && a.status != NoteStatus.blocking) return 1;
        final pOrder = ['urgent', 'important', 'normal', 'low'];
        final pa = pOrder.indexOf(a.priority);
        final pb = pOrder.indexOf(b.priority);
        if (pa != pb) return pa.compareTo(pb);
        return b.updatedAt.compareTo(a.updatedAt);
      });

    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: sorted.length,
      itemBuilder: (_, i) => NoteCard(
        note: sorted[i],
        onTap: () => _editNote(context, sorted[i]),
      ),
    );
  }

  void _editNote(BuildContext context, DealNote note) {
    showDialog<bool>(
      context: context,
      builder: (_) => NoteEditorDialog(
        simulationId: simulationId,
        existingNote: note,
      ),
    );
  }
}

class _NotesKanban extends StatelessWidget {
  const _NotesKanban({required this.notes, required this.simulationId});
  final List<DealNote> notes;
  final String simulationId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final status in NoteStatus.ordered)
            _KanbanColumn(
              status: status,
              notes: notes.where((n) => n.status == status).toList(),
              simulationId: simulationId,
              theme: theme,
            ),
        ],
      ),
    );
  }
}

class _KanbanColumn extends StatelessWidget {
  const _KanbanColumn({
    required this.status,
    required this.notes,
    required this.simulationId,
    required this.theme,
  });
  final String status;
  final List<DealNote> notes;
  final String simulationId;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Column header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                NoteStatusBadge(status: status, small: true),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    NoteStatus.labels[status] ?? status,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${notes.length}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          // Cards
          Expanded(
            child: ListView(
              children: notes
                  .map((n) => NoteCard(
                        note: n,
                        onTap: () => showDialog<bool>(
                          context: context,
                          builder: (_) => NoteEditorDialog(
                            simulationId: simulationId,
                            existingNote: n,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotesBySection extends StatelessWidget {
  const _NotesBySection({required this.notes, required this.simulationId});
  final List<DealNote> notes;
  final String simulationId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grouped = <String?, List<DealNote>>{};
    for (final n in notes) {
      grouped.putIfAbsent(n.sectionKey, () => []).add(n);
    }

    final sections = grouped.entries.toList()
      ..sort((a, b) => (a.key ?? 'zzz').compareTo(b.key ?? 'zzz'));

    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        for (final entry in sections) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Row(
              children: [
                Icon(_sectionIcon(entry.key), size: 14, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  _sectionLabel(entry.key),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '(${entry.value.length})',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          for (final n in entry.value)
            NoteCard(
              note: n,
              onTap: () => showDialog<bool>(
                context: context,
                builder: (_) => NoteEditorDialog(
                  simulationId: simulationId,
                  existingNote: n,
                ),
              ),
            ),
        ],
      ],
    );
  }

  static IconData _sectionIcon(String? key) {
    switch (key) {
      case 'struttura-deal': return Icons.architecture;
      case 'opzioni-speciali': return Icons.stars;
      case 'scenario': return Icons.trending_up;
      case 'cap-table': return Icons.pie_chart;
      case 'sensitivity': return Icons.tune;
      case 'exit': return Icons.exit_to_app;
      case 'comparables': return Icons.compare_arrows;
      case 'analytics': return Icons.analytics;
      default: return Icons.notes;
    }
  }

  static String _sectionLabel(String? key) {
    switch (key) {
      case 'struttura-deal': return 'Struttura Deal';
      case 'opzioni-speciali': return 'Opzioni Speciali';
      case 'scenario': return 'Scenario Builder';
      case 'cap-table': return 'Cap Table';
      case 'sensitivity': return 'Sensitivity';
      case 'exit': return 'Exit Simulator';
      case 'comparables': return 'Comparables';
      case 'analytics': return 'Advanced Analytics';
      default: return 'Generale';
    }
  }
}

class _NotesTimeline extends StatelessWidget {
  const _NotesTimeline({required this.notes, required this.simulationId});
  final List<DealNote> notes;
  final String simulationId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sorted = [...notes]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: sorted.length,
      itemBuilder: (_, i) {
        final note = sorted[i];
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timeline line + dot
            SizedBox(
              width: 24,
              child: Column(
                children: [
                  if (i > 0)
                    Container(width: 2, height: 8, color: theme.colorScheme.outlineVariant),
                  NoteStatusBadge(status: note.status, small: true),
                  if (i < sorted.length - 1)
                    Container(width: 2, height: 50, color: theme.colorScheme.outlineVariant),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: NoteCard(
                note: note,
                onTap: () => showDialog<bool>(
                  context: context,
                  builder: (_) => NoteEditorDialog(
                    simulationId: simulationId,
                    existingNote: note,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
