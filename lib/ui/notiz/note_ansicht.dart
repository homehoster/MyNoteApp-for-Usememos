import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

import '../../daten/modelle/note.dart';
import '../helfer/markdown_image_blocker.dart';
import '../helfer/markdown_table.dart';
import '../helfer/note_toc.dart';
import '../helfer/note_search_highlight.dart';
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
  final SearchHighlightTextController Function(TextSeg segment)
  textControllerFor;
  final void Function(TextSeg segment, String value) onTextChanged;

  /// Antippen eines Links im Markdown (Notizsprung oder externer Link).
  final ValueChanged<String?> onLinkTap;
  final TaskEditCtx edit;
  final VoidCallback onChanged;
  final bool assistedEditingEnabled;
  final bool blockMarkdownImages;
  final ValueChanged<String?> onOpenLink;
  final ValueChanged<Note> onOpenNote;
  final String searchQuery;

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
    required this.searchQuery,
  });

  Widget _segment(BuildContext context, TextSeg seg) {
    if (seg.text.trim().isEmpty && !editing) return const SizedBox.shrink();
    if (editing) {
      final tables = findMarkdownTables(seg.text);
      if (tables.isNotEmpty) {
        return _editableTextWithTables(context, seg, tables);
      }
      return TextField(
        controller: textControllerFor(seg),
        maxLines: null,
        onChanged: (value) => onTextChanged(seg, value),
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        decoration: const InputDecoration(border: InputBorder.none),
      );
    }
    final marked = SearchMarkedMarkdown(
      removeHtmlAnchorTags(seg.text),
      searchQuery,
    );
    return MarkdownBody(
      data: marked.data,
      onTapLink: (t, href, title) => onLinkTap(href),
      imageBuilder: blockMarkdownImages ? blockedMarkdownImage : null,
      inlineSyntaxes: marked.inlineSyntaxes,
      builders: marked.builders,
      styleSheet: MarkdownStyleSheet(
        p: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        tableHead: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        tableBody: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      ),
    );
  }

  Widget _editableTextWithTables(
    BuildContext context,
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
            searchQuery: searchQuery,
            onChanged: (value) => onTextChanged(
              segment,
              segment.text.replaceRange(start, end, value),
            ),
          ),
        );
      }
      children.add(
        _markdownTable(context, segment.text.substring(table.start, table.end)),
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
          searchQuery: searchQuery,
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

  Widget _markdownTable(BuildContext context, String data) {
    final marked = SearchMarkedMarkdown(data, searchQuery);
    return MarkdownBody(
      data: marked.data,
      onTapLink: (text, href, title) => onLinkTap(href),
      imageBuilder: blockMarkdownImages ? blockedMarkdownImage : null,
      inlineSyntaxes: marked.inlineSyntaxes,
      builders: marked.builders,
      styleSheet: MarkdownStyleSheet(
        p: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        tableHead: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        tableBody: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      ),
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
                        ? _segment(context, seg)
                        : TaskSegView(
                            key: ObjectKey(seg),
                            seg: seg as TaskSeg,
                            edit: edit,
                            onChanged: onChanged,
                            onOpenLink: onLinkTap,
                            assistedEditingEnabled: assistedEditingEnabled,
                            textEditable: editing || assistedEditingEnabled,
                            blockMarkdownImages: blockMarkdownImages,
                            searchQuery: searchQuery,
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
  final String searchQuery;
  final ValueChanged<String> onChanged;

  const _InlineMarkdownText({
    super.key,
    required this.value,
    required this.searchQuery,
    required this.onChanged,
  });

  @override
  State<_InlineMarkdownText> createState() => _InlineMarkdownTextState();
}

class _InlineMarkdownTextState extends State<_InlineMarkdownText> {
  late final SearchHighlightTextController _controller =
      SearchHighlightTextController(
        text: widget.value,
        searchQuery: widget.searchQuery,
      );

  @override
  void didUpdateWidget(covariant _InlineMarkdownText oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.searchQuery = widget.searchQuery;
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
    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
    decoration: const InputDecoration(border: InputBorder.none),
  );
}
