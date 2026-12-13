# Memos API – Versions- und Endpunktvergleich

## Quellen und Umfang

Die Endpunktmatrix wurde aus den mitgelieferten OpenAPI-YAML-Dateien erzeugt. Die Dateien liegen unverändert unter `docs/openapi/`. Die Angaben beschreiben dokumentierte Operationen, nicht zwingend die tatsächliche Verfügbarkeit eines konkreten Servers.

Offizielle Dokumentationsquelle: [Memos API-Dokumentation](https://usememos.com/docs/api/latest). Repository der Dokumentationsquellen: [usememos/dotcom – openapi](https://github.com/usememos/dotcom/tree/main/openapi).

## API-Familien und Basis-Pfade

| API-Familie | Dokumentierte Serverversionen | Basis-Pfad |
|---|---|---|
| `v1` | 0.26.x bis 0.31.x | `/api/v1` |
| `v2` | 26.10.0 und 26.11.3 | `/api` |

## Versionsübersicht

| Dokumentversion | API-Datei | Basis-Pfad | Endpunkte (Methode/Pfad) |
|---|---|---|---:|
| 0.26.x | [`v1_0-26-x.yaml`](docs/openapi/v1_0-26-x.yaml) | `/api/v1` | 58 |
| 0.27.x | [`v1_0-27-x.yaml`](docs/openapi/v1_0-27-x.yaml) | `/api/v1` | 63 |
| 0.28.x | [`v1_0-28-x.yaml`](docs/openapi/v1_0-28-x.yaml) | `/api/v1` | 67 |
| 0.29.x | [`v1_0-29-x.yaml`](docs/openapi/v1_0-29-x.yaml) | `/api/v1` | 72 |
| 0.30.x | [`v1_0-30-x.yaml`](docs/openapi/v1_0-30-x.yaml) | `/api/v1` | 73 |
| 0.31.x | [`v1_0-31-x.yaml`](docs/openapi/v1_0-31-x.yaml) | `/api/v1` | 92 |
| 26.10.0 | [`v2_26-10-0.yaml`](docs/openapi/v2_26-10-0.yaml) | `/api` | 93 |
| 26.11.3 | [`v2_26-11-3.yaml`](docs/openapi/v2_26-11-3.yaml) | `/api` | 95 |

## Vollständige Endpunktmatrix

Jede Zeile steht für eine HTTP-Operation. `✓` bedeutet: Methode und Pfad sind in der jeweiligen OpenAPI-Datei dokumentiert. Gleiche Endpunkte werden über die Versionsspalten zusammengefasst.

| Methode | Endpunkt | 0.26.x | 0.27.x | 0.28.x | 0.29.x | 0.30.x | 0.31.x | 26.10.0 | 26.11.3 |
|---|---|---|---|---|---|---|---|---|---|
| GET | `/api/ai/providerTypes` | — | — | — | — | — | — | — | ✓ |
| GET | `/api/ai/providers/{providerId}/models` | — | — | — | — | — | — | — | ✓ |
| POST | `/api/ai:suggestTags` | — | — | — | — | — | — | — | ✓ |
| POST | `/api/ai:transcribe` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/attachments` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/attachments` | — | — | — | — | — | — | ✓ | ✓ |
| DELETE | `/api/attachments/{attachment}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/attachments/{attachment}` | — | — | — | — | — | — | ✓ | ✓ |
| PATCH | `/api/attachments/{attachment}` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/attachments:batchDelete` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/attachments:upload` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/auth/me` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/auth/refresh` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/auth/signin` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/auth/signout` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/identity-providers` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/identity-providers` | — | — | — | — | — | — | ✓ | ✓ |
| DELETE | `/api/identity-providers/{identity-provider}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/identity-providers/{identity-provider}` | — | — | — | — | — | — | ✓ | ✓ |
| PATCH | `/api/identity-providers/{identity-provider}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/instance/configuration` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/instance/profile` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/instance/settings/notification:testEmail` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/instance/settings:batchGet` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/instance/stats` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/instance/{instance}/*` | — | — | — | — | — | — | ✓ | ✓ |
| PATCH | `/api/instance/{instance}/*` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/memos` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/memos` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/memos/-/linkMetadata` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/memos/-/linkMetadata:batchGet` | — | — | — | — | — | — | ✓ | ✓ |
| DELETE | `/api/memos/{memo}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/memos/{memo}` | — | — | — | — | — | — | ✓ | ✓ |
| PATCH | `/api/memos/{memo}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/memos/{memo}/attachments` | — | — | — | — | — | — | ✓ | ✓ |
| PATCH | `/api/memos/{memo}/attachments` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/memos/{memo}/comments` | — | — | — | — | — | — | ✓ | — |
| POST | `/api/memos/{memo}/comments` | — | — | — | — | — | — | ✓ | — |
| GET | `/api/memos/{memo}/reactions` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/memos/{memo}/reactions` | — | — | — | — | — | — | ✓ | ✓ |
| DELETE | `/api/memos/{memo}/reactions/{reaction}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/memos/{memo}/relations` | — | — | — | — | — | — | ✓ | ✓ |
| PATCH | `/api/memos/{memo}/relations` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/memos/{memo}/shares` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/memos/{memo}/shares` | — | — | — | — | — | — | ✓ | ✓ |
| DELETE | `/api/memos/{memo}/shares/{share}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/shares/{shareToken}/memo` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/spaces` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/spaces` | — | — | — | — | — | — | ✓ | ✓ |
| DELETE | `/api/spaces/{space}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/spaces/{space}` | — | — | — | — | — | — | ✓ | ✓ |
| PATCH | `/api/spaces/{space}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/spaces/{space}/invitations` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/spaces/{space}/invitations` | — | — | — | — | — | — | ✓ | ✓ |
| DELETE | `/api/spaces/{space}/invitations/{invitation}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/spaces/{space}/invitations/{invitation}` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/spaces/{space}/invitations/{invitation}:accept` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/spaces/{space}/invitations/{invitation}:decline` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/spaces/{space}/members` | — | — | — | — | — | — | ✓ | ✓ |
| DELETE | `/api/spaces/{space}/members/{member}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/spaces/{space}/members/{member}` | — | — | — | — | — | — | ✓ | ✓ |
| PATCH | `/api/spaces/{space}/members/{member}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/users` | — | — | — | — | — | — | ✓ | ✓ |
| DELETE | `/api/users/{user}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users/{user}` | — | — | — | — | — | — | ✓ | ✓ |
| PATCH | `/api/users/{user}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users/{user}/linkedIdentities` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/users/{user}/linkedIdentities` | — | — | — | — | — | — | ✓ | ✓ |
| DELETE | `/api/users/{user}/linkedIdentities/{linkedIdentity}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users/{user}/linkedIdentities/{linkedIdentity}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users/{user}/notifications` | — | — | — | — | — | — | ✓ | ✓ |
| DELETE | `/api/users/{user}/notifications/{notification}` | — | — | — | — | — | — | ✓ | ✓ |
| PATCH | `/api/users/{user}/notifications/{notification}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users/{user}/personalAccessTokens` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/users/{user}/personalAccessTokens` | — | — | — | — | — | — | ✓ | ✓ |
| DELETE | `/api/users/{user}/personalAccessTokens/{personalAccessToken}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users/{user}/settings` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users/{user}/settings/{setting}` | — | — | — | — | — | — | ✓ | ✓ |
| PATCH | `/api/users/{user}/settings/{setting}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users/{user}/spaceInvitations` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users/{user}/stats` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users/{user}/usage` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users/{user}/views` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/users/{user}/views` | — | — | — | — | — | — | ✓ | ✓ |
| DELETE | `/api/users/{user}/views/{view}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users/{user}/views/{view}` | — | — | — | — | — | — | ✓ | ✓ |
| PATCH | `/api/users/{user}/views/{view}` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/users/{user}/views:reorder` | — | — | — | — | — | — | — | ✓ |
| GET | `/api/users/{user}/webhooks` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/users/{user}/webhooks` | — | — | — | — | — | — | ✓ | ✓ |
| DELETE | `/api/users/{user}/webhooks/{webhook}` | — | — | — | — | — | — | ✓ | ✓ |
| PATCH | `/api/users/{user}/webhooks/{webhook}` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users/{user}/webhooks/{webhook}:getSigningSecret` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/users/{user}:getStats` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/users/{user}:importMemos` | — | — | — | — | — | — | ✓ | ✓ |
| POST | `/api/users:batchGet` | — | — | — | — | — | — | ✓ | ✓ |
| GET | `/api/v1/activities` | ✓ | — | — | — | — | — | — | — |
| GET | `/api/v1/activities/{activity}` | ✓ | — | — | — | — | — | — | — |
| POST | `/api/v1/ai:transcribe` | — | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/attachments` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/attachments` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| DELETE | `/api/v1/attachments/{attachment}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/attachments/{attachment}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| PATCH | `/api/v1/attachments/{attachment}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/attachments:batchDelete` | — | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/attachments:upload` | — | — | — | — | — | ✓ | — | — |
| GET | `/api/v1/auth/me` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/auth/refresh` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/auth/signin` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/auth/signout` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/identity-providers` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/identity-providers` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| DELETE | `/api/v1/identity-providers/{identity-provider}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/identity-providers/{identity-provider}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| PATCH | `/api/v1/identity-providers/{identity-provider}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/instance/profile` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/instance/settings/notification:testEmail` | — | — | — | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/instance/settings:batchGet` | — | — | — | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/instance/stats` | — | — | — | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/instance/{instance}/*` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| PATCH | `/api/v1/instance/{instance}/*` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/memos` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/memos` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/memos/-/linkMetadata` | — | — | — | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/memos/-/linkMetadata:batchGet` | — | — | — | ✓ | ✓ | ✓ | — | — |
| DELETE | `/api/v1/memos/{memo}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/memos/{memo}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| PATCH | `/api/v1/memos/{memo}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/memos/{memo}/attachments` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| PATCH | `/api/v1/memos/{memo}/attachments` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/memos/{memo}/comments` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/memos/{memo}/comments` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/memos/{memo}/reactions` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/memos/{memo}/reactions` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| DELETE | `/api/v1/memos/{memo}/reactions/{reaction}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/memos/{memo}/relations` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| PATCH | `/api/v1/memos/{memo}/relations` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/memos/{memo}/shares` | — | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/memos/{memo}/shares` | — | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| DELETE | `/api/v1/memos/{memo}/shares/{share}` | — | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/shares/{shareId}` | — | ✓ | ✓ | ✓ | — | — | — | — |
| GET | `/api/v1/shares/{shareToken}/memo` | — | — | — | — | ✓ | ✓ | — | — |
| GET | `/api/v1/spaces` | — | — | — | — | — | ✓ | — | — |
| POST | `/api/v1/spaces` | — | — | — | — | — | ✓ | — | — |
| DELETE | `/api/v1/spaces/{space}` | — | — | — | — | — | ✓ | — | — |
| GET | `/api/v1/spaces/{space}` | — | — | — | — | — | ✓ | — | — |
| PATCH | `/api/v1/spaces/{space}` | — | — | — | — | — | ✓ | — | — |
| GET | `/api/v1/spaces/{space}/invitations` | — | — | — | — | — | ✓ | — | — |
| POST | `/api/v1/spaces/{space}/invitations` | — | — | — | — | — | ✓ | — | — |
| DELETE | `/api/v1/spaces/{space}/invitations/{invitation}` | — | — | — | — | — | ✓ | — | — |
| GET | `/api/v1/spaces/{space}/invitations/{invitation}` | — | — | — | — | — | ✓ | — | — |
| POST | `/api/v1/spaces/{space}/invitations/{invitation}:accept` | — | — | — | — | — | ✓ | — | — |
| POST | `/api/v1/spaces/{space}/invitations/{invitation}:decline` | — | — | — | — | — | ✓ | — | — |
| GET | `/api/v1/spaces/{space}/members` | — | — | — | — | — | ✓ | — | — |
| DELETE | `/api/v1/spaces/{space}/members/{member}` | — | — | — | — | — | ✓ | — | — |
| GET | `/api/v1/spaces/{space}/members/{member}` | — | — | — | — | — | ✓ | — | — |
| PATCH | `/api/v1/spaces/{space}/members/{member}` | — | — | — | — | — | ✓ | — | — |
| GET | `/api/v1/users` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/users` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| DELETE | `/api/v1/users/{user}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/users/{user}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| PATCH | `/api/v1/users/{user}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/users/{user}/linkedIdentities` | — | — | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/users/{user}/linkedIdentities` | — | — | ✓ | ✓ | ✓ | ✓ | — | — |
| DELETE | `/api/v1/users/{user}/linkedIdentities/{linkedIdentity}` | — | — | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/users/{user}/linkedIdentities/{linkedIdentity}` | — | — | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/users/{user}/notifications` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| DELETE | `/api/v1/users/{user}/notifications/{notification}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| PATCH | `/api/v1/users/{user}/notifications/{notification}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/users/{user}/personalAccessTokens` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/users/{user}/personalAccessTokens` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| DELETE | `/api/v1/users/{user}/personalAccessTokens/{personalAccessToken}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/users/{user}/settings` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/users/{user}/settings/{setting}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| PATCH | `/api/v1/users/{user}/settings/{setting}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/users/{user}/shortcuts` | ✓ | ✓ | ✓ | ✓ | ✓ | — | — | — |
| POST | `/api/v1/users/{user}/shortcuts` | ✓ | ✓ | ✓ | ✓ | ✓ | — | — | — |
| DELETE | `/api/v1/users/{user}/shortcuts/{shortcut}` | ✓ | ✓ | ✓ | ✓ | ✓ | — | — | — |
| GET | `/api/v1/users/{user}/shortcuts/{shortcut}` | ✓ | ✓ | ✓ | ✓ | ✓ | — | — | — |
| PATCH | `/api/v1/users/{user}/shortcuts/{shortcut}` | ✓ | ✓ | ✓ | ✓ | ✓ | — | — | — |
| GET | `/api/v1/users/{user}/spaceInvitations` | — | — | — | — | — | ✓ | — | — |
| GET | `/api/v1/users/{user}/views` | — | — | — | — | — | ✓ | — | — |
| POST | `/api/v1/users/{user}/views` | — | — | — | — | — | ✓ | — | — |
| DELETE | `/api/v1/users/{user}/views/{view}` | — | — | — | — | — | ✓ | — | — |
| GET | `/api/v1/users/{user}/views/{view}` | — | — | — | — | — | ✓ | — | — |
| PATCH | `/api/v1/users/{user}/views/{view}` | — | — | — | — | — | ✓ | — | — |
| GET | `/api/v1/users/{user}/webhooks` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/users/{user}/webhooks` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| DELETE | `/api/v1/users/{user}/webhooks/{webhook}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| PATCH | `/api/v1/users/{user}/webhooks/{webhook}` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/users/{user}/webhooks/{webhook}:getSigningSecret` | — | — | — | — | ✓ | ✓ | — | — |
| GET | `/api/v1/users/{user}:exportMemos` | — | — | — | — | — | ✓ | — | — |
| GET | `/api/v1/users/{user}:getStats` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| POST | `/api/v1/users/{user}:importMemos` | — | — | — | — | — | ✓ | — | — |
| POST | `/api/v1/users:batchGet` | — | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |
| GET | `/api/v1/users:stats` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — | — |

## Hinweise zur Interpretation

- Die Pfade sind so wiedergegeben, wie sie in den jeweiligen OpenAPI-Dateien stehen; insbesondere ist `/api/v1/...` nicht dasselbe wie `/api/...`.
- Die Matrix vergleicht Methode und Pfad. Gleiche Pfade können zwischen Versionen unterschiedliche Request-/Response-Schemas, Parameter oder Semantik haben. Dafür müssen zusätzlich `operationId`, `parameters`, `requestBody` und `responses` verglichen werden.
- Ein dokumentierter Endpunkt ist nicht automatisch für jeden Benutzer oder jede Serverkonfiguration freigeschaltet.
- `latest.yaml` wurde in diesem Paket als Version 26.11.3 geliefert. Die dynamische Dokumentationsseite „next“ ist nicht Teil dieser acht YAML-Dateien.
