import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notiz_app/ui/gemeinsam/markdown/markdown_styles.dart';
import 'package:notiz_app/ui/gemeinsam/theme/theme.dart';

void main() {
  testWidgets('Markdown headings use the dark theme foreground', (
    tester,
  ) async {
    final theme = buildAppTheme(Brightness.dark);

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) => Scaffold(
            body: MarkdownBody(
              data: '# Überschrift',
              styleSheet: buildNoteMarkdownStyleSheet(context),
            ),
          ),
        ),
      ),
    );

    final markdown = tester.widget<MarkdownBody>(find.byType(MarkdownBody));
    final styleSheet = markdown.styleSheet!;
    expect([
      styleSheet.h1?.color,
      styleSheet.h2?.color,
      styleSheet.h3?.color,
      styleSheet.h4?.color,
      styleSheet.h5?.color,
      styleSheet.h6?.color,
    ], List.filled(6, theme.colorScheme.onSurface));
  });
}
