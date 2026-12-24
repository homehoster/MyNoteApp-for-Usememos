class NoteAttachment {
  final String name;
  final String filename;
  final String type;
  final int size;

  const NoteAttachment({
    required this.name,
    required this.filename,
    required this.type,
    this.size = 0,
  });

  factory NoteAttachment.fromServer(Map<String, dynamic> json) =>
      NoteAttachment(
        name: json['name'] as String? ?? '',
        filename: json['filename'] as String? ?? 'Anhang',
        type: json['type'] as String? ?? 'application/octet-stream',
        size: int.tryParse('${json['size'] ?? 0}') ?? 0,
      );

  factory NoteAttachment.fromJson(Map<String, dynamic> json) => NoteAttachment(
    name: json['name'] as String? ?? '',
    filename: json['filename'] as String? ?? 'Anhang',
    type: json['type'] as String? ?? 'application/octet-stream',
    size: json['size'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'filename': filename,
    'type': type,
    'size': size,
  };
}

/// Entfernt Markdown-Bildreferenzen, die zu dem angegebenen Anhang gehören.
String removeAttachmentImageReferences(String content, String attachmentName) {
  final id = Uri.encodeComponent(attachmentName.split('/').last);
  final imageReference = RegExp(
    r'!\[[^\]]*\]\([^)\r\n]*/file/attachments/' +
        RegExp.escape(id) +
        r"""(?:[?#][^)\s]*)?(?:\s+["'][^)]*["'])?\)""",
  );
  return content.replaceAll(imageReference, '');
}

/// PendingAttachment repräsentiert einen Anhang, der noch nicht hochgeladen wurde.
class PendingAttachment {
  final String path;
  final String filename;
  final String type;
  final int size;
  String? uploadedName;

  PendingAttachment({
    required this.path,
    required this.filename,
    required this.type,
    required this.size,
    this.uploadedName,
  });

  factory PendingAttachment.fromJson(Map<String, dynamic> json) =>
      PendingAttachment(
        path: json['path'] as String,
        filename: json['filename'] as String,
        type: json['type'] as String,
        size: json['size'] as int? ?? 0,
        uploadedName: json['uploadedName'] as String?,
      );

  Map<String, dynamic> toJson() => {
    'path': path,
    'filename': filename,
    'type': type,
    'size': size,
    if (uploadedName != null) 'uploadedName': uploadedName,
  };
}
