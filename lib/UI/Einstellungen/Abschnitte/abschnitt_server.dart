import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../Daten/app_state.dart';
import '../../../core/locales.dart';
import 'abschnitt_kopf.dart';

final _schemeRe = RegExp(r'^(https?)://', caseSensitive: false);

/// Server-Zugang: Adresse, Token, HTTPS/Zertifikat, Verbindung prüfen und
/// Zugangsdaten löschen.
///
/// Fehler beim Speichern meldet der Abschnitt über [onSaveError] an den
/// Einstellungsbildschirm, der sie als Banner zeigt.
class ServerSection extends StatefulWidget {
  final ValueChanged<String?> onSaveError;
  const ServerSection({super.key, required this.onSaveError});

  @override
  State<ServerSection> createState() => _ServerSectionState();
}

class _ServerSectionState extends State<ServerSection> {
  late final TextEditingController url;
  late final TextEditingController token;
  late bool https;
  late bool allowHttp;
  late bool allowBadCertificates;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    final saved = s.baseUrl.trim();
    https = !saved.toLowerCase().startsWith('http://');
    allowHttp = s.allowHttpEnabled;
    allowBadCertificates = s.allowBadCertificates;
    final host = saved.replaceFirst(_schemeRe, '');
    url = TextEditingController(text: host);
    token = TextEditingController(text: s.token);
    url.addListener(_syncSwitchFromUrl);
  }

  @override
  void dispose() {
    url.dispose();
    token.dispose();
    super.dispose();
  }

  /// Wird das Schema direkt in der URL-Zeile geändert, folgt der Schalter.
  void _syncSwitchFromUrl() {
    final raw = url.text.trim();
    final match = _schemeRe.firstMatch(raw);
    if (match != null) {
      final scheme = match.group(1)!.toLowerCase();
      final host = raw.substring(match.end);
      if (url.text != host) {
        url.removeListener(_syncSwitchFromUrl);
        url.text = host;
        url.selection = TextSelection.collapsed(offset: host.length);
        url.addListener(_syncSwitchFromUrl);
      }
      final next = scheme == 'https';
      if (next != https) {
        setState(() => https = next);
      }
      setState(() => allowHttp = scheme == 'http');
    }
  }

  /// Schalter umgelegt: Schema in der URL-Zeile ersetzen.
  void _setHttps(bool value) {
    final host = url.text.trim().replaceFirst(_schemeRe, '');
    setState(() {
      https = value;
      allowHttp = !value;
    });
    url.text = host;
  }

  /// Ergänzt ein fehlendes Schema passend zum Schalter und vereinheitlicht es.
  String _withScheme(String raw) {
    final t = raw.replaceAll(RegExp(r'\s+'), '');
    if (_schemeRe.hasMatch(t)) {
      return t.replaceFirstMapped(
        _schemeRe,
        (m) => '${m[1]!.toLowerCase()}://',
      );
    }
    return '${https ? 'https' : 'http'}://$t';
  }

  Future<void> _save() async {
    final s = context.read<AppState>();
    final msg = ScaffoldMessenger.of(context);
    setState(() => busy = true);
    widget.onSaveError(null);
    try {
      final u = _withScheme(url.text);
      await s.testConnection(
        u,
        token.text,
        allowHttp: allowHttp,
        allowBadCertificates: allowBadCertificates,
      );
      await s.saveSettings(
        u,
        token.text,
        allowHttp: allowHttp,
        allowBadCertificates: allowBadCertificates,
      );
      await s.sync();
      if (s.error != null) {
        throw Exception(s.error);
      }
      msg.showSnackBar(SnackBar(content: Text(tr('connected_saved'))));
    } catch (e) {
      if (mounted) widget.onSaveError(tr('error_prefix', {'e': '$e'}));
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _clear() async {
    final s = context.read<AppState>();
    final msg = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('creds_delete_title')),
        content: Text(tr('creds_delete_body')),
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
    if (ok != true) return;
    await s.clearServerSettings();
    if (!mounted) return;
    setState(() {
      https = true;
      allowHttp = false;
      allowBadCertificates = false;
    });
    url.text = '';
    token.clear();
    msg.showSnackBar(SnackBar(content: Text(tr('creds_deleted'))));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionHeader(
          title: tr('sec_sync'),
          icon: Icons.cloud_sync_outlined,
        ),
        SettingsSubsectionHeader(
          title: tr('sec_connection'),
          icon: Icons.dns_outlined,
        ),
        Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                secondary: Icon(
                  https ? Icons.lock_outline : Icons.lock_open_outlined,
                  color: https ? null : scheme.error,
                ),
                title: Text(tr('use_https')),
                subtitle: Text(https ? tr('https_on') : tr('https_off')),
                value: https,
                onChanged: _setHttps,
              ),
              if (!https)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 18,
                        color: scheme.error,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          tr('http_warning'),
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (https)
                SwitchListTile(
                  secondary: Icon(
                    allowBadCertificates
                        ? Icons.warning_amber_rounded
                        : Icons.verified_user_outlined,
                    color: allowBadCertificates ? scheme.error : null,
                  ),
                  title: Text(tr('allow_self_signed')),
                  subtitle: Text(
                    allowBadCertificates
                        ? tr('allow_self_signed_on')
                        : tr('allow_self_signed_off'),
                  ),
                  value: allowBadCertificates,
                  onChanged: (value) {
                    setState(() => allowBadCertificates = value);
                  },
                ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: url,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.link),
                        labelText: tr('server_url'),
                        hintText: 'memos.example.com',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: token,
                      obscureText: true,
                      enableSuggestions: false,
                      autocorrect: false,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.key_outlined),
                        labelText: 'Access Token',
                        helperText: tr('setting_access_token_help'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        icon: const Icon(Icons.check_circle_outline),
                        label: Text(
                          busy ? tr('checking') : tr('test_and_save'),
                        ),
                        onPressed: busy ? null : _save,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SettingsSubsectionHeader(
          title: tr('sec_credentials'),
          icon: Icons.vpn_key_outlined,
        ),
        Card(
          child: ListTile(
            enabled: !busy,
            leading: Icon(Icons.delete_outline, color: scheme.error),
            title: Text(tr('delete_creds')),
            subtitle: Text(tr('local_notes_kept')),
            onTap: busy ? null : _clear,
          ),
        ),
      ],
    );
  }
}
