/// Standortdaten, die einer Notiz zugeordnet sind.
///
/// [latitude] und [longitude] enthalten die Koordinaten. [placeholder] kann
/// einen vom Nutzer sichtbaren Ortsnamen oder eine Kurzbezeichnung enthalten.
class NoteLocation {
  final double latitude;
  final double longitude;
  final String placeholder;

  const NoteLocation({
    required this.latitude,
    required this.longitude,
    this.placeholder = '',
  });

  factory NoteLocation.fromJson(Map<String, dynamic> json) => NoteLocation(
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    placeholder: json['placeholder'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    if (placeholder.isNotEmpty) 'placeholder': placeholder,
  };
}
