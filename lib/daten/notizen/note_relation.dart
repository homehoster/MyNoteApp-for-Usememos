/// Referenzbeziehung zwischen einer Notiz und einer verknüpften Notiz.
///
/// Die optionalen Ausschnitte dienen der Vorschau; die technischen IDs werden
/// für das Laden und Aktualisieren der Serverbeziehungen verwendet.
class MemoRelation {
  final String memoId;
  final String relatedMemoId;
  final String type;
  final String? memoSnippet;
  final String? relatedMemoSnippet;

  const MemoRelation({
    required this.memoId,
    required this.relatedMemoId,
    this.type = 'REFERENCE',
    this.memoSnippet,
    this.relatedMemoSnippet,
  });

  factory MemoRelation.fromServer(Map<String, dynamic> json) {
    final memo = json['memo'] as Map<String, dynamic>? ?? const {};
    final relatedMemo =
        json['relatedMemo'] as Map<String, dynamic>? ?? const {};
    return MemoRelation(
      memoId: _memoId(memo['name'] as String? ?? ''),
      relatedMemoId: _memoId(relatedMemo['name'] as String? ?? ''),
      type: json['type'] as String? ?? 'REFERENCE',
      memoSnippet: memo['snippet'] as String?,
      relatedMemoSnippet: relatedMemo['snippet'] as String?,
    );
  }

  factory MemoRelation.fromJson(Map<String, dynamic> json) => MemoRelation(
    memoId: json['memoId'] as String,
    relatedMemoId: json['relatedMemoId'] as String,
    type: json['type'] as String? ?? 'REFERENCE',
    memoSnippet: json['memoSnippet'] as String?,
    relatedMemoSnippet: json['relatedMemoSnippet'] as String?,
  );

  String? otherMemoId(String id) {
    if (memoId == id) return relatedMemoId;
    if (relatedMemoId == id) return memoId;
    return null;
  }

  String? otherMemoSnippet(String id) {
    if (memoId == id) return relatedMemoSnippet;
    if (relatedMemoId == id) return memoSnippet;
    return null;
  }

  Map<String, dynamic> toServerJson() => {
    'memo': {'name': 'memos/$memoId'},
    'relatedMemo': {'name': 'memos/$relatedMemoId'},
    'type': type,
  };

  Map<String, dynamic> toJson() => {
    'memoId': memoId,
    'relatedMemoId': relatedMemoId,
    'type': type,
    if (memoSnippet != null) 'memoSnippet': memoSnippet,
    if (relatedMemoSnippet != null) 'relatedMemoSnippet': relatedMemoSnippet,
  };
}

String _memoId(String name) => name.split('/').last;
