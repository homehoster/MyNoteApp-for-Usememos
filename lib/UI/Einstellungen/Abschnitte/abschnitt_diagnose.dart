import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../Daten/app_state.dart';
import '../../../core/locales.dart';
import '../../../core/log.dart';
import 'abschnitt_kopf.dart';

/// Diagnose: Logging ein/aus, Log teilen und löschen.
class DiagnosticsSection extends StatefulWidget {
  const DiagnosticsSection({super.key});

  @override
  State<DiagnosticsSection> createState() => _DiagnosticsSectionState();
}

class _DiagnosticsSectionState extends State<DiagnosticsSection> {
  bool clearingLog = false;

  Future<void> _clearLog() async {
    final msg = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('log_delete_title')),
        content: Text(tr('log_delete_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('delete')),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => clearingLog = true);
    try {
      await LogService.clear();
      if (mounted) {
        msg.showSnackBar(SnackBar(content: Text(tr('log_deleted'))));
      }
    } catch (e) {
      if (mounted) {
        msg.showSnackBar(
          SnackBar(content: Text(tr('log_delete_failed', {'e': '$e'}))),
        );
      }
    } finally {
      if (mounted) setState(() => clearingLog = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionHeader(
          title: tr('sec_diagnostics'),
          icon: Icons.bug_report_outlined,
        ),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.description_outlined),
                title: Text(tr('logging_enable')),
                subtitle: Text(tr('logging_sub')),
                value: s.logEnabled,
                onChanged: s.setLogEnabled,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.share,
                  color: Colors.deepPurple,
                ),
                title: Text(tr('log_share')),
                subtitle: Text(tr('log_share_sub')),
                onTap: () async {
                  final msg = ScaffoldMessenger.of(context);
                  final ok = await LogService.share();
                  if (!ok) {
                    msg.showSnackBar(
                      SnackBar(content: Text(tr('no_logs'))),
                    );
                  }
                },
              ),
              const Divider(height: 1),
              ListTile(
                enabled: !clearingLog,
                leading: Icon(Icons.delete_outline, color: scheme.error),
                title: Text(tr('log_delete')),
                subtitle: Text(tr('log_delete_sub')),
                onTap: clearingLog ? null : _clearLog,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
