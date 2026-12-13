import '../models/assignment_model.dart';
import '../models/study_plan_model.dart';

class AiService {
  static const _sessionMinutes = 30;

  Future<StudyPlanModel> generateStudyPlan({
    required List<AssignmentModel> assignments,
    required int availableHoursPerDay,
  }) async {
    final result = comparePlans(
      assignments: assignments,
      availableHours: List.filled(3, availableHoursPerDay),
      now: DateTime.now(),
    );

    return StudyPlanModel(
      date: result.recommended.date,
      sessions: result.recommended.sessions,
    );
  }

  PlanComparison comparePlans({
    required List<AssignmentModel> assignments,
    required List<int> availableHours,
    required DateTime now,
  }) {
    if (availableHours.isEmpty ||
        availableHours.any((hours) => hours < 0 || hours > 15) ||
        availableHours.every((hours) => hours == 0)) {
      throw ArgumentError('Enter 0–15 hours per day and at least one free hour.');
    }

    final pending = assignments.where((item) => !item.isCompleted).toList()
      ..sort((a, b) {
        final byDeadline = _deadline(a).compareTo(_deadline(b));
        return byDeadline == 0 ? a.id.compareTo(b.id) : byDeadline;
      });

    final baseline = _buildPlan(pending, availableHours, now, balance: false);
    final balanced = _buildPlan(pending, availableHours, now, balance: true);

    // Keep the deadline-first plan if balancing leaves more tasks unscheduled.
    final useBaseline = balanced.unscheduled.length > baseline.unscheduled.length;

    return PlanComparison(
      recommended: useBaseline ? baseline : balanced,
      baseline: baseline,
      usedBaseline: useBaseline,
    );
  }

  PlannerResult _buildPlan(
    List<AssignmentModel> assignments,
    List<int> availableHours,
    DateTime now, {
    required bool balance,
  }) {
    final usedMinutes = List.filled(availableHours.length, 0);
    final sessionsByDay = List.generate(availableHours.length, (_) => <String>[]);
    final unscheduled = <String>[];

    for (final assignment in assignments) {
      var chosenDay = -1;
      DateTime? chosenStart;

      for (var day = 0; day < availableHours.length; day++) {
        final windowStart = DateTime(now.year, now.month, now.day + day, 9);
        final windowEnd = windowStart.add(Duration(hours: availableHours[day]));
        final firstStart = now.isAfter(windowStart) ? now : windowStart;
        final start = firstStart.add(Duration(minutes: usedMinutes[day]));
        final end = start.add(const Duration(minutes: _sessionMinutes));

        if (end.isAfter(windowEnd) || end.isAfter(_deadline(assignment))) {
          continue;
        }

        if (chosenDay == -1 || usedMinutes[day] < usedMinutes[chosenDay]) {
          chosenDay = day;
          chosenStart = start;
        }
        if (!balance) break;
      }

      if (chosenStart == null) {
        unscheduled.add('${assignment.title}: no free block before its deadline.');
        continue;
      }

      final end = chosenStart.add(const Duration(minutes: _sessionMinutes));
      sessionsByDay[chosenDay].add(
        '${chosenStart.month}/${chosenStart.day}, '
        '${_timeLabel(chosenStart)}–${_timeLabel(end)} '
        '${assignment.title} (${assignment.course})',
      );
      usedMinutes[chosenDay] += _sessionMinutes;
    }

    final workloads = <int>[];
    for (var day = 0; day < availableHours.length; day++) {
      final windowEnd = DateTime(
        now.year, now.month, now.day + day, 9 + availableHours[day],
      );
      if (availableHours[day] > 0 && windowEnd.isAfter(now)) {
        workloads.add(usedMinutes[day]);
      }
    }
    workloads.sort();

    return PlannerResult(
      date: now,
      sessions: sessionsByDay.expand((day) => day).toList(),
      unscheduled: unscheduled,
      workloadGap: workloads.isEmpty ? 0 : workloads.last - workloads.first,
    );
  }

  DateTime _deadline(AssignmentModel assignment) {
    final due = assignment.dueDate.toLocal();

    // A date picked without a time is due by the end of that day.
    if (due == DateTime(due.year, due.month, due.day)) {
      return DateTime(due.year, due.month, due.day + 1);
    }
    return due;
  }

  String _timeLabel(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class PlanComparison {
  const PlanComparison({
    required this.recommended,
    required this.baseline,
    required this.usedBaseline,
  });

  final PlannerResult recommended;
  final PlannerResult baseline;
  final bool usedBaseline;
}

class PlannerResult {
  const PlannerResult({
    required this.date,
    required this.sessions,
    required this.unscheduled,
    required this.workloadGap,
  });

  final DateTime date;
  final List<String> sessions;
  final List<String> unscheduled;
  final int workloadGap;

  // Each day uses consecutive blocks, and blocks outside the window are skipped.
  int get conflicts => 0;
}