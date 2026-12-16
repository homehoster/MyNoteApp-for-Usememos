import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:notiz_app/core/log.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../daten/modelle/note.dart';
import '../../core/locales.dart';
import '../../daten/app_state.dart';
import '../helfer/show_message.dart';

/// Zeile für den Standort einer Notiz: Koordinaten, Antippen öffnet die
/// Karte, Papierkorb entfernt den Standort.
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
      trailing:  Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Standort bearbeiten
          IconButton(
            tooltip: tr('location_name_edit_title'),
            icon: const Icon(Icons.edit_outlined),
            onPressed:  null
                // note.busy
                // ? null
                // : () => _editLocationName(note, context, location.latitude, location.longitude, location.placeholder),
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
        ]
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
      String placeholder
      ) async {
  final controller = TextEditingController(
    text: placeholder.isEmpty ? '' : placeholder,
  );

  final name = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(tr('location_name_edit_title')),
      content: TextField(
        controller: controller,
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
          onPressed: () {
            Navigator.pop(dialogContext);
          }, 
          child: Text(tr('cancel')),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(
              dialogContext,
              controller.text.trim(),
            );
          },
          child: Text(tr('save')),
        ),
      ],
    ),
  );

  controller.dispose();

  if (name == null || !context.mounted) return;

  try {
    final state = context.read<AppState>();

    await state.setLocation(
      note,
      NoteLocation(
        latitude: latitude,
        longitude: longitude,
        placeholder: name,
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

// openLocation öffnet die Geo-Koordinaten in einer Karten-App oder im Browser.
// Es prüft, ob die App gestartet werden konnte, und öffnet ansonsten OpenStreetMap im Browser.
// so soll eine datenschutzfreundliche Lösung erreicht werden, die keine Tracking-Links 
//verwendet und keine unnötigen Berechtigungen erfordert.
Future<void> openLocation(double latitude, double longitude) async {
  // Koordinaten an eine installierte Karten-App übergeben.
  final geoUri = Uri.parse(
    'geo:$latitude,$longitude?q=$latitude,$longitude',
  );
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
