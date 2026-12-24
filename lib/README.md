# Struktur der `notiz_app`

Diese Struktur trennt Daten, Anwendungzustand und Benutzeroberfläche nach fachlicher Verantwortung. Bestehende öffentliche Paketimporte werden weiterhin unterstützt, soweit sie als Kompatibilitätsschicht erhalten wurden.

## Hauptordner

- `main.dart`: Startpunkt der Anwendung, Provider-Konfiguration und Lebenszyklus.
- `api/`: unverändert gebliebene Memos-API und API-Versionen.
- `core/`: sprachübergreifende Infrastruktur wie Lokalisierung und Logging.
- `daten/`: Modelle, Speicherung, Synchronisation, Backup, Medien und Anwendungszustand.
- `ui/`: Bildschirme, Widgets und gemeinsame Oberflächenbausteine.

## Datenbereich

- `daten/notizen/`: Notizbezogene Modelle für Anhänge, ausstehende Anhänge, Orte und Beziehungen.
- `daten/bereiche/`: Datenmodell für Arbeitsbereiche beziehungsweise Memos-Spaces.
- `daten/ansichten/`: gespeicherte Filteransichten.
- `daten/einstellungen/`: zentrale Darstellungseinstellungen.
- `daten/zustand/`: öffentlicher `AppState` als Provider sowie fachliche Dart-Part-Erweiterungen.
- `daten/appdb/`: SQLite-Schema, lokale Daten und Repository-Zugriff.
- `daten/backup/`: Backup-Dateiformat und Sicherungsaktionen.
- `daten/sync/`: Synchronisationslogik mit Server und lokalen Änderungen.
- `daten/medien/`: lokale Anhangspeicherung und Medienzugriff.
- `daten/modelle/`: Kompatibilitätsschicht für bestehende Modellimporte.

## Benutzeroberfläche

- `ui/hauptanzeige/`: Startbildschirm, Notizliste, Karte, Vorschau und Drawer.
- `ui/notiz/`: zentrale Notizansicht mit Anzeige-, Editor- und Markdown-Modus.
- `ui/einstellungen/`: Einstellungsbildschirm, Abschnitte, Dialoge und Aktionen.
- `ui/gemeinsam/`: wirklich bildschirmübergreifend verwendete Markdown-, Dialog-, Such-, Nachrichten-, Widget- und Theme-Bausteine.
- `ui/widget/`: Homescreen-Widget-Integration.

## Aufteilung von `AppState`

`AppState` bleibt die zentrale öffentliche Schnittstelle für Provider-Aufrufe und `ChangeNotifier`. Fachliche Methoden werden über Dart-`part`-Dateien als Extensions bereitgestellt:

- `app_state_navigation.dart`: Navigation und Auswahl.
- `app_state_settings.dart`: Darstellung und Bedienung.
- `app_state_notes.dart`: Erstellen, Speichern, Verwerfen und Löschen.
- `app_state_note_actions.dart`: Anheften, Archivieren, Sichtbarkeit und Bereiche.
- `app_state_attachments.dart`: Anhänge, lokale Dateien und Downloads.
- `app_state_relations.dart`: Verknüpfte Notizen.
- `app_state_locations.dart`: Standortdaten.

Die zentrale Datei behält gemeinsam genutzte Felder, Services, `ChangeNotifier`, `SyncHost` und Infrastruktur.

## Drei Notizmodi

- `ui/notiz/ansicht/`: reine Anzeige der Notiz.
- `ui/notiz/editor/`: unterstützte blockbasierte Bearbeitung. Dokumentstruktur und Bearbeitung bleiben über Unterordner für Dokument, Elemente und Funktionen organisiert.
- `ui/notiz/markdown/`: eigenständiger Markdown-Texteditor.

Weitere fachliche Unterordner sind `navigation`, `appbar`, `anhaenge`, `standort`, `relationen`, `suche` und `widgets`.

## Platzierung neuer Funktionen

Neue Notizfunktionen gehören in den passenden Unterordner von `ui/notiz/`. Startbildschirmfunktionen gehören nach `ui/hauptanzeige/`. Neue Einstellungsfunktionen gehören nach `ui/einstellungen/abschnitte/`, `dialoge/` oder `aktionen/`. Nur wirklich gemeinsame Komponenten gehören nach `ui/gemeinsam/`.

Neue Notiz-, Bereichs-, Orts-, Relations- oder Anhängedaten gehören in die entsprechenden Unterordner von `daten/`. Bestehende API, Datenbankstrategie und Synchronisationsstrategie werden nicht umgebaut.
