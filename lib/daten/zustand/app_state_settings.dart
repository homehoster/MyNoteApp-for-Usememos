part of 'app_state.dart';

/// Einstellungen für Darstellung und Bedienung.
extension AppStateSettingsExtension on AppState {
  Future<void> setTheme(AppTheme mode) async {
    themeSelection = mode;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt('theme', mode.index);
    notifyChanged();
  }

  Future<void> setBlockMarkdownImages(bool value) async {
    blockMarkdownImages = value;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('blockMarkdownImages', value);
    notifyChanged();
  }

  Future<void> setAssistedEditingEnabled(bool value) async {
    assistedEditingEnabled = value;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('assistedEditingEnabled', value);
    notifyChanged();
  }

  Future<void> setLanguage(String value) async {
    language = value;
    await Locales.load(value);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('language', value);
    notifyChanged();
  }

  Future<void> setLogEnabled(bool value) async {
    logEnabled = value;
    LogService.setEnabled(value);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('log', value);
    LogService.log('Logging ${value ? 'aktiviert' : 'deaktiviert'}');
    notifyChanged();
  }
}
