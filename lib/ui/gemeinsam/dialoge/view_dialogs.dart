import 'package:material_ui/material_ui.dart';

import 'package:notiz_app/daten/ansichten/saved_view.dart';
import 'package:notiz_app/core/locales.dart';
import 'package:notiz_app/daten/zustand/app_state.dart';

/// Dialog zum Anlegen oder Bearbeiten einer gespeicherten Ansicht
/// (Name, Symbol und Filter für Text, Tag, Anheften, Anhänge, Standort).
/// Ohne [view] wird eine neue Ansicht angelegt.
///
/// Ansichten sind rein lokal; Memos kennt dafür keinen Endpunkt.
Future<void> editView(
  BuildContext context,
  AppState state, {
  SavedView? view,
}) async {
  final dialogContext = Navigator.of(context, rootNavigator: true).context;
  final result = await showDialog<Map<String, String>>(
    context: dialogContext,
    builder: (_) => _ViewEditDialog(view: view),
  );
  if (result == null || !dialogContext.mounted) return;
  await state.saveView(
    SavedView(
      id: view?.id ?? 'view-${DateTime.now().microsecondsSinceEpoch}',
      name: result['name']!,
      icon: result['icon']!.isEmpty ? '◉' : result['icon']!,
      textContains: result['text']!.isEmpty ? null : result['text'],
      tag: result['tag']!.isEmpty ? null : result['tag'],
      pinned: switch (result['pinned']) {
        'pinned' => true,
        'notPinned' => false,
        _ => null,
      },
      hasAttachments: switch (result['attachments']) {
        'yes' => true,
        'no' => false,
        _ => null,
      },
      hasLocation: switch (result['location']) {
        'yes' => true,
        'no' => false,
        _ => null,
      },
    ),
  );
}

class _ViewEditDialog extends StatefulWidget {
  final SavedView? view;

  const _ViewEditDialog({this.view});

  @override
  State<_ViewEditDialog> createState() => _ViewEditDialogState();
}

class _ViewEditDialogState extends State<_ViewEditDialog> {
  late final TextEditingController _name;
  late final TextEditingController _icon;
  late final TextEditingController _textContains;
  late final TextEditingController _tag;
  late String _pinned;
  late String _attachments;
  late String _location;

  @override
  void initState() {
    super.initState();
    final view = widget.view;
    _name = TextEditingController(text: view?.name ?? '');
    _icon = TextEditingController(text: view?.icon ?? '◉');
    _textContains = TextEditingController(text: view?.textContains ?? '');
    _tag = TextEditingController(text: view?.tag ?? '');
    _pinned = view?.pinned == null
        ? 'any'
        : view!.pinned!
        ? 'pinned'
        : 'notPinned';
    _attachments = view?.hasAttachments == null
        ? 'any'
        : view!.hasAttachments!
        ? 'yes'
        : 'no';
    _location = view?.hasLocation == null
        ? 'any'
        : view!.hasLocation!
        ? 'yes'
        : 'no';
  }

  @override
  void dispose() {
    _name.dispose();
    _icon.dispose();
    _textContains.dispose();
    _tag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.view == null ? tr('view_create') : tr('view_edit')),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(labelText: tr('name')),
          ),
          TextField(
            controller: _icon,
            decoration: InputDecoration(labelText: tr('icon_emoji')),
          ),
          TextField(
            controller: _textContains,
            decoration: InputDecoration(labelText: tr('view_text_contains')),
          ),
          TextField(
            controller: _tag,
            decoration: InputDecoration(labelText: tr('view_tag')),
          ),
          DropdownButtonFormField<String>(
            initialValue: _pinned,
            decoration: InputDecoration(labelText: tr('pin')),
            items: [
              DropdownMenuItem(value: 'any', child: Text(tr('any'))),
              DropdownMenuItem(value: 'pinned', child: Text(tr('only_pinned'))),
              DropdownMenuItem(
                value: 'notPinned',
                child: Text(tr('not_pinned')),
              ),
            ],
            onChanged: (value) => setState(() => _pinned = value ?? 'any'),
          ),
          DropdownButtonFormField<String>(
            initialValue: _attachments,
            decoration: InputDecoration(labelText: tr('attachments')),
            items: [
              DropdownMenuItem(value: 'any', child: Text(tr('any'))),
              DropdownMenuItem(
                value: 'yes',
                child: Text(tr('with_attachments')),
              ),
              DropdownMenuItem(
                value: 'no',
                child: Text(tr('without_attachments')),
              ),
            ],
            onChanged: (value) => setState(() => _attachments = value ?? 'any'),
          ),
          DropdownButtonFormField<String>(
            initialValue: _location,
            decoration: InputDecoration(labelText: tr('location')),
            items: [
              DropdownMenuItem(value: 'any', child: Text(tr('any'))),
              DropdownMenuItem(value: 'yes', child: Text(tr('with_location'))),
              DropdownMenuItem(
                value: 'no',
                child: Text(tr('without_location')),
              ),
            ],
            onChanged: (value) => setState(() => _location = value ?? 'any'),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(tr('cancel')),
      ),
      FilledButton(
        onPressed: () {
          if (_name.text.trim().isNotEmpty) {
            Navigator.pop(context, {
              'name': _name.text.trim(),
              'icon': _icon.text.trim(),
              'text': _textContains.text.trim(),
              'tag': _tag.text.trim(),
              'pinned': _pinned,
              'attachments': _attachments,
              'location': _location,
            });
          }
        },
        child: Text(tr('save')),
      ),
    ],
  );
}
