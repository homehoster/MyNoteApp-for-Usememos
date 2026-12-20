
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/locales.dart';
import '../helfer/show_message.dart';
import '../../daten/modelle/note.dart';
import '../../daten/app_state.dart';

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
      locationSettings: const LocationSettings(
        timeLimit: Duration(seconds: 5), 
        ),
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

  const StandortAuswahlScreen({
    super.key,
    this.initialPosition,
  });

  @override
  State<StandortAuswahlScreen> createState() =>
      _StandortAuswahlScreenState();
}

class _StandortAuswahlScreenState
    extends State<StandortAuswahlScreen> {

  // Deutschland als Ausgangspunkt, falls keine Position vorhanden ist.
  static const LatLng _defaultPosition =
      LatLng(51.1657, 10.4515);

  late LatLng _selectedPosition;
  late final MapController _mapController;

  @override
  void initState() {
    super.initState();

    _mapController = MapController();
    _selectedPosition =
        widget.initialPosition ?? _defaultPosition;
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

      final location = LatLng(
        position.latitude,
        position.longitude,
      );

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

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Standort auswählen'),
      ),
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
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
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
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.black,
                  ),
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
      : LatLng(
          note.location!.latitude,
          note.location!.longitude,
        );

  // Kartenansicht öffnen und ausgewählte Koordinaten zurückerhalten.
  final position = await Navigator.push<LatLng>(
    context,
    MaterialPageRoute(
      builder: (_) => StandortAuswahlScreen(
        initialPosition: initialPosition,
      ),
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
      showMessage(
        context,
        tr('location_read_failed', {'e': '$e'}),
      );
    }
  }
}