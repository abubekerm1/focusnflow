class StudyGroupModel {
  const StudyGroupModel({
    required this.id,
    required this.name,
    required this.description,
    required this.memberCount,
    this.isJoined = false,
    this.course = '',
    this.capacity = 30,
    this.ownerId = '',
  });

  final String id;
  final String name;
  final String description;
  final int memberCount;
  final bool isJoined;
  final String course;
  final int capacity;
  final String ownerId;

  StudyGroupModel copyWith({int? memberCount, bool? isJoined}) {
    return StudyGroupModel(
      id: id,
      name: name,
      description: description,
      memberCount: memberCount ?? this.memberCount,
      isJoined: isJoined ?? this.isJoined,
      course: course,
      capacity: capacity,
      ownerId: ownerId,
    );
  }

  factory StudyGroupModel.fromMap(Map<String, dynamic> map) {
    return StudyGroupModel(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      memberCount: map['memberCount'] as int? ?? 0,
      isJoined: map['isJoined'] as bool? ?? false,
      course: map['course'] as String? ?? '',
      capacity: map['capacity'] as int? ?? 30,
      ownerId: map['ownerId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'memberCount': memberCount,
        'isJoined': isJoined,
        'course': course,
        'capacity': capacity,
        'ownerId': ownerId,
      };
}