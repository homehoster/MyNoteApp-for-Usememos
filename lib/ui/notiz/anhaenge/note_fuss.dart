import 'package:material_ui/material_ui.dart';

import 'package:notiz_app/daten/notizen/note.dart';
import 'package:notiz_app/ui/notiz/anhaenge/note_attachment_section.dart';
import 'package:notiz_app/ui/notiz/anhaenge/note_linked_notes.dart';

/// Kompakte Fußzeile unter dem Textbereich: Anhänge, Standort und
/// verknüpfte Notizen. Wird bei sichtbarer Tastatur ausgeblendet.
class NoteFooter extends StatelessWidget {
  /// Die anzuzeigende Notiz mit ihren Anlagen und Verknüpfungen.
  final Note note;
  final ValueChanged<String?> onOpenLink;
  final ValueChanged<Note> onOpenNote;
  final bool keyboardVisible;

  const NoteFooter({
    super.key,
    required this.note,
    required this.onOpenLink,
    required this.onOpenNote,
    required this.keyboardVisible,
  });

  @override
  Widget build(BuildContext context) {
    if (keyboardVisible) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NoteAttachmentSection(
          note: note,
          compact: true,
          onOpenLink: onOpenLink,
        ),
        NoteRelationSection(
          note: note, 
          compact: true, 
          onOpenNote: onOpenNote
          ),
      ],
    );
  }
}
