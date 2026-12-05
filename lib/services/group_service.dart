// In-memory study group data and membership changes.
import '../models/study_group_model.dart';

class GroupService {
  final List<StudyGroupModel> _groups = [
    const StudyGroupModel(
      id: 'g1',
      name: 'Calculus Crew',
      description: 'Weekly problem-solving sessions for Calculus II.',
      memberCount: 12,
      isJoined: true,
    ),
    const StudyGroupModel(
      id: 'g2',
      name: 'History Think Tank',
      description: 'Discussing big ideas from across world history.',
      memberCount: 8,
    ),
    const StudyGroupModel(
      id: 'g3',
      name: 'Pre-med Study Hall',
      description: 'Quiet co-working and exam preparation.',
      memberCount: 24,
    ),
  ];

  List<StudyGroupModel> getGroups() {
    // TODO: Replace with a Firestore query for available study groups.
    return List.unmodifiable(_groups);
  }

  void createGroup(String name, String description) {
    // TODO: Save the new group to Firestore.
    _groups.add(
      StudyGroupModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        description: description,
        memberCount: 1,
        isJoined: true,
      ),
    );
  }

  void toggleMembership(String id) {
    // TODO: Update group membership and member count in Firestore.
    final index = _groups.indexWhere((group) => group.id == id);
    if (index < 0) return;
    final group = _groups[index];
    final joined = !group.isJoined;
    _groups[index] = group.copyWith(
      isJoined: joined,
      memberCount: group.memberCount + (joined ? 1 : -1),
    );
  }
}
