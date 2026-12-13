# Repo-Info: Verzeichnisstruktur von `lib/`

Stand: Umstellung auf die Aufteilung **UI / Daten / API**. Verhalten und Texte der App wurden nicht geändert, es wurden nur Dateien verschoben, Imports angepasst und große Dateien aufgeteilt.

> Hinweis: Die Struktur ist in Arbeit; nach Änderungen bitte `flutter analyze` und `flutter test` ausführen (siehe [Testen](#testen)).

## Hauptordner

```text
lib/
├── main.dart                     Einstieg, Widget-Links, App-Lebenszyklus
│
├── core/                         Von allen Schichten genutzt, ohne ui/daten-Wissen
│   ├── locales.dart              Sprachdateien laden, tr()
│   └── log.dart                  Logdatei
│
├── api/                          Alles rund um den Server
│   ├── api.dart                  Zentraler Zugangspunkt (exportiert die übrigen Dateien)
│   ├── api_contract.dart         Schnittstelle, die jede API-Version erfüllen muss
│   ├── api_config.dart           Serveradresse-Normalisierung, Versionsauswahl
│   ├── api_factory.dart          createMemosApi(): einzige Stelle, die eine Version kennt
│   └── versions/
│       ├── api_v1.dart           Client für API v1
│       └── api_v1_endpoints.dart Endpunkte von v1 (part-Datei)
│
├── daten/                        Zustand, Datenbank, Sync
│   ├── app_state.dart            Zentraler Zustand und Einstellungen (provider)
│   ├── modelle/                  note, space, saved_view
│   ├── appdb/                    SQLite: schema, local_store, local_data, store.dart
│   ├── medien/                   attachment_service
│   ├── sync/                     sync_service (Senden, Abgleich, mergeNotes)
│   └── backup/                   backup_service, backup_archive (ZIP)
│
└── ui/                           Alles, was der Nutzer sieht
    ├── hauptanzeige/             home_screen, home_drawer, note_card, note_preview
    ├── notiz/                    Notizbildschirm und seine Bausteine
    ├── einstellungen/            settings_screen + abschnitte/
    ├── dialoge/                  drawing, memo_search, space, view
    ├── helfer/                   Markdown-Parser, Suche, Medien-Aktionen, Theme, kleine Helfer
    └── widget/                   widget_service (Dart-Seite des Homescreen-Widgets)
```

Die Android-Seite des Widgets (Kotlin, Layouts) liegt unverändert unter `android/app/src/main/`, die iOS-Quellen unter `ios_widget_source/`.

## 1. Wo liegt jetzt was?

| Bisher | Neu |
| :--- | :--- |
| `screens/home_screen.dart`, `components/home/*` | `ui/hauptanzeige/` |
| `screens/note_screen.dart` | `ui/notiz/note_screen.dart` (aufgeteilt, siehe unten) |
| `components/note_editor/*` | `ui/notiz/` |
| `components/note_editor/note_media_actions.dart`, `note_search_bar.dart` | `ui/helfer/` |
| `screens/settings_screen.dart` | `ui/einstellungen/settings_screen.dart` (aufgeteilt) |
| `components/language_section.dart` | `ui/einstellungen/abschnitte/` |
| `dialogs/*` | `ui/dialoge/` |
| `components/show_message.dart`, `menu_helpers.dart`, `app_version_text.dart`, `markdown_image_blocker.dart` | `ui/helfer/` |
| `models/task_doc.dart`, `models/note_toc.dart` | `ui/helfer/` |
| Theme aus `main.dart` | `ui/helfer/theme.dart` |
| `services/widget_service.dart` | `ui/widget/` |
| `daten/modelle/note.dart`, `space.dart`, `saved_view.dart` | `daten/modelle/` |
| `services/store.dart`, `services/store/*` (außer Backup) | `daten/appdb/` |
| `services/store/backup_archive.dart`, `services/backup_service.dart` | `daten/backup/` |
| `services/attachment_service.dart` | `daten/medien/` |
| `services/sync_service.dart` | `daten/sync/` |
| `state/app_state.dart` | `daten/app_state.dart` |
| `services/api.dart` | `api/` (Eigene Lösung mit Vertrag, Version und Factory) |
| `services/locales.dart`, `services/log.dart` | `core/` |

Abweichungen von der ersten Planung:

- `app_state.dart` liegt in `daten/`, nicht in `ui/helfer/`. Er hält Zustand und koordiniert Sync, Datenbank und Backup, die UI liest ihn nur.
- Dialoge liegen in `ui/dialoge/` statt `ui/helfer/dialoge/`.
- Der Ordner heißt `ui/notiz/` (Einzahl) und `daten/modelle/`.
- Es gibt zusätzlich `core/` und `daten/backup/`.

## 2. API-Architektur

Die übrige App spricht den Server nur über `api/api.dart` an. Ändert sich die API, soll nur dieser Ordner angepasst werden.

| Datei | Aufgabe |
| :--- | :--- |
| `api.dart` | Zentraler Zugangspunkt, exportiert Vertrag, Konfiguration, Factory und v1. |
| `api_contract.dart` | `MemosApiContract` und `MemosApiException`: was jede Version können muss. |
| `api_config.dart` | Normalisierung der Serveradresse, Auswahl der API-Version (`MemosApiVersion`). |
| `api_factory.dart` | `createMemosApi(url, token, …)` erzeugt den Client der gewählten Version. |
| `versions/api_v1.dart` | Client für die aktuelle Memos-API (ohne `v1`-Pfadpräfix, ab Memos 26.10.0). |
| `versions/api_v1_endpoints.dart` | Die einzelnen Endpunkte von v1 (Notizen, Bereiche, Anhänge, Relationen). |

**Neue API-Version (v2) einführen**

1. `versions/api_v2.dart` anlegen und `MemosApiContract` implementieren.
2. `MemosApiVersion` in `api_config.dart` um `v2` erweitern.
3. In `api_factory.dart` den neuen Fall ergänzen.

`AppState`, `SyncService` und `AttachmentService` kennen nur `MemosApiContract` und müssen nicht angepasst werden.

**Offen:** Das Mapping des Server-JSON (`Note.fromServer`, `MemoSpace.fromServer` usw.) steckt noch in den Modellen. Bei einer v2 mit anderem JSON müssten diese Stellen ebenfalls angepasst oder in `api/` verlagert werden.

## 3. Aufteilung der großen Bildschirme

### Einstellungen

`settings_screen.dart` setzt nur noch die Abschnitte zusammen und zeigt das Fehler-Banner. Jeder Abschnitt in `ui/einstellungen/abschnitte/` hat seine eigene Logik:

| Datei | Inhalt |
| :--- | :--- |
| `abschnitt_server.dart` | Adresse, Token, HTTPS/Zertifikat, Verbindung testen, Zugangsdaten löschen |
| `abschnitt_backup.dart` | Backup-Ordner, automatische Backups, Export, Import |
| `abschnitt_diagnose.dart` | Logging, Log teilen und löschen |
| `abschnitt_darstellung.dart` | Hell, Dunkel, Papier, System |
| `abschnitt_bearbeiten.dart` | Assistiertes Bearbeiten |
| `abschnitt_datenschutz.dart` | Bilder aus Markdown blockieren |
| `abschnitt_info.dart` | Version und Beschreibung |
| `abschnitt_kopf.dart` | Überschriften der Abschnitte |
| `language_section.dart` | Sprachauswahl |

### Notiz

`note_screen.dart` behält Zustand, Speichern, Suche und Scrollen. Ausgelagert sind:

| Datei | Inhalt |
| :--- | :--- |
| `note_ansicht.dart` | Ansicht und Editor (ein Widget, Schalter `editing`) |
| `note_markdown.dart` | Markdown-Modus mit Werkzeugleiste |
| `note_appbar_aktionen.dart` | Sichtbarkeit, Widget-Schalter, Weiter-Menü |
| `note_modus_umschalter.dart` | Umschalter Ansicht / Editor / Markdown |
| `note_inhaltsverzeichnis.dart` | Inhaltsverzeichnis-Menü |
| `note_fuss.dart` | Anhänge und Verknüpfungen unter dem Text |

## 4. Grundprinzip und Abhängigkeitsregel

* **UI:** Bildschirme, Dialoge und UI-Hilfsfunktionen.
* **Daten:** Datenbank, Modelle, Medien, Backups und Synchronisierung.
* **API:** Kommunikation mit dem Server, unabhängig von der Version.
* **core:** Sprache und Log, von allen Schichten nutzbar.

Erlaubte Richtung: `UI → Daten → API`. `core/` darf von überall importiert werden.

Bekannte Ausnahme: `daten/app_state.dart` importiert `ui/widget/widget_service.dart`. Soll die Regel streng gelten, wandert `widget_service.dart` nach `daten/widget/`.

## 5. Wo ändere ich was?

| Ich möchte … | Ordner / Datei |
| :--- | :--- |
| Serveradresse, Pfade oder Endpunkte ändern | `api/versions/` |
| eine neue API-Version einführen | `api/` (siehe Abschnitt 2) |
| ändern, wann und wie gesendet wird | `daten/sync/sync_service.dart` |
| eine Tabelle ergänzen | `daten/appdb/schema.dart` (Version erhöhen, `NoteWidgetService.kt` prüfen) |
| das Backup-Format oder -Ziel ändern | `daten/backup/` |
| Anhänge speichern oder laden | `daten/medien/attachment_service.dart` |
| einen Einstellungsabschnitt ändern | `ui/einstellungen/abschnitte/` |
| den Notizbildschirm ändern | `ui/notiz/` |
| das Seitenmenü oder die Notizkarte ändern | `ui/hauptanzeige/` |
| Farben und Themes ändern | `ui/helfer/theme.dart` |
| Texte und Sprachen | `core/locales.dart`, `asset/locales/` |

## Testen

Im Projektverzeichnis ausführen:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Die Tests in `test/` wurden an die neuen Pfade angepasst (`package:notiz_app/…`).

## Noch offen

* Suche in der Notiz aus `note_screen.dart` auslagern (setzt eine eigene Controller-Klasse voraus).
* JSON-Mapping des Servers aus den Modellen nach `api/` verlagern.
