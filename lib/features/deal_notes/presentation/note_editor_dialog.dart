import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mgmt_template/l10n/app_localizations.dart';
import 'package:mgmt_template/features/deal_notes/models/deal_note.dart';
import 'package:mgmt_template/features/deal_notes/providers/deal_notes_providers.dart';

/// Dialog for creating or editing a deal note.
class NoteEditorDialog extends ConsumerStatefulWidget {
  const NoteEditorDialog({
    required this.simulationId,
    this.existingNote,
    this.initialSectionKey,
    this.initialSourceMessageId,
    super.key,
  });

  final String simulationId;
  final DealNote? existingNote;
  final String? initialSectionKey;
  final String? initialSourceMessageId;

  @override
  ConsumerState<NoteEditorDialog> createState() => _NoteEditorDialogState();
}

class _NoteEditorDialogState extends ConsumerState<NoteEditorDialog> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  String _status = NoteStatus.open;
  String? _waitingFor;
  String _visibility = NoteVisibility.internal;
  String _priority = 'normal';
  String? _sectionKey;
  final _selectedTags = <String>{};
  bool _saving = false;

  bool get _isEditing => widget.existingNote != null;

  @override
  void initState() {
    super.initState();
    final n = widget.existingNote;
    _titleCtrl = TextEditingController(text: n?.title ?? '');
    _bodyCtrl = TextEditingController(text: n?.body ?? '');
    if (n != null) {
      _status = n.status;
      _waitingFor = n.waitingFor;
      _visibility = n.visibility;
      _priority = n.priority;
      _sectionKey = n.sectionKey;
      _selectedTags.addAll(n.tags);
    } else {
      _sectionKey = widget.initialSectionKey;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;
    setState(() => _saving = true);

    final repo = ref.read(dealNotesRepositoryProvider);
    try {
      if (_isEditing) {
        await repo.updateNote(
          widget.existingNote!.id,
          title: title,
          body: _bodyCtrl.text.trim(),
          status: _status,
          waitingFor: _waitingFor,
          visibility: _visibility,
          priority: _priority,
          tags: _selectedTags.toList(),
          sectionKey: _sectionKey,
        );
      } else {
        await repo.createNote(
          simulationId: widget.simulationId,
          title: title,
          body: _bodyCtrl.text.trim().isEmpty ? null : _bodyCtrl.text.trim(),
          sectionKey: _sectionKey,
          status: _status,
          waitingFor: _waitingFor,
          visibility: _visibility,
          priority: _priority,
          tags: _selectedTags.toList(),
          sourceMessageId: widget.initialSourceMessageId,
        );
      }
      // Invalidate notes list
      ref.invalidate(dealNotesProvider(widget.simulationId));
      ref.invalidate(dealNoteCountsProvider(widget.simulationId));
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    _isEditing ? Icons.edit_note_rounded : Icons.note_add_rounded,
                    color: const Color(0xFF2D6A4F),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isEditing ? AppLocalizations.of(context)!.editNote : AppLocalizations.of(context)!.newNote,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Title
              TextField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.title,
                  hintText: AppLocalizations.of(context)!.hintNoteTitle,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 12),

              // Body
              TextField(
                controller: _bodyCtrl,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.descriptionOptional,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                minLines: 2,
              ),
              const SizedBox(height: 16),

              // Status + Priority + Visibility row
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _buildDropdown<String>(
                    label: 'Stato',
                    value: _status,
                    items: NoteStatus.ordered
                        .map((s) => DropdownMenuItem(
                              value: s,
                              child: Text(NoteStatus.labels[s] ?? s),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() {
                      _status = v!;
                      if (_status != NoteStatus.waiting) _waitingFor = null;
                    }),
                  ),
                  if (_status == NoteStatus.waiting)
                    _buildDropdown<String>(
                      label: 'Attesa di',
                      value: _waitingFor ?? 'them',
                      items: const [
                        DropdownMenuItem(value: 'us', child: Text('Noi')),
                        DropdownMenuItem(value: 'them', child: Text('Loro')),
                      ],
                      onChanged: (v) => setState(() => _waitingFor = v),
                    ),
                  _buildDropdown<String>(
                    label: 'Priorità',
                    value: _priority,
                    items: const [
                      DropdownMenuItem(value: 'urgent', child: Text('Urgente')),
                      DropdownMenuItem(value: 'important', child: Text('Importante')),
                      DropdownMenuItem(value: 'normal', child: Text('Normale')),
                      DropdownMenuItem(value: 'low', child: Text('Bassa')),
                    ],
                    onChanged: (v) => setState(() => _priority = v!),
                  ),
                  _buildDropdown<String>(
                    label: 'Visibilità',
                    value: _visibility,
                    items: NoteVisibility.labels.entries
                        .map((e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value, overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _visibility = v!),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Section
              _buildDropdown<String?>(
                label: 'Sezione',
                value: _sectionKey,
                items: [
                  DropdownMenuItem(value: null, child: Text(AppLocalizations.of(context)!.noneGeneral)),
                  ..._sectionOptions
                      .map((e) => DropdownMenuItem(value: e.$1, child: Text(e.$2))),
                ],
                onChanged: (v) => setState(() => _sectionKey = v),
              ),
              const SizedBox(height: 12),

              // Tags
              Text('Tag', style: theme.textTheme.labelMedium),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: NoteTags.all.map((tag) {
                  final selected = _selectedTags.contains(tag);
                  return FilterChip(
                    label: Text(tag, style: const TextStyle(fontSize: 11)),
                    selected: selected,
                    onSelected: (v) => setState(() {
                      v ? _selectedTags.add(tag) : _selectedTags.remove(tag);
                    }),
                    selectedColor: cs.primary.withValues(alpha: 0.15),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(AppLocalizations.of(context)!.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check, size: 18),
                    label: Text(_isEditing ? AppLocalizations.of(context)!.save : AppLocalizations.of(context)!.createNote),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 2),
        DropdownButton<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          isDense: true,
          underline: const SizedBox.shrink(),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  static const _sectionOptions = [
    ('struttura-deal', 'Struttura Deal'),
    ('opzioni-speciali', 'Opzioni Speciali'),
    ('scenario', 'Scenario Builder'),
    ('cap-table', 'Cap Table'),
    ('sensitivity', 'Sensitivity'),
    ('exit', 'Exit Simulator'),
    ('comparables', 'Comparables'),
    ('analytics', 'Advanced Analytics'),
  ];
}
