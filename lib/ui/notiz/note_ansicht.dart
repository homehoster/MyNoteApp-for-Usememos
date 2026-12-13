import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

import '../../daten/modelle/note.dart';
import '../helfer/markdown_image_blocker.dart';
import '../helfer/note_toc.dart';
import '../helfer/task_doc.dart';
import 'note_fuss.dart';
import 'note_suported_edit.dart';

/// Ansicht (Modus 0) und Editor (Modus 1) der Notiz.
///
/// Beide Modi zeigen dieselben Segmente (Text und Listen); im Editor
/// ([editing] = true) sind die Textabschnitte direkt bearbeitbar. Der
/// Zustand liegt im Notizbildschirm, hier wird nur gezeichnet.
class NoteViewBody extends StatelessWidget {
  final Note note;
  final List<Segment> segments;
  final Map<Segment, GlobalKey> segmentKeys;
  final ScrollController scrollController;
  final bool editing;
  final TextEditingController Function(TextSeg segment) textControllerFor;
  final void Function(TextSeg segment, String value) onTextChanged;

  /// Antippen eines Links im Markdown (Notizsprung oder externer Link).
  final ValueChanged<String?> onLinkTap;
  final TaskEditCtx edit;
  final VoidCallback onChanged;
  final bool assistedEditingEnabled;
  final bool blockMarkdownImages;
  final ValueChanged<String?> onOpenLink;
  final ValueChanged<Note> onOpenNote;

  const NoteViewBody({
    super.key,
    required this.note,
    required this.segments,
    required this.segmentKeys,
    required this.scrollController,
    required this.editing,
    required this.textControllerFor,
    required this.onTextChanged,
    required this.onLinkTap,
    required this.edit,
    required this.onChanged,
    required this.assistedEditingEnabled,
    required this.blockMarkdownImages,
    required this.onOpenLink,
    required this.onOpenNote,
  });

  Widget _segment(TextSeg seg) {
    if (seg.text.trim().isEmpty && !editing) return const SizedBox.shrink();
    if (editing) {
      return TextField(
        controller: textControllerFor(seg),
        maxLines: null,
        onChanged: (value) => onTextChanged(seg, value),
        decoration: const InputDecoration(border: InputBorder.none),
      );
    }
    return MarkdownBody(
      data: removeHtmlAnchorTags(seg.text),
      onTapLink: (t, href, title) => onLinkTap(href),
      imageBuilder: blockMarkdownImages ? blockedMarkdownImage : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SelectionArea(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                for (final seg in segments)
                  KeyedSubtree(
                    key: segmentKeys.putIfAbsent(seg, GlobalKey.new),
                    child: seg is TextSeg
                        ? _segment(seg)
                        : TaskSegView(
                            key: ObjectKey(seg),
                            seg: seg as TaskSeg,
                            edit: edit,
                            onChanged: onChanged,
                            onOpenLink: onLinkTap,
                            assistedEditingEnabled: assistedEditingEnabled,
                            textEditable: editing || assistedEditingEnabled,
                            blockMarkdownImages: blockMarkdownImages,
                          ),
                  ),
              ],
            ),
          ),
        ),
        NoteFooter(note: note, onOpenLink: onOpenLink, onOpenNote: onOpenNote),
      ],
    );
  }
}
