// Assignment list with completion, editing, and deletion actions.
import 'package:flutter/material.dart';

import '../../models/assignment_model.dart';
import '../../services/assignment_service.dart';
import 'assignment_form_screen.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key, required this.assignmentService});

  final AssignmentService assignmentService;

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  Future<void> _openForm([AssignmentModel? assignment]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AssignmentFormScreen(
          assignmentService: widget.assignmentService,
          assignment: assignment,
        ),
      ),
    );
    if (saved == true && mounted) setState(() {});
  }

  Future<void> _confirmDelete(AssignmentModel assignment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete assignment?'),
        content: Text('“${assignment.title}” will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.assignmentService.deleteAssignment(assignment.id);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final assignments = widget.assignmentService.getAssignments().toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return Scaffold(
      appBar: AppBar(title: const Text('Assignments')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'assignments-fab',
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Add assignment'),
      ),
      body: assignments.isEmpty
          ? const Center(child: Text('No assignments yet. Add one to get started.'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: assignments.length,
              itemBuilder: (context, index) {
                final assignment = assignments[index];
                return Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: assignment.isCompleted,
                      onChanged: (_) {
                        widget.assignmentService.toggleCompleted(assignment.id);
                        setState(() {});
                      },
                    ),
                    title: Text(
                      assignment.title,
                      style: TextStyle(
                        decoration: assignment.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(
                      '${assignment.course} • Due ${_dateLabel(assignment.dueDate)}'
                      '\n${assignment.priority} priority',
                    ),
                    isThreeLine: true,
                    onTap: () => _openForm(assignment),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') _openForm(assignment);
                        if (value == 'delete') _confirmDelete(assignment);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  String _dateLabel(DateTime date) => '${date.month}/${date.day}/${date.year}';
}
