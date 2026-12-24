import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';


import 'package:notiz_app/core/locales.dart';
import 'package:notiz_app/ui/gemeinsam/nachrichten/show_message.dart';
import 'package:notiz_app/daten/notizen/note.dart';
import 'package:notiz_app/daten/zustand/app_state.dart';
import 'package:notiz_app/core/log.dart';

/// Fügt der Notiz den aktuellen Gerätestandort hinzu.
///
/// Ablauf: Rückfrage → Ortungsdienst prüfen → Berechtigung anfragen →
/// Position lesen → in der Notiz speichern. Der Standort wird nie ohne
/// Bestätigung erfasst.
Future<void> addCurrentLocation(
  BuildContext context,
  AppState state,
  Note note,
) async {
  final accepted = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(tr('location_add_title')),
      content: Text(tr('location_add_body')),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(tr('cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(tr('continue')),
        ),
      ],
    ),
  );
  if (accepted != true || !context.mounted) return;
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      if (context.mounted) showMessage(context, tr('location_service_off'));
      return;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (!context.mounted) return;
      if (context.mounted) {
        showMessage(
          context,
          permission == LocationPermission.deniedForever
              ? tr('location_denied_forever')
              : tr('location_denied'),
        );
      }
      return;
    }
    final position = await Geolocator.getCurrentPosition(
      // wird timelimit überschritten, wird eine Exception geworfen
      locationSettings: const LocationSettings(timeLimit: Duration(seconds: 5)),
    );
    await state.setLocation(
      note,
      NoteLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        placeholder: tr('actual_location'),
      ),
    );
  } catch (e) {
    if (context.mounted) {
      showMessage(context, tr('location_read_failed', {'e': '$e'}));
    }
  }
}

/// Integrierte OpenStreetMap zur Auswahl eines Notizstandortes.
///
/// Rückgabe:
/// - LatLng bei erfolgreicher Auswahl
/// - null bei Abbruch
class StandortAuswahlScreen extends StatefulWidget {
  final LatLng? initialPosition;

  const StandortAuswahlScreen({super.key, this.initialPosition});

  @override
  State<StandortAuswahlScreen> createState() => _StandortAuswahlScreenState();
}

class _StandortAuswahlScreenState extends State<StandortAuswahlScreen> {
  // Deutschland als Ausgangspunkt, falls keine Position vorhanden ist.
  static const LatLng _defaultPosition = LatLng(51.1657, 10.4515);

  late LatLng _selectedPosition;
  late final MapController _mapController;

  @override
  void initState() {
    super.initState();

    _mapController = MapController();
    _selectedPosition = widget.initialPosition ?? _defaultPosition;
  }

  /// Ermittelt den aktuellen Gerätestandort.
  Future<void> _useCurrentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _showMessage(tr('location_service_off'));
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        if (context.mounted) {
          showMessage(
            context,
            permission == LocationPermission.deniedForever
                ? tr('location_denied_forever')
                : tr('location_denied'),
          );
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition();

      if (!mounted) return;

      final location = LatLng(position.latitude, position.longitude);

      setState(() {
        _selectedPosition = location;
      });

      _mapController.move(location, 16);
    } catch (e) {
      _showMessage('Standort konnte nicht ermittelt werden: $e');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Standort auswählen')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedPosition,
              initialZoom: 14,
              onTap: (tapPosition, point) {
                setState(() {
                  _selectedPosition = point;
                });
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'notiz_app',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _selectedPosition,
                    width: 44,
                    height: 44,
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.red,
                      size: 44,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Standortdienste ohne zusätzliche Kartenbedienung.
          Positioned(
            right: 16,
            top: 16,
            child: FloatingActionButton.small(
              heroTag: 'current_location',
              tooltip: 'Aktuellen Standort verwenden',
              onPressed: _useCurrentLocation,
              child: const Icon(Icons.my_location),
            ),
          ),

          // OpenStreetMap-Quellenangabe.
          const Positioned(
            left: 8,
            bottom: 8,
            child: ColoredBox(
              color: Colors.white,
              child: Padding(
                padding: EdgeInsets.all(4),
                child: Text(
                  '© OpenStreetMap-Mitwirkende',
                  style: TextStyle(fontSize: 11, color: Colors.black),
                ),
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            icon: const Icon(Icons.check),
            label: Text(tr('location_openmap_use_this_location')),
            onPressed: () {
              Navigator.pop(context, _selectedPosition);
            },
          ),
        ),
      ),
    );
  }
}

/// Öffnet die integrierte Karte zur freien Standortauswahl.
///
/// Ein vorhandener Standort wird zunächst als Marker angezeigt.
/// Erst nach Bestätigung wird die Position in der Notiz ersetzt.
Future<void> addLocationFromMap(
  BuildContext context,
  AppState state,
  Note note,
) async {
  // Vorhandenen Standort als Ausgangspunkt übernehmen.
  final initialPosition = note.location == null
      ? null
      : LatLng(note.location!.latitude, note.location!.longitude);

  // Kartenansicht öffnen und ausgewählte Koordinaten zurückerhalten.
  final position = await Navigator.push<LatLng>(
    context,
    MaterialPageRoute(
      builder: (_) => StandortAuswahlScreen(initialPosition: initialPosition),
    ),
  );

  // Bei Abbruch oder geschlossenem Bildschirm nichts verändern.
  if (position == null || !context.mounted) return;

  try {
    await state.setLocation(
      note,
      NoteLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        placeholder: tr('selected_location'),
      ),
    );
  } catch (e) {
    if (context.mounted) {
      showMessage(context, tr('location_read_failed', {'e': '$e'}));
    }
  }
}

/// Zeile für den Standort einer Notiz: Koordinaten, Antippen öffnet die
/// Karte, Papierkorb entfernt den Standort und Stift ändert die Bezeichung
/// 
class NoteLocationTile extends StatelessWidget {
  final Note note;
  final NoteLocation location;
  final bool compact;

  const NoteLocationTile({
    super.key,
    required this.note,
    required this.location,
    // required this.onOpenLink,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: compact,
      leading: const Icon(Icons.location_on_outlined),
      title: Text(
        location.placeholder.isEmpty ? tr('location') : location.placeholder,
      ),
      subtitle: Text(
        '${location.latitude.toStringAsFixed(5)}, '
        '${location.longitude.toStringAsFixed(5)}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Standort bearbeiten
          IconButton(
            tooltip: tr('location_name_edit_title'),
            icon: const Icon(Icons.edit_outlined),
            onPressed: note.busy
                ? null
                : () => _editLocationName(
                    note,
                    context,
                    location.latitude,
                    location.longitude,
                    location.placeholder,
                  ),
          ),
          // Standort entfernen
          IconButton(
            tooltip: tr('location_remove'),
            icon: const Icon(Icons.delete_outline),
            onPressed: note.busy
                ? null
                : () async {
                    final state = context.read<AppState>();
                    try {
                      await state.removeLocation(note);
                    } catch (e) {
                      if (context.mounted) {
                        showMessage(
                          context,
                          tr('location_remove_failed', {'e': '$e'}),
                        );
                      }
                    }
                  },
          ),
        ],
      ),
      onTap: () => openLocation(location.latitude, location.longitude),
    );
  }
}

/// Öffnet einen Dialog zur Bearbeitung der Standortbezeichnung.
Future<void> _editLocationName(
  Note note,
  BuildContext context,
  double latitude,
  double longitude,
  String placeholder,
) async {
  final name = await showDialog<String>(
    context: context,
    builder: (_) => _LocationNameDialog(placeholder: placeholder),
  );

  if (name == null || !context.mounted) return;

  try {
    final state = context.read<AppState>();

    await state.setLocation(
      note,
      NoteLocation(latitude: latitude, longitude: longitude, placeholder: name),
    );
  } catch (e) {
    if (context.mounted) {
      showMessage(context, tr('location_read_failed', {'e': '$e'}));
    }
  }
}

class _LocationNameDialog extends StatefulWidget {
  final String placeholder;

  const _LocationNameDialog({required this.placeholder});

  @override
  State<_LocationNameDialog> createState() => _LocationNameDialogState();
}

class _LocationNameDialogState extends State<_LocationNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.placeholder);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(tr('location_name_edit_title')),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 80,
        decoration: InputDecoration(
          labelText: tr('location_name_edit_label'),
          hintText: tr('location_name_edit_hint'),
        ),
        textCapitalization: TextCapitalization.sentences,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr('cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(tr('save')),
        ),
      ],
    );
  }
}

// openLocation öffnet die Geo-Koordinaten in einer Karten-App oder im Browser.
// Es prüft, ob die App gestartet werden konnte, und öffnet ansonsten OpenStreetMap im Browser.
// so soll eine datenschutzfreundliche Lösung erreicht werden, die keine Tracking-Links
//verwendet und keine unnötigen Berechtigungen erfordert.
Future<void> openLocation(double latitude, double longitude) async {
  // Koordinaten an eine installierte Karten-App übergeben.
  final geoUri = Uri.parse('geo:$latitude,$longitude?q=$latitude,$longitude');
  // OpenStreetMap als Browser-Fallback mit direkter Position.
  final osmUri = Uri.parse(
    'https://www.openstreetmap.org/?mlat=$latitude&mlon=$longitude#map=16/$latitude/$longitude',
  );
  // Versuche, die Karten-App zu öffnen.
  try {
    final launched = await launchUrl(
      geoUri,
      mode: LaunchMode.externalApplication,
    );
    if (launched) return;
  } catch (e) {
    LogService.log('Karten-App konnte nicht geöffnet werden: $e');
  }
  try {
    final launched = await launchUrl(
      osmUri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched) {
      LogService.log('OpenStreetMap konnte nicht geöffnet werden.');
    }
  } catch (e) {
    LogService.log('Browser konnte nicht geöffnet werden: $e');
  }
}
