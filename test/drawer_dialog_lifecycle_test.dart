import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notiz_app/daten/zustand/app_state.dart';
import 'package:notiz_app/ui/hauptanzeige/home_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Ansicht-Dialog übersteht das Schließen des Seitenmenüs', (
    tester,
  ) async {
    final state = AppState();
    addTearDown(state.dispose);
    await _pumpHome(tester, state);

    await _openDrawer(tester);
    final addButtons = find.descendant(
      of: find.byType(Drawer),
      matching: find.byIcon(Icons.add),
    );
    await tester.tap(addButtons.last);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    tester.state<ScaffoldState>(find.byType(Scaffold)).closeDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('Bereich-Dialog übersteht das Schließen des Seitenmenüs', (
    tester,
  ) async {
    final state = AppState()..spacesSupported = true;
    addTearDown(state.dispose);
    await _pumpHome(tester, state);

    await _openDrawer(tester);
    final addButtons = find.descendant(
      of: find.byType(Drawer),
      matching: find.byIcon(Icons.add),
    );
    await tester.tap(addButtons.first);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    tester.state<ScaffoldState>(find.byType(Scaffold)).closeDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpHome(WidgetTester tester, AppState state) async {
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: state,
      child: const MaterialApp(home: HomeScreen()),
    ),
  );
}

Future<void> _openDrawer(WidgetTester tester) async {
  tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
  await tester.pumpAndSettle();
}
