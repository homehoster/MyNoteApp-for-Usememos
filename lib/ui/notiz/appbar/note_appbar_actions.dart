import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:notiz_app/daten/notizen/note.dart';
import 'package:notiz_app/daten/zustand/app_state.dart';
import 'package:notiz_app/core/locales.dart';
import 'package:notiz_app/ui/gemeinsam/dialoge/space_dialogs.dart';
import 'package:notiz_app/ui/gemeinsam/widgets/note_visibility.dart';

/// Menü zur Sichtbarkeit der Notiz (privat / geschützt / öffentlich / Bereich).
class NoteVisibilityMenu extends StatelessWidget {
  final Note note;
  const NoteVisibilityMenu({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    TextStyle? bold(String value) => note.visibility == value
        ? const TextStyle(fontWeight: FontWeight.bold)
        : null;
    return PopupMenuButton<String>(
      tooltip: tr('visibility_tooltip', {
        'label': visibilityLabel(note.visibility),
      }),
      icon: Icon(visibilityIcon(note.visibility)),
      onSelected: (visibility) async {
        await s.setVisibility(note, visibility);
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'PRIVATE',
          child: menuLabel(
            Icons.lock_outline,
            tr('vis_private'),
            style: bold('PRIVATE'),
          ),
        ),
        PopupMenuItem(
          value: 'PUBLIC',
          child: menuLabel(
            Icons.public_outlined,
            tr('vis_public'),
            style: bold('PUBLIC'),
          ),
        ),
        PopupMenuItem(
          value: 'PROTECTED',
          child: menuLabel(
            Icons.group_outlined,
            tr('vis_protected'),
            style: bold('PROTECTED'),
          ),
        ),
        if (note.space != null)
          PopupMenuItem(
            value: 'SPACE',
            child: menuLabel(
              Icons.folder_shared_outlined,
              tr('vis_space'),
              style: bold('SPACE'),
            ),
          ),
      ],
    );
  }
}

/// Schalter: Notiz im Homescreen-Widget anzeigen.
class NoteWidgetToggle extends StatelessWidget {
  final Note note;
  const NoteWidgetToggle({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return IconButton(
      icon: Icon(
        s.widgetIds.contains(note.id) ? Icons.widgets : Icons.widgets_outlined,
      ),
      tooltip: tr('show_in_widget'),
      onPressed: () => s.toggleWidget(note),
    );
  }
}

/// Weiteres Menü: Anheften, Archivieren/Wiederherstellen, Bereich zuordnen.
class NoteOverflowMenu extends StatelessWidget {
  final Note note;
  const NoteOverflowMenu({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'pin':
            s.setPinned(note, !note.pinned);
          case 'archive':
            s.archive(note);
          case 'restore':
            s.restore(note);
          case 'space':
            chooseSpaceForNote(context, s, note);
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'pin',
          child: menuLabel(
            Icons.push_pin_outlined,
            note.pinned ? tr('unpin') : tr('pin'),
          ),
        ),
        if (note.state == NoteState.normal)
          PopupMenuItem(
            value: 'archive',
            child: menuLabel(Icons.archive_outlined, tr('archive_action')),
          )
        else
          PopupMenuItem(
            value: 'restore',
            child: menuLabel(Icons.unarchive_outlined, tr('restore')),
          ),
        if (s.spacesSupported == true)
          PopupMenuItem(
            value: 'space',
            child: menuLabel(Icons.folder_open_outlined, tr('assign_space')),
          ),
      ],
    );
  }
}
