import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notiz_app/daten/zustand/app_state.dart';
import 'package:notiz_app/daten/notizen/note.dart';
import 'package:notiz_app/ui/hauptanzeige/home_screen.dart';
import 'package:notiz_app/ui/hauptanzeige/note_card.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('suche filtert nur die aktuell angezeigte Auswahl', (
    tester,
  ) async {
    final state = AppState();
    state.notes = [
      Note(
        id: 'auswahl',
        content: 'Passender Treffer',
        updated: DateTime.utc(2026),
        tags: ['arbeit'],
      ),
      Note(
        id: 'ausserhalb',
        content: 'Passender Treffer',
        updated: DateTime.utc(2026),
        tags: ['privat'],
      ),
    ];
    state.select(const NavigationTarget(NavigationKind.tag, 'arbeit'));

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: HomeScreen()),
      ),
    );

    await tester.tap(find.byIcon(Icons.search));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Treffer');
    await tester.pump();

    final cards = tester
        .widgetList<NoteCard>(find.byType(NoteCard))
        .map((card) => card.note.id)
        .toList();

    expect(cards, ['auswahl']);
  });
}
