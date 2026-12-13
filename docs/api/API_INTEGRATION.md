# Integration der Versionsauswahl

## Was im Paket bereits vorbereitet ist

- `lib/api/api_version_map.dart`: ordnet die in den gelieferten OpenAPI-Schemas dokumentierten Serverversionen einer Routenfamilie zu.
- `lib/api/api_version_discovery.dart`: liest `version` über `GET /api/instance/profile` oder `GET /api/v1/instance/profile`.
- Die Discovery-Funktion nutzt zwei Callbacks (`readCached`/`writeCached`), damit die App die Version zusammen mit URL und Token in ihrem bestehenden Secrets-Speicher ablegen kann.
- `README.md` und `docs/endpoints.csv` enthalten den aus den acht gelieferten OpenAPI-Dateien erzeugten Endpunktvergleich.

## Bewusst noch nicht in den bestehenden Client eingehängt

Die ZIP mit dem Dart-Code enthält `api.dart`, `api_factory.dart`, `api_config.dart`, `api_contract.dart` und den Adapter `versions/api_v1.dart` samt Endpunkt-Mixin. Sie enthält aber **nicht** die Klasse bzw. Datei, die die Secrets speichert, und auch nicht den Aufrufer, der `createMemosApi()` beim Verbinden aufruft. Daher kann die Versionserkennung hier noch nicht sicher in den tatsächlichen App-Lebenszyklus eingebaut werden, ohne bestehende Aufrufe oder die Speicherung zu erraten.

Außerdem ist der vorhandene Adapter `MemosApi` aktuell auf `/api/...` fest verdrahtet, obwohl er `api_v1` heißt. Die älteren OpenAPI-Dateien verwenden dagegen `/api/v1/...`; das ist nicht nur ein String-Präfix: einzelne Ressourcen und Request-/Response-Schemas unterscheiden sich. Ein pauschales Umschalten des Präfixes wäre deshalb keine vollständige Kompatibilitätslösung.

## Nächster Integrationsschritt

Bitte ergänze die Projektdatei(en), in denen

1. Server-URL und Token in Secrets gespeichert/gelesen werden, und
2. `createMemosApi()` aufgerufen und der API-Client an Services übergeben wird.

Dann kann die Discovery in diesen Ablauf integriert werden: Cache lesen → falls leer Profil auf beiden Routen prüfen → `version` speichern → passende Adapterfamilie auswählen. Bei einem eindeutigen Route-/API-Kompatibilitätsfehler wird der Cache innerhalb der API-Schicht invalidiert, das Profil einmal neu gelesen und die Anfrage höchstens einmal wiederholt. Netzwerk-, Timeout-, Authentifizierungs- und fachliche 404-Fehler dürfen keinen Versionswechsel auslösen.

## Hinweis zur Profilantwort

Die mitgelieferten OpenAPI-Schemas definieren in `InstanceProfile` das Feld `version` (und `commit`). Die Profilantwort ist daher die dokumentierte Quelle für die Serverversion.
