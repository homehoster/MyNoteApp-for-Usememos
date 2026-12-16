import 'package:material_ui/material_ui.dart';

import '../../core/locales.dart';
import '../hauptanzeige/home_screen.dart';
import '../helfer/note_toc.dart';
import '../einstellungen/settings_screen.dart';
import '../helfer/app_version_text.dart';

/// Seitenmenü mit dem Inhaltsverzeichnis (Überschriften) der Notiz.
class NoteContentsDrawer extends StatelessWidget {
  final NoteNavigation navigation;
  final VoidCallback onClose;

  /// Wird mit der Textposition der gewählten Überschrift aufgerufen.
  final ValueChanged<int> onSelect;

  const NoteContentsDrawer({
    super.key,
    required this.navigation,
    required this.onClose,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: IconButton(
                tooltip: tr('close_contents'),
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HomeScreen(),
                    ),
                  );
                },
              ),
              title: Text(
                tr('table_of_contents'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: navigation.entries.length,
                itemBuilder: (context, index) {
                  final entry = navigation.entries[index];
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsetsDirectional.only(
                      start: 16.0 + (entry.level - 1) * 16,
                      end: 16,
                    ),
                    title: Text(
                      entry.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => onSelect(entry.offset),
                  );
                },
              ),
            ),
            // Unten verankert: Einstellungen und App-Version.
          const Divider(height: 1),
          ListTile(
            dense: true,
            leading: const Icon(Icons.settings_outlined),
            title: Text(tr('settings')),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Center(
                child: AppVersionText(
                  showBuild: false,
                  prefix: '${tr('my_notes')} v',
                  style: TextStyle(color: Colors.grey[400], fontSize: 11),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
