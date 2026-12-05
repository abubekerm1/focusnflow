// Study group details and whether the current mock user has joined.
class StudyGroupModel {
  const StudyGroupModel({
    required this.id,
    required this.name,
    required this.description,
    required this.memberCount,
    this.isJoined = false,
  });

  final String id;
  final String name;
  final String description;
  final int memberCount;
  final bool isJoined;

  StudyGroupModel copyWith({int? memberCount, bool? isJoined}) {
    return StudyGroupModel(
      id: id,
      name: name,
      description: description,
      memberCount: memberCount ?? this.memberCount,
      isJoined: isJoined ?? this.isJoined,
    );
  }

  factory StudyGroupModel.fromMap(Map<String, dynamic> map) {
    return StudyGroupModel(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      memberCount: map['memberCount'] as int? ?? 0,
      isJoined: map['isJoined'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'memberCount': memberCount,
        'isJoined': isJoined,
      };
}
