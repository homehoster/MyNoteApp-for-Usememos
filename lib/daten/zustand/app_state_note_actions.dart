part of 'app_state.dart';

/// Sichtbarkeit und Zustandsaktionen für vorhandene Notizen.
extension AppStateNoteActionsExtension on AppState {
  Future<void> setPinned(Note note, bool value) =>
      _updateNoteField(note, 'pinned', () => note.pinned = value);

  Future<void> archive(Note note) =>
      _updateNoteField(note, 'state', () => note.state = NoteState.archived);

  Future<void> restore(Note note) =>
      _updateNoteField(note, 'state', () => note.state = NoteState.normal);

  Future<void> setVisibility(Note note, String visibility) async {
    if (note.visibility == visibility) return;
    if (visibility == 'SPACE' && note.space == null) {
      throw ArgumentError(tr('visibility_needs_space'));
    }
    note.visibilityBeforeSpace = visibility == 'SPACE' ? note.visibility : null;
    note.visibility = visibility;
    note.dirty = true;
    note.dirtyFields.add('visibility');
    await _persist();
    notifyChanged();
    _schedulePush(note);
  }

  Future<void> assignSpace(Note note, MemoSpace? space) async {
    if (note.space == space?.name) return;
    note.space = space?.name;
    if (space != null && note.visibility != 'SPACE') {
      note.visibilityBeforeSpace = note.visibility;
      note.visibility = 'SPACE';
    } else if (space == null && note.visibility == 'SPACE') {
      note.visibility = note.visibilityBeforeSpace ?? 'PRIVATE';
      note.visibilityBeforeSpace = null;
    }
    note.dirty = true;
    note.dirtyFields.add('space');
    note.dirtyFields.add('visibility');
    await _persist();
    notifyChanged();
    _schedulePush(note);
  }

  Future<void> _updateNoteField(
    Note note,
    String field,
    void Function() update,
  ) async {
    update();
    note.dirty = true;
    note.dirtyFields.add(field);
    await _persist();
    notifyChanged();
    _schedulePush(note);
  }
}
