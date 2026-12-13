import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../../Daten/app_state.dart';
import '../../../core/locales.dart';
import 'abschnitt_kopf.dart';

/// Im- und Export: Backup-Ordner, automatische Backups, Aufbewahrung,
/// Export und Import.
class BackupSection extends StatefulWidget {
  const BackupSection({super.key});

  @override
  State<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends State<BackupSection> {
  bool backupBusy = false;

  Future<void> _chooseBackupFolder() async {
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => backupBusy = true);
    try {
      await state.chooseBackupFolder();
      if (mounted && state.backupFolderUri != null) {
        messenger.showSnackBar(
          SnackBar(content: Text(tr('backup_folder_saved'))),
        );
      }
    } catch (error) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(tr('backup_folder_set_failed', {'error': '$error'})),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => backupBusy = false);
    }
  }

  Future<void> _exportBackup() async {
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => backupBusy = true);
    try {
      await state.exportBackupNow();
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(tr('export_saved'))));
      }
    } catch (error) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(tr('export_failed', {'error': '$error'}))),
        );
      }
    } finally {
      if (mounted) setState(() => backupBusy = false);
    }
  }

  Future<void> _importBackup() async {
    final messenger = ScaffoldMessenger.of(context);
    Directory? importTempDirectory;
    try {
      final selected = await FilePicker.pickFile(
        dialogTitle: tr('backup_select'),
        type: FileType.custom,
        allowedExtensions: const ['zip'],
      );
      if (selected == null || !mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(tr('backup_import_title')),
          content: Text(tr('backup_import_body')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(tr('cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(tr('import')),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final state = context.read<AppState>();
      setState(() => backupBusy = true);
      final path = selected.path;
      if (path != null) {
        await state.importBackup(File(path));
      } else {
        importTempDirectory = await Directory.systemTemp.createTemp(
          'notiz_backup_import_',
        );
        final temporary = File(
          p.join(importTempDirectory.path, p.basename(selected.name)),
        );
        final sink = temporary.openWrite();
        try {
          var copiedBytes = 0;
          await for (final chunk in selected.readAsByteStream()) {
            copiedBytes += chunk.length;
            if (copiedBytes > 2 * 1024 * 1024 * 1024) {
              throw FileSystemException(tr('backup_too_large'));
            }
            sink.add(chunk);
          }
          await sink.flush();
        } finally {
          await sink.close();
        }
        await state.importBackup(temporary);
      }
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(tr('backup_imported'))));
      }
    } catch (error) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(tr('import_failed', {'error': '$error'}))),
        );
      }
    } finally {
      try {
        if (importTempDirectory != null && await importTempDirectory.exists()) {
          await importTempDirectory.delete(recursive: true);
        }
      } catch (error) {
        if (mounted) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(tr('temp_delete_failed', {'error': '$error'})),
            ),
          );
        }
      } finally {
        if (mounted) setState(() => backupBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;
    final messenger = ScaffoldMessenger.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionHeader(
          title: tr('sec_import_export'),
          icon: Icons.import_export_outlined,
        ),
        Card(
          child: Column(
            children: [
              ListTile(
                enabled: !backupBusy,
                leading: Icon(
                  s.backupFolderError == null
                      ? Icons.folder_open_outlined
                      : Icons.warning_amber_rounded,
                  color: s.backupFolderError == null
                      ? null
                      : scheme.error,
                ),
                title: Text(tr('backup_folder_set')),
                subtitle: Text(
                  s.backupFolderError ??
                      (s.backupFolderUri == null
                          ? tr('no_target')
                          : tr('folder_ok')),
                  style: s.backupFolderError == null
                      ? null
                      : TextStyle(color: scheme.error),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: backupBusy ? null : _chooseBackupFolder,
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.backup_outlined),
                title: Text(tr('auto_backup')),
                subtitle: Text(tr('auto_backup_sub')),
                value: s.automaticBackupsEnabled,
                onChanged: backupBusy || s.backupFolderUri == null
                    ? null
                    : (value) async {
                        try {
                          await s.setAutomaticBackupsEnabled(value);
                        } catch (error) {
                          if (mounted) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  tr('setting_failed', {
                                    'error': '$error',
                                  }),
                                ),
                              ),
                            );
                          }
                        }
                      },
              ),
              ListTile(
                enabled: !backupBusy && s.automaticBackupsEnabled,
                leading: const Icon(Icons.history_outlined),
                title: Text(tr('retained_versions')),
                trailing: DropdownButton<int>(
                  value: s.backupRetentionCount,
                  onChanged: !s.automaticBackupsEnabled || backupBusy
                      ? null
                      : (value) {
                          if (value != null) {
                            s.setBackupRetentionCount(value);
                          }
                        },
                  items: [
                    for (var count = 2; count <= 10; count++)
                      DropdownMenuItem(
                        value: count,
                        child: Text('$count'),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                enabled: !backupBusy && s.backupFolderUri != null,
                leading: const Icon(Icons.save_alt_outlined),
                title: Text(tr('export_now')),
                subtitle: Text(tr('export_now_sub')),
                onTap: backupBusy ? null : _exportBackup,
              ),
              const Divider(height: 1),
              ListTile(
                enabled: !backupBusy,
                leading: const Icon(Icons.folder_zip_outlined),
                title: Text(tr('backup_import')),
                subtitle: Text(tr('backup_import_sub')),
                onTap: backupBusy ? null : _importBackup,
              ),
              if (backupBusy)
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: LinearProgressIndicator(),
                ),
              if (s.backupError != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    s.backupError!,
                    style: TextStyle(color: scheme.error),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
