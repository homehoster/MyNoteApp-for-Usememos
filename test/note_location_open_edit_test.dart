import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notiz_app/daten/modelle/note.dart';
import 'package:notiz_app/ui/notiz/note_location_open_edit.dart';

void main() {
  testWidgets('Standortnamen-Dialog schließt über Abbrechen', (tester) async {
    await _pumpLocationTile(tester);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Standortnamen-Dialog schließt über Zurück', (tester) async {
    await _pumpLocationTile(tester);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpLocationTile(WidgetTester tester) async {
  final note = Note(
    id: 'note-1',
    content: 'Testnotiz',
    updated: DateTime(2026),
    location: const NoteLocation(latitude: 51.0, longitude: 7.0),
  );

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: NoteLocationTile(note: note, location: note.location!),
      ),
    ),
  );
}
