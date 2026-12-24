part of 'app_state.dart';

/// Erstellung, Speicherung und Löschung von Notizen.
extension AppStateNotesExtension on AppState {
  Future<Note> create() async {
    final note = Note(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      content: '',
      updated: DateTime.now(),
      dirty: true,
    );
    notes.add(note);
    await _persist();
    notifyChanged();
    return note;
  }

  Future<void> discardIfEmpty(Note note) async {
    if (note.isLocal &&
        note.content.trim().isEmpty &&
        note.pendingAttachments.isEmpty &&
        note.location == null) {
      _sync.cancelPush(note);
      notes.remove(note);
      await _persist();
      notifyChanged();
    }
  }

  Future<void> saveContent(Note note, String content) async {
    if (note.deleted || note.content == content) return;
    note.content = content;
    note.tags = _extractTags(content);
    note.updated = DateTime.now();
    note.dirty = true;
    note.dirtyFields.add('content');
    await _persist();
    if (!notes.contains(note)) return;
    notifyChanged();
    _schedulePush(note);
  }

  Future<void> finishEditing(Note note, String content) async {
    await saveContent(note, content);
    await discardIfEmpty(note);
    if (notes.contains(note)) await pushNow(note);
  }

  Future<void> deleteNote(Note note) async {
    _sync.cancelPush(note);
    note.deleted = true;
    note.dirty = true;
    widgetIds.remove(note.id);
    if (note.isLocal) notes.remove(note);
    await _persist();
    notifyChanged();
    await _attachments.removeFiles(note.pendingAttachments);
    if (!note.isLocal) unawaited(_sync.push(note));
  }
}
