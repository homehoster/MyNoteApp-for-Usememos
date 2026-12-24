import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:notiz_app/daten/zustand/app_state.dart';

import 'package:notiz_app/core/locales.dart';

import 'abschnitt_kopf.dart';

/// Datenschutz: Bilder aus Markdown blockieren.
class PrivacySection extends StatelessWidget {
  const PrivacySection({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionHeader(
          title: tr('sec_privacy'),
          icon: Icons.privacy_tip_outlined,
        ),
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.hide_image_outlined),
            title: Text(tr('block_images')),
            subtitle: Text(tr('block_images_sub')),
            value: s.blockMarkdownImages,
            onChanged: s.setBlockMarkdownImages,
          ),
        ),
      ],
    );
  }
}
