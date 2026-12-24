import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:notiz_app/daten/zustand/app_state.dart';

import 'package:notiz_app/core/locales.dart';

import 'abschnitt_kopf.dart';

/// Darstellung: System, Hell, Dunkel oder Papier.
class AppearanceSection extends StatelessWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionHeader(
          title: tr('sec_appearance'),
          icon: Icons.palette_outlined,
        ),
        Card(
          child: RadioGroup<AppTheme>(
            groupValue: s.themeSelection,
            onChanged: (mode) {
              if (mode != null) s.setTheme(mode);
            },
            child: Column(
              children: [
                RadioListTile<AppTheme>(
                  secondary: Icon(Icons.light_mode_outlined),
                  title: Text(tr('theme_light')),
                  value: AppTheme.light,
                ),
                RadioListTile<AppTheme>(
                  secondary: Icon(Icons.dark_mode_outlined),
                  title: Text(tr('theme_dark')),
                  value: AppTheme.dark,
                ),
                RadioListTile<AppTheme>(
                  secondary: Icon(Icons.menu_book_outlined),
                  title: Text(tr('theme_paper')),
                  subtitle: Text(tr('theme_paper_sub')),
                  value: AppTheme.paper,
                ),
                RadioListTile<AppTheme>(
                  secondary: Icon(Icons.settings_brightness_outlined),
                  title: Text(tr('theme_system')),
                  value: AppTheme.system,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
