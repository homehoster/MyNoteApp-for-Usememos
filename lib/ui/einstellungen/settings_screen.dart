import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:notiz_app/daten/zustand/app_state.dart';
import 'package:notiz_app/core/locales.dart';

import 'abschnitte/abschnitt_backup.dart';
import 'abschnitte/abschnitt_bearbeiten.dart';
import 'abschnitte/abschnitt_darstellung.dart';
import 'abschnitte/abschnitt_datenschutz.dart';
import 'abschnitte/abschnitt_diagnose.dart';
import 'abschnitte/abschnitt_info.dart';
import 'abschnitte/abschnitt_server.dart';
import 'abschnitte/language_section.dart';

/// Einstellungsbildschirm: setzt nur die Abschnitte zusammen und zeigt
/// Fehler als Banner. Die Logik steht in `abschnitte/`.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// Fehler beim Speichern der Zugangsdaten (kommt aus [ServerSection]).
  String? saveError;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;
    final displayError = saveError ?? s.error;
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(title: Text(tr('settings'))),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            children: [
              ServerSection(
                onSaveError: (error) => setState(() => saveError = error),
              ),
              gap,
              const LanguageSection(),
              gap,
              const AppearanceSection(),
              gap,
              const EditingSection(),
              gap,
              const BackupSection(),
              gap,
              const PrivacySection(),
              gap,
              const DiagnosticsSection(),
              gap,
              const InfoSection(),
            ],
          ),
          if (displayError != null)
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(8),
                color: scheme.errorContainer,
                child: ListTile(
                  leading: Icon(
                    Icons.error_outline,
                    color: scheme.onErrorContainer,
                  ),
                  title: Text(
                    displayError,
                    style: TextStyle(
                      color: scheme.onErrorContainer,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    tooltip: tr('cancel'),
                    onPressed: () {
                      setState(() => saveError = null);
                      s.dismissError();
                    },
                    icon: Icon(Icons.close, color: scheme.onErrorContainer),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
