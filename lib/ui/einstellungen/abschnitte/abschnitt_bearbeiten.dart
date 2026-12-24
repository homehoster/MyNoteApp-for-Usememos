import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:notiz_app/daten/zustand/app_state.dart';

import 'package:notiz_app/core/locales.dart';

import 'abschnitt_kopf.dart';

/// Bearbeiten: Assistiertes Bearbeiten ein/aus.
class EditingSection extends StatelessWidget {
  const EditingSection({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionHeader(
          title: tr('sec_editing'),
          icon: Icons.edit_note_outlined,
        ),
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.playlist_add_check_outlined),
            title: Text(tr('assisted_editing')),
            subtitle: Text(tr('assisted_editing_sub')),
            value: s.assistedEditingEnabled,
            onChanged: s.setAssistedEditingEnabled,
          ),
        ),
      ],
    );
  }
}
