import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notiz_app/ui/gemeinsam/suche/note_search_bar.dart';

void main() {
  testWidgets('renders case-insensitive note search hits with a background', (
    tester,
  ) async {
    final marked = SearchMarkedMarkdown('A note and another NOTE', 'note');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownBody(
            data: marked.data,
            inlineSyntaxes: marked.inlineSyntaxes,
            builders: marked.builders,
          ),
        ),
      ),
    );

    final hits = tester.widgetList<Text>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            (widget.data == 'note' || widget.data == 'NOTE') &&
            widget.style?.backgroundColor == const Color(0xFFFFD54F),
      ),
    );
    expect(hits.map((hit) => hit.data), ['note', 'NOTE']);
  });

  testWidgets('text controller highlights matches without changing its text', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );
    final controller = SearchHighlightTextController(
      text: 'First note, second NOTE',
      searchQuery: 'note',
    );
    addTearDown(controller.dispose);

    final span = controller.buildTextSpan(
      context: tester.element(find.byType(Scaffold)),
      style: const TextStyle(fontSize: 14),
      withComposing: false,
    );

    expect(controller.text, 'First note, second NOTE');
    expect(
      (span.children ?? const <InlineSpan>[])
          .whereType<TextSpan>()
          .where((child) => child.style?.backgroundColor != null)
          .map((child) => child.text),
      ['note', 'NOTE'],
    );
  });
}
