// A study resource shared with the campus community.
class ResourceModel {
  const ResourceModel({
    required this.id,
    required this.title,
    required this.fileName,
    required this.uploadedBy,
  });

  final String id;
  final String title;
  final String fileName;
  final String uploadedBy;

  factory ResourceModel.fromMap(Map<String, dynamic> map) {
    return ResourceModel(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      fileName: map['fileName'] as String? ?? '',
      uploadedBy: map['uploadedBy'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'fileName': fileName,
        'uploadedBy': uploadedBy,
      };
}
