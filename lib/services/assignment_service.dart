// In-memory assignment data and CRUD operations for the demo.
import '../models/assignment_model.dart';

class AssignmentService {
  final List<AssignmentModel> _assignments = [
    AssignmentModel(
      id: 'a1',
      title: 'Research paper draft',
      description: 'Write the first draft and add three academic sources.',
      course: 'Psychology 201',
      dueDate: DateTime.now().add(const Duration(days: 1)),
      priority: 'High',
    ),
    AssignmentModel(
      id: 'a2',
      title: 'Problem set 4',
      description: 'Complete questions 1–12 from chapter six.',
      course: 'Calculus II',
      dueDate: DateTime.now().add(const Duration(days: 3)),
      priority: 'Medium',
    ),
    AssignmentModel(
      id: 'a3',
      title: 'Reading response',
      description: 'Prepare a one-page response to this week’s reading.',
      course: 'World History',
      dueDate: DateTime.now().add(const Duration(days: 5)),
      priority: 'Low',
    ),
  ];

  List<AssignmentModel> getAssignments() {
    // TODO: Replace with a Firestore collection query for the signed-in user.
    return List.unmodifiable(_assignments);
  }

  void addAssignment(AssignmentModel assignment) {
    // TODO: Replace with a Firestore document write.
    _assignments.add(assignment);
  }

  void updateAssignment(AssignmentModel assignment) {
    // TODO: Replace with a Firestore document update.
    final index = _assignments.indexWhere((item) => item.id == assignment.id);
    if (index >= 0) _assignments[index] = assignment;
  }

  void deleteAssignment(String id) {
    // TODO: Replace with a Firestore document delete.
    _assignments.removeWhere((assignment) => assignment.id == id);
  }

  void toggleCompleted(String id) {
    // TODO: Persist the completion state to the matching Firestore document.
    final index = _assignments.indexWhere((item) => item.id == id);
    if (index >= 0) {
      final item = _assignments[index];
      _assignments[index] = item.copyWith(isCompleted: !item.isCompleted);
    }
  }
}
