// Shared add/edit form; submits data to the mock assignment service.
import 'package:flutter/material.dart';

import '../../models/assignment_model.dart';
import '../../services/assignment_service.dart';

class AssignmentFormScreen extends StatefulWidget {
  const AssignmentFormScreen({
    super.key,
    required this.assignmentService,
    this.assignment,
  });

  final AssignmentService assignmentService;
  final AssignmentModel? assignment;

  @override
  State<AssignmentFormScreen> createState() => _AssignmentFormScreenState();
}

class _AssignmentFormScreenState extends State<AssignmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _courseController;
  late DateTime _dueDate;
  late String _priority;

  bool get _isEditing => widget.assignment != null;

  @override
  void initState() {
    super.initState();
    final assignment = widget.assignment;
    _titleController = TextEditingController(text: assignment?.title ?? '');
    _descriptionController =
        TextEditingController(text: assignment?.description ?? '');
    _courseController = TextEditingController(text: assignment?.course ?? '');
    _dueDate = assignment?.dueDate ?? DateTime.now().add(const Duration(days: 1));
    _priority = assignment?.priority ?? 'Medium';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _courseController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate.isBefore(DateTime.now()) ? DateTime.now() : _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final old = widget.assignment;
    final assignment = AssignmentModel(
      id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      course: _courseController.text.trim(),
      dueDate: _dueDate,
      priority: _priority,
      isCompleted: old?.isCompleted ?? false,
    );
    if (_isEditing) {
      widget.assignmentService.updateAssignment(assignment);
    } else {
      widget.assignmentService.addAssignment(assignment);
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit assignment' : 'Add assignment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: _required,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: _required,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _courseController,
              decoration: const InputDecoration(labelText: 'Course'),
              validator: _required,
            ),
            const SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Due date'),
              subtitle: Text('${_dueDate.month}/${_dueDate.day}/${_dueDate.year}'),
              trailing: IconButton(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month_outlined),
              ),
              onTap: _pickDate,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _priority,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: const ['Low', 'Medium', 'High']
                  .map((priority) => DropdownMenuItem(
                        value: priority,
                        child: Text(priority),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _priority = value);
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Save changes' : 'Add assignment'),
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;
}
