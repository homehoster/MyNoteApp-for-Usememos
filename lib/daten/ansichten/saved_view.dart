import '../notizen/note.dart';

/// Beschreibt eine gespeicherte Ansicht IM Seitenmenü mit optionalen Filterkriterien.
///
/// Eine Ansicht wird nicht direkt als Liste gespeicherter Notizen verwendet,
/// sondern prueft bei Bedarf, ob eine einzelne Notiz zu ihren Filtern passt.
class SavedView {
  /// Eindeutige technische ID der gespeicherten Ansicht.
  final String id;

  /// Anzeigename der Ansicht.
  final String name;

  /// Symbol, das die Ansicht in der Benutzeroberflaeche kennzeichnet.
  final String icon;

  /// Optionaler Suchtext, der im Inhalt einer Notiz vorkommen muss.
  final String? textContains;

  /// Optionaler Tag, den eine passende Notiz besitzen muss.
  final String? tag;

  /// Optionaler Filter fuer angepinnte oder nicht angepinnte Notizen.
  final bool? pinned;

  /// Optionaler Filter fuer Notizen mit oder ohne Anhaenge.
  final bool? hasAttachments;

  /// Optionaler Filter fuer Notizen mit oder ohne Standort.
  final bool? hasLocation;

  /// Erstellt eine gespeicherte Ansicht.
  ///
  /// Nullwerte bei den Filterfeldern bedeuten, dass dieser Filter nicht
  /// angewendet wird.
  const SavedView({
    required this.id,
    required this.name,
    this.icon = '◉',
    this.textContains,
    this.tag,
    this.pinned,
    this.hasAttachments,
    this.hasLocation,
  });

  /// Prueft, ob [note] alle gesetzten Filter dieser Ansicht erfuellt.
  bool matches(Note note) {
    // Der Suchtext wird normalisiert, damit Gross-/Kleinschreibung und
    // umgebende Leerzeichen keinen Einfluss auf den Vergleich haben.
    final query = textContains?.trim().toLowerCase();
    if (query != null &&
        query.isNotEmpty &&
        !note.content.toLowerCase().contains(query)) {
      return false;
    }

    // Ein leerer Tag bedeutet keinen Tag-Filter.
    final selectedTag = tag?.trim();
    if (selectedTag != null &&
        selectedTag.isNotEmpty &&
        !note.tags.contains(selectedTag)) {
      return false;
    }
    if (pinned != null && note.pinned != pinned) return false;

    // Regelmaessige und noch ausstehende Upload-Anhaenge werden gemeinsam
    // als vorhandener Anhang gewertet.
    if (hasAttachments != null &&
        (note.attachments.isNotEmpty || note.pendingAttachments.isNotEmpty) !=
            hasAttachments) {
      return false;
    }

    // Ein Standort ist vorhanden, sobald das Notizmodell einen Wert setzt.
    if (hasLocation != null && (note.location != null) != hasLocation) {
      return false;
    }
    return true;
  }

  /// Erstellt eine Ansicht aus den dauerhaft gespeicherten JSON-Daten.
  factory SavedView.fromJson(Map<String, dynamic> json) => SavedView(
    id: json['id'] as String,
    name: json['name'] as String,
    icon: json['icon'] as String? ?? '◉',
    textContains: json['textContains'] as String?,
    tag: json['tag'] as String?,
    pinned: json['pinned'] as bool?,
    hasAttachments: json['hasAttachments'] as bool?,
    hasLocation: json['hasLocation'] as bool?,
  );

  /// Wandelt diese Ansicht in JSON-Daten fuer die dauerhafte Speicherung um.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon': icon,
    'textContains': textContains,
    'tag': tag,
    'pinned': pinned,
    'hasAttachments': hasAttachments,
    'hasLocation': hasLocation,
  };
}
