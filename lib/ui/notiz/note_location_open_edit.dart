import 'package:material_ui/material_ui.dart';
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
            onPressed:  
                note.busy
                ? null
                : () => _editLocationName(note, context, location.latitude, location.longitude, location.placeholder),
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
      NoteLocation(
        latitude: latitude,
        longitude: longitude,
        placeholder: name,
      ),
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
