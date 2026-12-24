import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as markdown;
import 'package:material_ui/material_ui.dart';

import 'note_search_bar.dart';

const _highlightBackground = Color(0xFFFFD54F);
const _highlightForeground = Color(0xFF1F1B16);

/// Markdown mit markierten Suchtreffern sowie passender Inline-Syntax.
class SearchMarkedMarkdown {
  final String data;
  final List<markdown.InlineSyntax> inlineSyntaxes;
  final Map<String, MarkdownElementBuilder> builders;

  SearchMarkedMarkdown._({
    required this.data,
    required this.inlineSyntaxes,
    required this.builders,
  });

  factory SearchMarkedMarkdown(String data, String query) {
    final markers = _unusedMarkers(data);
    final matches = findSearchMatches(data, query);
    final result = StringBuffer();
    var cursor = 0;
    for (final match in matches) {
      result
        ..write(data.substring(cursor, match.start))
        ..write(markers.$1)
        ..write(data.substring(match.start, match.end))
        ..write(markers.$2);
      cursor = match.end;
    }
    result.write(data.substring(cursor));

    return SearchMarkedMarkdown._(
      data: result.toString(),
      inlineSyntaxes: [SearchHitSyntax(markers.$1, markers.$2)],
      builders: {'search-hit': _SearchHitBuilder()},
    );
  }
}

(String, String) _unusedMarkers(String data) {
  const firstPrivateUse = 0xE000;
  const lastPrivateUse = 0xF8FF;
  final available = <String>[];
  for (
    var codePoint = firstPrivateUse;
    codePoint <= lastPrivateUse;
    codePoint++
  ) {
    final marker = String.fromCharCode(codePoint);
    if (!data.contains(marker)) available.add(marker);
    if (available.length == 2) return (available[0], available[1]);
  }
  throw StateError('Keine freien Markierungszeichen für Suchtreffer gefunden.');
}

class SearchHitSyntax extends markdown.InlineSyntax {
  final String startMarker;
  final String endMarker;

  SearchHitSyntax(this.startMarker, this.endMarker)
    : super(
        '${RegExp.escape(startMarker)}[\\s\\S]*?${RegExp.escape(endMarker)}',
      );

  @override
  bool onMatch(markdown.InlineParser parser, Match match) {
    final markedText = match[0]!;
    final text = markedText.substring(
      startMarker.length,
      markedText.length - endMarker.length,
    );
    parser.addNode(markdown.Element.text('search-hit', text));
    return true;
  }
}

class _SearchHitBuilder extends MarkdownElementBuilder {
  _SearchHitBuilder();

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    markdown.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    return Text(
      element.textContent,
      style: (preferredStyle ?? DefaultTextStyle.of(context).style).copyWith(
        color: _highlightForeground,
        backgroundColor: _highlightBackground,
      ),
    );
  }
}

/// Textcontroller, der Suchtreffer ohne Änderung des gespeicherten Textes färbt.
class SearchHighlightTextController extends TextEditingController {
  SearchHighlightTextController({super.text, String searchQuery = ''}) {
    _searchQuery = searchQuery;
  }

  String _searchQuery = '';

  set searchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final matches = findSearchMatches(text, _searchQuery);
    if (matches.isEmpty) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }

    final boundaries = <int>{0, text.length};
    for (final match in matches) {
      boundaries
        ..add(match.start)
        ..add(match.end);
    }
    final composing = value.composing;
    final hasComposing =
        withComposing &&
        composing.isValid &&
        !composing.isCollapsed &&
        composing.end <= text.length;
    if (hasComposing) {
      boundaries
        ..add(composing.start)
        ..add(composing.end);
    }

    final points = boundaries.toList()..sort();
    final spans = <TextSpan>[];
    var matchIndex = 0;
    for (var index = 0; index < points.length - 1; index++) {
      final start = points[index];
      final end = points[index + 1];
      if (start == end) continue;
      while (matchIndex < matches.length && matches[matchIndex].end <= start) {
        matchIndex++;
      }
      final isMatch =
          matchIndex < matches.length &&
          matches[matchIndex].start <= start &&
          matches[matchIndex].end >= end;
      final isComposing =
          hasComposing && start >= composing.start && end <= composing.end;
      spans.add(
        TextSpan(
          text: text.substring(start, end),
          style: style?.copyWith(
            color: isMatch ? _highlightForeground : null,
            backgroundColor: isMatch ? _highlightBackground : null,
            decoration: isComposing ? TextDecoration.underline : null,
          ),
        ),
      );
    }
    return TextSpan(style: style, children: spans);
  }
}
