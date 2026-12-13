import 'package:material_ui/material_ui.dart';

import '../../daten/modelle/note.dart';
import 'note_attachment_section.dart';
import 'note_relation_section.dart';

/// Kompakte Fußzeile unter dem Textbereich: Anhänge, Standort und
/// verknüpfte Notizen. Wird bei sichtbarer Tastatur ausgeblendet.
class NoteFooter extends StatelessWidget {
  final Note note;
  final ValueChanged<String?> onOpenLink;
  final ValueChanged<Note> onOpenNote;

  const NoteFooter({
    super.key,
    required this.note,
    required this.onOpenLink,
    required this.onOpenNote,
  });

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      return const SizedBox.shrink();
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NoteAttachmentSection(
          note: note,
          compact: true,
          onOpenLink: onOpenLink,
        ),
        NoteRelationSection(note: note, compact: true, onOpenNote: onOpenNote),
      ],
    );
  }
}
