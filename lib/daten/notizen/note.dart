import 'package:notiz_app/core/locales.dart';

import 'note_attachment.dart';
import 'note_location.dart';
import 'note_relation.dart';

export 'note_attachment.dart';
export 'note_location.dart';
export 'note_relation.dart';

/// Sichtbarkeitszustand einer Notiz im lokalen Bestand.
enum NoteState { normal, archived }

List<Note> filterNotesByQuery(Iterable<Note> notes, String query) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) return notes.toList();
  return notes
      .where(
        (note) =>
            note.title.toLowerCase().contains(normalizedQuery) ||
            note.content.toLowerCase().contains(normalizedQuery),
      )
      .toList();
}

/// Vollständiges Datenmodell einer Notiz.
///
/// Enthält den Markdown-Inhalt, Synchronisationsmetadaten, Anlagen,
/// Verknüpfungen und optionalen Standort. Lokale Änderungen werden über
/// [dirty] und [dirtyFields] erfasst.
class Note {
  String id;
  String content;
  DateTime updated;
  bool pinned;
  bool dirty;
  bool deleted;
  bool busy = false;
  NoteState state;
  String visibility;
  String? visibilityBeforeSpace;
  String? space;
  List<String> tags;
  List<NoteAttachment> attachments;
  List<PendingAttachment> pendingAttachments;
  List<MemoRelation> relations;
  NoteLocation? location;
  final Set<String> dirtyFields;

  Note({
    required this.id,
    required this.content,
    required this.updated,
    this.pinned = false,
    this.dirty = false,
    this.deleted = false,
    this.state = NoteState.normal,
    this.visibility = 'PRIVATE',
    this.visibilityBeforeSpace,
    this.space,
    List<String>? tags,
    List<NoteAttachment>? attachments,
    List<PendingAttachment>? pendingAttachments,
    List<MemoRelation>? relations,
    this.location,
    Set<String>? dirtyFields,
  }) : tags = tags ?? _extractTags(content),
       attachments = attachments ?? [],
       pendingAttachments = pendingAttachments ?? [],
       relations = _uniqueRelations(relations ?? []),
       dirtyFields = dirtyFields ?? {};

  bool get isLocal => id.startsWith('local-');

  bool get hasPendingMedia => pendingAttachments.isNotEmpty || location != null;

  List<String> get relatedMemoIds => relations
      .where((relation) => relation.type == 'REFERENCE')
      .map((relation) => relation.otherMemoId(id))
      .whereType<String>()
      .where((relatedId) => relatedId.isNotEmpty && relatedId != id)
      .toSet()
      .toList();

  String get title {
    for (final line in content.split('\n')) {
      final title = line
          .replaceFirst(RegExp(r'^\s*(#+\s*|[-*]\s*(\[[ xX]\]\s*)?)'), '')
          .trim();
      if (title.isNotEmpty) return title;
    }
    return tr('empty_note');
  }

  String get preview {
    final lines = content
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .skip(1)
        .take(2);
    return lines.join(' · ');
  }

  factory Note.fromServer(Map<String, dynamic> json) => Note(
    id: (json['name'] as String).split('/').last,
    content: json['content'] as String? ?? '',
    updated:
        DateTime.tryParse(json['updateTime'] as String? ?? '')?.toLocal() ??
        DateTime.now(),
    pinned: json['pinned'] as bool? ?? false,
    state: json['state'] == 'ARCHIVED' ? NoteState.archived : NoteState.normal,
    visibility: json['visibility'] as String? ?? 'PRIVATE',
    visibilityBeforeSpace: json['visibilityBeforeSpace'] as String?,
    space: (json['space'] as String?)?.isEmpty == true
        ? null
        : json['space'] as String?,
    tags:
        (json['tags'] as List?)?.whereType<String>().toList() ??
        _extractTags(json['content'] as String? ?? ''),
    attachments: (json['attachments'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(NoteAttachment.fromServer)
        .toList(),
    relations: (json['relations'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(MemoRelation.fromServer)
        .toList(),
    location: json['location'] is Map<String, dynamic>
        ? NoteLocation.fromJson(json['location'] as Map<String, dynamic>)
        : null,
  );

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'] as String,
    content: json['content'] as String? ?? '',
    updated: DateTime.parse(json['updated'] as String),
    pinned: json['pinned'] as bool? ?? false,
    dirty: json['dirty'] as bool? ?? false,
    deleted: json['deleted'] as bool? ?? false,
    state: json['state'] == 'archived' ? NoteState.archived : NoteState.normal,
    visibility: json['visibility'] as String? ?? 'PRIVATE',
    visibilityBeforeSpace: json['visibilityBeforeSpace'] as String?,
    space: json['space'] as String?,
    tags:
        (json['tags'] as List?)?.whereType<String>().toList() ??
        _extractTags(json['content'] as String? ?? ''),
    attachments: (json['attachments'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(NoteAttachment.fromJson)
        .toList(),
    pendingAttachments: (json['pendingAttachments'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(PendingAttachment.fromJson)
        .toList(),
    relations: (json['relations'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(MemoRelation.fromJson)
        .toList(),
    location: json['location'] is Map<String, dynamic>
        ? NoteLocation.fromJson(json['location'] as Map<String, dynamic>)
        : null,
    dirtyFields: json['dirtyFields'] is List
        ? (json['dirtyFields'] as List).whereType<String>().toSet()
        : (json['dirty'] == true ? {'content'} : <String>{}),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'content': content,
    'updated': updated.toIso8601String(),
    'pinned': pinned,
    'dirty': dirty,
    'deleted': deleted,
    'state': state.name,
    'visibility': visibility,
    'visibilityBeforeSpace': visibilityBeforeSpace,
    'space': space,
    'tags': tags,
    'attachments': attachments
        .map((attachment) => attachment.toJson())
        .toList(),
    'pendingAttachments': pendingAttachments
        .map((attachment) => attachment.toJson())
        .toList(),
    'relations': relations.map((relation) => relation.toJson()).toList(),
    'location': location?.toJson(),
    'dirtyFields': dirtyFields.toList(),
  };
}

List<MemoRelation> _uniqueRelations(Iterable<MemoRelation> relations) {
  final identities = <(String, String, String)>{};
  return relations
      .where(
        (relation) => identities.add((
          relation.memoId,
          relation.relatedMemoId,
          relation.type,
        )),
      )
      .toList();
}

List<String> _extractTags(String content) {
  final tags = <String>{};
  for (final match in RegExp(
    r'(?<![\w/])#([A-Za-z0-9_-]+)',
  ).allMatches(content)) {
    final tag = match.group(1);
    if (tag != null) tags.add(tag);
  }
  return tags.toList()..sort();
}
