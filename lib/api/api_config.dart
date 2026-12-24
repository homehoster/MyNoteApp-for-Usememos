import 'api_contract.dart';
import 'versions/api_v1.dart';

/// Zentrale Auswahl der verwendeten Memos-API-Version.
///
/// Die Auswahl ist absichtlich von den aufrufenden Bereichen getrennt. Sobald
/// eine zweite Implementierung vorhanden ist, kann die Auswahl hier oder über
/// eine spätere Laufzeitkonfiguration erfolgen.
enum MemosApiVersion {
  /// Derzeit unterstützte Memos-API-Implementierung.
  v1,
}

/// Standardkonfiguration für den API-Adapter.
class MemosApiConfig {
  const MemosApiConfig._();

  /// Version, die aktuell von der App verwendet wird.
  static const MemosApiVersion defaultVersion = MemosApiVersion.v1;
}

/// Erzeugt den Client für die konfigurierte API-Version.
///
/// Einzige Stelle, die eine konkrete Version kennt. Der Rest der App
/// arbeitet nur gegen [MemosApiContract].
MemosApiContract createMemosApi(
  String url,
  String token, {
  bool allowHttp = false,
  bool allowBadCertificates = false,
  MemosApiVersion version = MemosApiConfig.defaultVersion,
}) {
  switch (version) {
    case MemosApiVersion.v1:
      return MemosApi(
        url,
        token,
        allowHttp: allowHttp,
        allowBadCertificates: allowBadCertificates,
      );
  }
}
