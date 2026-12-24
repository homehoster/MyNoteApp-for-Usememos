import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

import '../../daten/modelle/note.dart';
import '../helfer/markdown_image_blocker.dart';
import '../helfer/markdown_table.dart';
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
      final tables = findMarkdownTables(seg.text);
      if (tables.isNotEmpty) {
        return _editableTextWithTables(seg, tables);
      }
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

  Widget _editableTextWithTables(
    TextSeg segment,
    List<MarkdownTableBlock> tables,
  ) {
    final children = <Widget>[];
    var cursor = 0;
    for (var index = 0; index < tables.length; index++) {
      final table = tables[index];
      if (table.start > cursor) {
        final start = cursor;
        final end = table.start;
        children.add(
          _InlineMarkdownText(
            key: ValueKey('text-$index'),
            value: segment.text.substring(start, end),
            onChanged: (value) => onTextChanged(
              segment,
              segment.text.replaceRange(start, end, value),
            ),
          ),
        );
      }
      children.add(
        MarkdownBody(
          data: segment.text.substring(table.start, table.end),
          onTapLink: (text, href, title) => onLinkTap(href),
          imageBuilder: blockMarkdownImages ? blockedMarkdownImage : null,
        ),
      );
      cursor = table.end;
    }
    if (cursor < segment.text.length) {
      final start = cursor;
      final end = segment.text.length;
      children.add(
        _InlineMarkdownText(
          key: const ValueKey('text-after-table'),
          value: segment.text.substring(start, end),
          onChanged: (value) => onTextChanged(
            segment,
            segment.text.replaceRange(start, end, value),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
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

class _InlineMarkdownText extends StatefulWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _InlineMarkdownText({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  State<_InlineMarkdownText> createState() => _InlineMarkdownTextState();
}

class _InlineMarkdownTextState extends State<_InlineMarkdownText> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );

  @override
  void didUpdateWidget(covariant _InlineMarkdownText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.value) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    maxLines: null,
    onChanged: widget.onChanged,
    decoration: const InputDecoration(border: InputBorder.none),
  );
}
