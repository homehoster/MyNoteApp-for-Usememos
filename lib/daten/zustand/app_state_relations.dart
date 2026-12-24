part of 'app_state.dart';

/// Verwaltung von Verweisen zwischen Memos.
extension AppStateRelationsExtension on AppState {
  Future<void> addMemoReference(Note note, Note relatedNote) async {
    if (note.isLocal || relatedNote.isLocal) {
      throw StateError(tr('both_synced'));
    }
    if (note.id == relatedNote.id ||
        note.relatedMemoIds.contains(relatedNote.id)) {
      return;
    }
    note.relations.add(
      MemoRelation(
        memoId: note.id,
        relatedMemoId: relatedNote.id,
        relatedMemoSnippet: relatedNote.title,
      ),
    );
    await _saveMemoRelations(note);
  }

  Future<void> removeMemoReference(MemoRelation relation) async {
    final note = byId(relation.memoId);
    if (note == null) {
      throw StateError(tr('linked_unavailable'));
    }
    final oldLength = note.relations.length;
    note.relations.removeWhere(
      (existing) =>
          existing.memoId == relation.memoId &&
          existing.relatedMemoId == relation.relatedMemoId &&
          existing.type == relation.type,
    );
    if (note.relations.length == oldLength) return;
    await _saveMemoRelations(note);
  }

  Future<void> _saveMemoRelations(Note note) async {
    note.dirty = true;
    note.dirtyFields.add('relations');
    await _persist();
    notifyChanged();
    _schedulePush(note);
  }
}
