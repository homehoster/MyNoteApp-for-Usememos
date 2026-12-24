part of 'app_state.dart';

/// Verwaltung des optionalen Standorts einer Notiz.
extension AppStateLocationsExtension on AppState {
  Future<void> setLocation(Note note, NoteLocation location) async {
    note.location = location;
    note.dirty = true;
    note.dirtyFields.add('location');
    await _persist();
    notifyChanged();
    _schedulePush(note);
  }

  Future<void> removeLocation(Note note) async {
    if (note.location == null) return;
    await _updateNoteField(note, 'location', () => note.location = null);
  }
}
