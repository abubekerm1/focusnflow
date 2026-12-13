import 'package:flutter_test/flutter_test.dart';
import 'package:focusnflow/models/assignment_model.dart';
import 'package:focusnflow/services/ai_service.dart';

AssignmentModel task(String id, DateTime dueDate) {
  return AssignmentModel(
    id: id,
    title: 'Task $id',
    description: '',
    course: 'CSC 4360',
    dueDate: dueDate,
    priority: 'Medium',
  );
}

void main() {
  final planner = AiService();
  final now = DateTime(2026, 12, 13, 8);

  test('spreads three tasks across two available days', () {
    final result = planner.comparePlans(
      assignments: [
        task('1', DateTime(2026, 12, 14, 11)),
        task('2', DateTime(2026, 12, 15, 11)),
        task('3', DateTime(2026, 12, 16, 11)),
      ],
      availableHours: [0, 2, 2],
      now: now,
    );

    expect(result.recommended.workloadGap, 30);
    expect(result.baseline.workloadGap, 90);
    expect(result.recommended.unscheduled, isEmpty);
    expect(result.baseline.unscheduled, isEmpty);

    expect(result.recommended.sessions, [
      '12/14, 09:00–09:30 Task 1 (CSC 4360)',
      '12/14, 09:30–10:00 Task 3 (CSC 4360)',
      '12/15, 09:00–09:30 Task 2 (CSC 4360)',
    ]);
  });

  test('leaves a task unscheduled when it cannot fit before its deadline', () {
    final result = planner.comparePlans(
      assignments: [task('1', DateTime(2026, 12, 14, 9, 15))],
      availableHours: [0, 1, 1],
      now: now,
    );

    expect(result.recommended.sessions, isEmpty);
    expect(result.baseline.sessions, isEmpty);
    expect(result.recommended.unscheduled, [
      'Task 1: no free block before its deadline.',
    ]);
    expect(result.baseline.unscheduled, hasLength(1));
  });

  test('rejects a schedule with no available hours', () {
    expect(
      () => planner.comparePlans(
        assignments: [task('1', DateTime(2026, 12, 14, 11))],
        availableHours: [0, 0, 0],
        now: now,
      ),
      throwsArgumentError,
    );
  });
}