// class PendingAttachment {
//   final String path;
//   final String filename;
//   final String type;
//   final int size;
//   String? uploadedName;

//   PendingAttachment({
//     required this.path,
//     required this.filename,
//     required this.type,
//     required this.size,
//     this.uploadedName,
//   });

//   factory PendingAttachment.fromJson(Map<String, dynamic> json) =>
//       PendingAttachment(
//         path: json['path'] as String,
//         filename: json['filename'] as String,
//         type: json['type'] as String,
//         size: json['size'] as int? ?? 0,
//         uploadedName: json['uploadedName'] as String?,
//       );

//   Map<String, dynamic> toJson() => {
//     'path': path,
//     'filename': filename,
//     'type': type,
//     'size': size,
//     if (uploadedName != null) 'uploadedName': uploadedName,
//   };
// }
