import 'package:material_ui/material_ui.dart';

import 'package:notiz_app/daten/notizen/note.dart';
import 'package:notiz_app/core/locales.dart';
import 'package:notiz_app/ui/notiz/anhaenge/note_fuss.dart';

import 'note_toolbar.dart';

/// Markdown-Modus (Modus 2): Rohtext mit Werkzeugleiste.
class NoteMarkdownBody extends StatelessWidget {
  final Note note;
  final TextEditingController controller;
  final UndoHistoryController undoController;
  final ScrollController scrollController;
  final bool assistedEditingEnabled;

  /// Wird nach jeder Textänderung aufgerufen (löst das Speichern aus).
  final VoidCallback onChanged;
  final ValueChanged<String?> onOpenLink;
  final ValueChanged<Note> onOpenNote;
  final bool keyboardVisible;

  const NoteMarkdownBody({
    super.key,
    required this.note,
    required this.controller,
    required this.undoController,
    required this.scrollController,
    required this.assistedEditingEnabled,
    required this.onChanged,
    required this.onOpenLink,
    required this.onOpenNote,
    required this.keyboardVisible,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        NoteToolbar(
          controller: controller,
          undoController: undoController,
          assistedEditingEnabled: assistedEditingEnabled,
          onChanged: onChanged,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: controller,
              scrollController: scrollController,
              undoController: undoController,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              onChanged: (_) => onChanged(),
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: tr('write_note'),
              ),
            ),
          ),
        ),
        NoteFooter(
          note: note,
          onOpenLink: onOpenLink,
          onOpenNote: onOpenNote,
          keyboardVisible: keyboardVisible,
        ),
      ],
    );
  }
}
