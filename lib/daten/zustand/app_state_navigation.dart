part of 'app_state.dart';

/// Hauptansicht der Startseite (Seitenmenü-Auswahl).
enum NavigationKind { all, archive, space, view, tag }

/// Auswahl im Seitenmenü: Art plus optional ID (Bereich, Ansicht oder Tag).
class NavigationTarget {
  final NavigationKind kind;
  final String? id;

  const NavigationTarget(this.kind, [this.id]);
}

/// Filter- und Navigationserweiterung für den zentralen Anwendungszustand.
extension AppStateNavigationExtension on AppState {
  void select(NavigationTarget target) {
    navigation = target;
    notifyChanged();
  }
}
