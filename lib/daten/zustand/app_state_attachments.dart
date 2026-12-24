part of 'app_state.dart';

/// Lokale Speicherung und Verwaltung von Notizanhängen.
extension AppStateAttachmentsExtension on AppState {
  Future<void> addPendingAttachment(
    Note note, {
    required String sourcePath,
    required String filename,
    required String type,
  }) async {
    final pending = await _attachments.storeFile(
      noteId: note.id,
      sourcePath: sourcePath,
      filename: filename,
      type: type,
    );
    await _addPending(note, pending);
  }

  Future<void> addPendingBytes(
    Note note, {
    required List<int> bytes,
    required String filename,
    required String type,
  }) async {
    final pending = await _attachments.storeBytes(
      noteId: note.id,
      bytes: bytes,
      filename: filename,
      type: type,
    );
    await _addPending(note, pending);
  }

  Future<void> addPendingStream(
    Note note, {
    required Stream<List<int>> stream,
    required String filename,
    required String type,
  }) async {
    final pending = await _attachments.storeStream(
      noteId: note.id,
      stream: stream,
      filename: filename,
      type: type,
    );
    await _addPending(note, pending);
  }

  Future<void> _addPending(Note note, PendingAttachment pending) async {
    note.pendingAttachments.add(pending);
    note.dirty = true;
    note.dirtyFields.add('attachments');
    await _persist();
    notifyChanged();
    _schedulePush(note);
  }

  Future<void> removeAttachment(Note note, NoteAttachment attachment) async {
    if (!note.attachments.remove(attachment)) return;
    final content = removeAttachmentImageReferences(
      note.content,
      attachment.name,
    );
    if (content != note.content) {
      note.content = content;
      note.dirtyFields.add('content');
    }
    note.dirty = true;
    note.dirtyFields.add('attachments');
    note.dirtyFields.add('attachmentList');
    await _persist();
    notifyChanged();
    _schedulePush(note);
  }

  Future<void> removePendingAttachment(
    Note note,
    PendingAttachment attachment,
  ) async {
    if (!note.pendingAttachments.contains(attachment)) return;
    final file = File(attachment.path);
    if (await file.exists()) await file.delete();

    note.pendingAttachments.remove(attachment);
    if (attachment.uploadedName case final name?) {
      note.attachments.removeWhere((item) => item.name == name);
      note.dirtyFields.add('attachments');
      note.dirtyFields.add('attachmentList');
    } else if (note.pendingAttachments.isEmpty &&
        !note.dirtyFields.contains('attachmentList')) {
      note.dirtyFields.remove('attachments');
    }
    note.dirty =
        note.dirtyFields.isNotEmpty || note.pendingAttachments.isNotEmpty;
    await _persist();
    notifyChanged();
    _schedulePush(note);
  }

  Future<List<int>> fetchAttachment(String name) =>
      _attachments.fetch(name, api);
}
