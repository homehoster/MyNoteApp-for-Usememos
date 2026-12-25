# Integration der Memos-API

## Aktueller Stand

Der HTTP-Client liegt unter `lib/api/`. [MemosApiContract](../../lib/api/api_contract.dart) beschreibt die von der Anwendung verwendete Schnittstelle, [MemosApi](../../lib/api/versions/api_v1.dart) enthält den aktuellen `/api/...`-Adapter und `createMemosApi()` wählt die Implementierung zentral aus.

Die App verwendet derzeit nur eine API-Implementierung. Der Name `MemosApiV1Endpoints` bezeichnet die Endpunktgruppe des aktuellen Adapters; er ist nicht als automatische Unterstützung der älteren Memos-`/api/v1/...`-API implementiert.

## Tatsächlich verwendete Routen

- Instanzprofil: `GET /api/instance/profile`
- Memos: `/api/memos`
- Anhänge: `/api/attachments` und `/api/memos/{memo}/attachments`
- Arbeitsbereiche: `/api/spaces`
- Relationen: `/api/memos/{memo}/relations`

Die konkrete Pfad- und Request-Implementierung befindet sich in `lib/api/versions/api_v1_endpoints.dart`.

## Versionserkennung

Die App liest das Profil während der Synchronisierung und speichert die gemeldete Version im laufenden Zustand. Daraus wird kein anderer Adapter gewählt. Die vorhandenen OpenAPI-Dateien dienen als Vergleichs- und Implementierungsunterlage; sie aktivieren keine zusätzliche Laufzeitkompatibilität.

Ältere Memos-Schemas mit `/api/v1/...` werden nicht automatisch unterstützt. Die aktuelle README definiert Memos 26.10.0 als unterstützte Mindestversion.

## Hinweise zur Erweiterung

Ein späterer v1/v2-Wechsel erfordert eine eigenständige Adapterimplementierung und eine nachvollziehbare Auswahl nach Serverprofil und Fähigkeiten. Ein bloßes Ersetzen des Pfadpräfixes ist wegen unterschiedlicher Schemas, Endpunkte und Funktionen nicht ausreichend.
