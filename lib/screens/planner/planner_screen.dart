// Generate and display a local study plan using the fake AI service.
import 'package:flutter/material.dart';

import '../../models/study_plan_model.dart';
import '../../services/ai_service.dart';
import '../../services/assignment_service.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key, required this.assignmentService});

  final AssignmentService assignmentService;

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final _hoursController = TextEditingController(text: '4');
  final _aiService = AiService();
  StudyPlanModel? _plan;
  bool _isGenerating = false;

  @override
  void dispose() {
    _hoursController.dispose();
    super.dispose();
  }

  Future<void> _generatePlan() async {
    final hours = int.tryParse(_hoursController.text);
    if (hours == null || hours < 1 || hours > 24) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a number of hours from 1 to 24.')),
      );
      return;
    }
    setState(() => _isGenerating = true);
    try {
      final plan = await _aiService.generateStudyPlan(
        assignments: widget.assignmentService.getAssignments(),
        availableHoursPerDay: hours,
      );
      if (mounted) setState(() => _plan = plan);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI study planner')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Make time for what matters.',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'We’ll prioritize your upcoming assignments and build a simple daily schedule.',
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _hoursController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Available hours today',
              suffixText: 'hours',
              prefixIcon: Icon(Icons.schedule_outlined),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _isGenerating ? null : _generatePlan,
            icon: _isGenerating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome),
            label: Text(_isGenerating ? 'Building your plan…' : 'Generate study plan'),
          ),
          if (_plan != null) ...[
            const SizedBox(height: 28),
            Text('Your schedule',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ..._plan!.sessions.asMap().entries.map(
                  (entry) => Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text('${entry.key + 1}')),
                      title: Text(entry.value),
                    ),
                  ),
                ),
            const SizedBox(height: 8),
            Text(
              'Generated ${_plan!.date.month}/${_plan!.date.day}/${_plan!.date.year}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
