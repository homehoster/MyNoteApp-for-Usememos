import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:notiz_app/daten/zustand/app_state.dart';
import 'package:notiz_app/daten/notizen/note.dart';
import 'package:notiz_app/ui/gemeinsam/suche/note_search_bar.dart';
import 'package:notiz_app/ui/notiz/anhaenge/note_fuss.dart';
import 'package:notiz_app/ui/notiz/ansicht/note_ansicht.dart';
import 'package:notiz_app/ui/notiz/editor/note_editor.dart';
import 'package:notiz_app/ui/notiz/editor/note_task_suported.dart';

void main() {
  testWidgets('note footer hides attachments while keyboard is visible', (
    tester,
  ) async {
    final note = Note(
      id: 'note',
      content: '',
      updated: DateTime(2026),
      attachments: const [
        NoteAttachment(
          name: 'attachments/test',
          filename: 'test.txt',
          type: 'text/plain',
        ),
      ],
    );

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: MaterialApp(
          home: Scaffold(
            body: NoteFooter(
              note: note,
              onOpenLink: (_) {},
              onOpenNote: (_) {},
              keyboardVisible: true,
            ),
          ),
        ),
      ),
    );
    expect(find.text('test.txt'), findsNothing);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: MaterialApp(
          home: Scaffold(
            body: NoteFooter(
              note: note,
              onOpenLink: (_) {},
              onOpenNote: (_) {},
              keyboardVisible: false,
            ),
          ),
        ),
      ),
    );
    expect(find.text('test.txt'), findsOneWidget);
  });

  testWidgets('note tables use the dark theme foreground', (tester) async {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
    );
    final segment = TextSeg('| Kopf | Wert |\n| --- | --- |\n| A | B |');
    final segments = [segment];
    final edit = TaskEditCtx(segments: () => segments, reuse: (_, _) {});
    final note = Note(
      id: 'note',
      content: segment.text,
      updated: DateTime(2026),
    );

    for (final editing in [false, true]) {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => AppState(),
          child: MaterialApp(
            theme: theme,
            home: Scaffold(
              body: NoteViewBody(
                note: note,
                segments: segments,
                segmentKeys: {},
                scrollController: ScrollController(),
                editing: editing,
                textControllerFor: (textSegment) =>
                    SearchHighlightTextController(text: textSegment.text),
                textFocusNodeFor: (_) => FocusNode(),
                onTextChanged: (_, _) {},
                onCursorChanged: (_) {},
                onLinkTap: (_) {},
                edit: edit,
                onChanged: () {},
                assistedEditingEnabled: false,
                blockMarkdownImages: false,
                onOpenLink: (_) {},
                onOpenNote: (_) {},
                searchQuery: '',
                keyboardVisible: false,
              ),
            ),
          ),
        ),
      );

      final markdown = tester.widget<MarkdownBody>(find.byType(MarkdownBody));
      expect(
        markdown.styleSheet?.tableHead?.color,
        theme.colorScheme.onSurface,
      );
      expect(
        markdown.styleSheet?.tableBody?.color,
        theme.colorScheme.onSurface,
      );
    }
  });

  testWidgets('task markdown and editor text use the dark theme foreground', (
    tester,
  ) async {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
    );
    final segment = TaskSeg([Task('Formatted task')]);
    final edit = TaskEditCtx(segments: () => [segment], reuse: (_, _) {});

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: TaskSegView(
            seg: segment,
            edit: edit,
            onChanged: () {},
            onOpenLink: (_) {},
            assistedEditingEnabled: false,
            textEditable: true,
            blockMarkdownImages: false,
            searchQuery: '',
          ),
        ),
      ),
    );

    final markdownBody = find.byType(MarkdownBody);
    final richText = tester.widget<RichText>(
      find.descendant(of: markdownBody, matching: find.byType(RichText)).first,
    );
    expect(richText.text.style?.color, theme.colorScheme.onSurface);

    await tester.tap(find.text('Formatted task'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).style?.color,
      theme.colorScheme.onSurface,
    );
  });

  testWidgets('task text remains editable without assisted editing', (
    tester,
  ) async {
    final segment = TaskSeg([Task('Editable task')]);
    final edit = TaskEditCtx(segments: () => [segment], reuse: (_, _) {});

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskSegView(
            seg: segment,
            edit: edit,
            onChanged: () {},
            onOpenLink: (_) {},
            assistedEditingEnabled: false,
            textEditable: true,
            blockMarkdownImages: false,
            searchQuery: '',
          ),
        ),
      ),
    );

    await tester.tap(find.text('Editable task'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('task suggestions appear above the edited row', (tester) async {
    final freshTask = Task('Existing');
    final existingTasks = TaskSeg([Task('Existing item')]);
    final edit = TaskEditCtx(segments: () => [existingTasks], reuse: (_, _) {})
      ..fresh = freshTask;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskSegView(
            seg: TaskSeg([freshTask]),
            edit: edit,
            onChanged: () {},
            onOpenLink: (_) {},
            assistedEditingEnabled: true,
            textEditable: true,
            blockMarkdownImages: false,
            searchQuery: '',
          ),
        ),
      ),
    );

    final suggestion = find.text('Existing item');
    final editor = find.byType(TextField);
    expect(suggestion, findsOneWidget);
    expect(
      tester.getTopLeft(suggestion).dy,
      lessThan(tester.getTopLeft(editor).dy),
    );
  });
}
