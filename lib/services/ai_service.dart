// Deterministic local planner until an AI provider is configured.
import '../models/assignment_model.dart';
import '../models/study_plan_model.dart';

class AiService {
  Future<StudyPlanModel> generateStudyPlan({
    required List<AssignmentModel> assignments,
    required int availableHoursPerDay,
  }) async {
    // TODO: Send assignment details and availability to Gemini/OpenAI here.
    // Keep API keys on a trusted backend rather than shipping them in the app.
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final pending = assignments.where((item) => !item.isCompleted).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    if (availableHoursPerDay < 1) {
      throw ArgumentError('Enter at least one available hour.');
    }

    final sessions = <String>[];
    var hoursUsed = 0;
    for (final assignment in pending) {
      if (hoursUsed >= availableHoursPerDay) break;
      final hours = assignment.priority == 'High' ? 2 : 1;
      final allocated = hoursUsed + hours > availableHoursPerDay
          ? availableHoursPerDay - hoursUsed
          : hours;
      sessions.add(
        '${_timeLabel(hoursUsed)}–${_timeLabel(hoursUsed + allocated)}  '
        '${assignment.title} (${assignment.course})',
      );
      hoursUsed += allocated;
    }
    if (sessions.isEmpty) {
      sessions.add('You are all caught up — take a well-earned break!');
    } else if (hoursUsed < availableHoursPerDay) {
      sessions.add(
        '${_timeLabel(hoursUsed)}–${_timeLabel(availableHoursPerDay)}  '
        'Review notes and take a short break',
      );
    }
    return StudyPlanModel(date: DateTime.now(), sessions: sessions);
  }

  String _timeLabel(int hourOffset) {
    final hour = 9 + hourOffset;
    final displayHour = hour > 12 ? hour - 12 : hour;
    final suffix = hour >= 12 ? 'PM' : 'AM';
    return '$displayHour:00 $suffix';
  }
}
