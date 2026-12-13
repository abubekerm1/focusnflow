import 'package:flutter/material.dart';

import '../../services/ai_service.dart';
import '../../services/assignment_service.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key, required this.assignmentService});

  final AssignmentService assignmentService;

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final _hoursControllers = List.generate(
    3,
    (_) => TextEditingController(text: '4'),
  );
  final _aiService = AiService();

  PlanComparison? _comparison;
  String? _errorMessage;

  @override
  void dispose() {
    for (final controller in _hoursControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _generatePlan() {
    final hours = <int>[];

    for (final controller in _hoursControllers) {
      final value = int.tryParse(controller.text.trim());
      if (value == null || value < 0 || value > 15) {
        _showError('Enter a whole number from 0 to 15 for each day.');
        return;
      }
      hours.add(value);
    }

    if (hours.every((value) => value == 0)) {
      _showError('Enter at least one available hour to make a plan.');
      return;
    }

    final comparison = _aiService.comparePlans(
      assignments: widget.assignmentService.getAssignments(),
      availableHours: hours,
      now: DateTime.now(),
    );

    setState(() {
      _comparison = comparison;
      _errorMessage = null;
    });
  }

  void _showError(String message) {
    setState(() {
      _comparison = null;
      _errorMessage = message;
    });
  }

  Widget _planCard(String title, PlannerResult plan) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Conflicts: ${plan.conflicts}'),
            Text('Workload gap: ${plan.workloadGap} minutes'),
            Text('Unscheduled tasks: ${plan.unscheduled.length}'),
            const SizedBox(height: 8),
            if (plan.sessions.isEmpty) const Text('No sessions scheduled.'),
            for (final session in plan.sessions)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(session),
              ),
            for (final reason in plan.unscheduled)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(reason),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final comparison = _comparison;
    const days = ['Today', 'Tomorrow', 'Day after tomorrow'];

    return Scaffold(
      appBar: AppBar(title: const Text('Study Planner')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Enter your free hours for each day. Each study block is '
            '30 minutes. Daily windows start at 9:00 AM, and today’s '
            'plan skips time that has already passed.',
          ),
          const SizedBox(height: 16),
          for (var day = 0; day < days.length; day++) ...[
            TextField(
              controller: _hoursControllers[day],
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: days[day],
                suffixText: 'hours',
              ),
              onChanged: (_) {
                if (_comparison != null || _errorMessage != null) {
                  setState(() {
                    _comparison = null;
                    _errorMessage = null;
                  });
                }
              },
            ),
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: _generatePlan,
            child: const Text('Generate study plan'),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (comparison != null) ...[
            const SizedBox(height: 12),
            if (comparison.usedBaseline)
              const Text(
                'Using deadline-first because it schedules more tasks.',
              ),
            const Text(
              'Workload gap is the difference in scheduled minutes '
              'between your busiest and lightest available days.',
            ),
            _planCard('Recommended plan', comparison.recommended),
            _planCard('Deadline-first baseline', comparison.baseline),
          ],
        ],
      ),
    );
  }
}