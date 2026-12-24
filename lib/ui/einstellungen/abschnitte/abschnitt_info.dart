import 'package:material_ui/material_ui.dart';

import 'package:notiz_app/ui/gemeinsam/widgets/app_version_text.dart';
import 'package:notiz_app/core/locales.dart';

import 'abschnitt_kopf.dart';

/// Info: App-Name, Version und Beschreibung.
class InfoSection extends StatelessWidget {
  const InfoSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionHeader(title: tr('sec_info'), icon: Icons.info_outline),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('my_notes'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                const AppVersionText(),
                const SizedBox(height: 4),
                Text(tr('about_text')),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
