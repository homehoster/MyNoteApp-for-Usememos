import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notiz_app/ui/gemeinsam/markdown/markdown_table.dart';
import 'package:notiz_app/ui/notiz/editor/note_table_editor.dart';

void main() {
  test('finds a table without changing surrounding Markdown', () {
    const markdown =
        'Vorher\n\n| Name | Wert |\n| --- | :---: |\n| A | B |\n\nNachher';

    final tables = findMarkdownTables(markdown);

    expect(tables, hasLength(1));
    expect(tables.single.rows, [
      ['Name', 'Wert'],
      ['A', 'B'],
    ]);
    expect(
      markdown.replaceRange(
        tables.single.start,
        tables.single.end,
        tables.single.markdown,
      ),
      markdown,
    );
  });

  test('serializes added columns and escaped pipe characters as Markdown', () {
    final markdown = serializeMarkdownTable([
      ['Name', 'Notiz'],
      ['A', 'Links | rechts'],
    ]);

    expect(
      markdown,
      '| Name | Notiz |\n| --- | --- |\n| A | Links \\| rechts |',
    );
  });

  test('does not recognize pipe text without a separator row as a table', () {
    expect(findMarkdownTables('| normaler Text | noch Text |'), isEmpty);
  });

  test('recognizes rows without optional outer pipes', () {
    final tables = findMarkdownTables('Name | Wert\n--- | ---\nA | B');

    expect(tables, hasLength(1));
    expect(tables.single.rows.last, ['A', 'B']);
  });

  testWidgets('guided editor creates a table with added row and column', (
    tester,
  ) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showNoteTableEditor(context, '');
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('table_add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('table_column_add'));
    await tester.tap(find.text('table_row_add'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(9));
    expect(find.byType(Table), findsOneWidget);

    await tester.tap(find.text('save').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('table_column_delete').last);
    await tester.tap(find.byTooltip('table_row_delete').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('save').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();

    expect(findMarkdownTables(result!), hasLength(1));
    expect(findMarkdownTables(result!).single.rows, hasLength(2));
    expect(findMarkdownTables(result!).single.rows.first, hasLength(2));
  });

  testWidgets('guided editor deletes a table and keeps surrounding text', (
    tester,
  ) async {
    const markdown = 'before\n\n| A | B |\n| --- | --- |\n| a | b |\n\nafter';
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showNoteTableEditor(context, markdown);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('delete').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();

    expect(findMarkdownTables(result!), isEmpty);
    expect(result, contains('before'));
    expect(result, contains('after'));
  });
}
