import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/features/deal_notes/data/deal_notes_repository.dart';
import 'package:mgmt_template/features/deal_notes/models/deal_note.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';

/// Repository singleton.
final dealNotesRepositoryProvider = Provider<DealNotesRepository>((ref) {
  return DealNotesRepository(Supabase.instance.client);
});

/// Whether the notes panel is open.
class NotesPanelOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void toggle() => state = !state;
  // ignore: use_setters_to_change_properties
  void set(bool value) => state = value;
}

final notesPanelOpenProvider =
    NotifierProvider<NotesPanelOpenNotifier, bool>(NotesPanelOpenNotifier.new);

/// Notes list for a deal — refetch on invalidation.
final dealNotesProvider =
    FutureProvider.family<List<DealNote>, String>((ref, simulationId) async {
  final repo = ref.read(dealNotesRepositoryProvider);
  return repo.fetchNotes(simulationId);
});

/// Notes for a specific section (used by section buttons).
final sectionNotesProvider = FutureProvider.family<List<DealNote>, ({String simId, String sectionKey})>(
    (ref, params) async {
  final repo = ref.read(dealNotesRepositoryProvider);
  return repo.fetchNotes(params.simId, sectionKey: params.sectionKey);
});

/// Note counts for badge display.
final dealNoteCountsProvider =
    FutureProvider.family<({int open, int blocking, int total}), String>(
        (ref, simulationId) async {
  final repo = ref.read(dealNotesRepositoryProvider);
  return repo.noteCounts(simulationId);
});

/// Total open + blocking count for badge in top bar.
final notesTotalBadgeProvider = Provider<int>((ref) {
  final simId = ref.watch(activeSimulationIdProvider);
  if (simId == null) return 0;
  final counts = ref.watch(dealNoteCountsProvider(simId));
  return counts.whenOrNull(
        data: (c) => c.open + c.blocking,
      ) ??
      0;
});

/// Current view mode for the notes panel.
class NotesViewModeNotifier extends Notifier<NotesViewMode> {
  @override
  NotesViewMode build() => NotesViewMode.list;
  // ignore: use_setters_to_change_properties
  void set(NotesViewMode mode) => state = mode;
}

final notesViewModeProvider =
    NotifierProvider<NotesViewModeNotifier, NotesViewMode>(
  NotesViewModeNotifier.new,
);

/// Active status filter for notes list.
class NotesStatusFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  // ignore: use_setters_to_change_properties
  void set(String? status) => state = status;
}

final notesStatusFilterProvider =
    NotifierProvider<NotesStatusFilterNotifier, String?>(
  NotesStatusFilterNotifier.new,
);

/// Active section filter.
class NotesSectionFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  // ignore: use_setters_to_change_properties
  void set(String? section) => state = section;
}

final notesSectionFilterProvider =
    NotifierProvider<NotesSectionFilterNotifier, String?>(
  NotesSectionFilterNotifier.new,
);

enum NotesViewMode { list, kanban, section, timeline }

/// Opens the notes panel, optionally filtered to a section.
void openNotesForSection(WidgetRef ref, String? sectionKey) {
  if (sectionKey != null) {
    ref.read(notesSectionFilterProvider.notifier).set(sectionKey);
  }
  ref.read(notesPanelOpenProvider.notifier).set(true);
}
