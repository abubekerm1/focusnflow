// Dashboard overview with shortcuts to assignments and the study planner.
import 'package:flutter/material.dart';

import '../../models/assignment_model.dart';
import '../../models/user_model.dart';
import '../../services/assignment_service.dart';
import '../../services/group_service.dart';
import '../../widgets/section_header.dart';
import '../planner/planner_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.user,
    required this.assignmentService,
    required this.groupService,
    required this.onAssignmentsTap,
  });

  final UserModel? user;
  final AssignmentService assignmentService;
  final GroupService groupService;
  final VoidCallback onAssignmentsTap;

  @override
  Widget build(BuildContext context) {
    final assignments = assignmentService
        .getAssignments()
        .where((item) => !item.isCompleted)
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final groups = groupService.getGroups().where((group) => group.isJoined).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('FocusNFlow'),
        actions: [
          IconButton(
            tooltip: 'Study planner',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PlannerScreen(
                  assignmentService: assignmentService,
                ),
              ),
            ),
            icon: const Icon(Icons.auto_awesome_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            'Welcome${user?.name.isNotEmpty == true ? ', ${user!.name}' : ''}!',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'A little progress each day adds up.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Upcoming assignments',
            action: TextButton(
              onPressed: onAssignmentsTap,
              child: const Text('See all'),
            ),
          ),
          if (assignments.isEmpty)
            const _InfoCard(text: 'You are all caught up. Nice work!')
          else
            ...assignments.take(3).map((item) => _AssignmentPreview(item: item)),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Today’s study plan'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFFE8F0FF),
                    child: Icon(Icons.auto_awesome, color: Color(0xFF2563EB)),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Make a focused plan',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        SizedBox(height: 4),
                        Text('Build a schedule around your deadlines.'),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Generate study plan',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PlannerScreen(
                          assignmentService: assignmentService,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Your study groups'),
          if (groups.isEmpty)
            const _InfoCard(text: 'Join a study group to learn together.')
          else
            ...groups.take(3).map(
                  (group) => Card(
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.groups_outlined)),
                      title: Text(group.name),
                      subtitle: Text('${group.memberCount} members'),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Text(text),
        ),
      );
}

class _AssignmentPreview extends StatelessWidget {
  const _AssignmentPreview({required this.item});
  final AssignmentModel item;

  @override
  Widget build(BuildContext context) {
    final daysLeft = item.dueDate.difference(DateTime.now()).inDays;
    final dueText = daysLeft <= 0 ? 'Due today' : 'Due in $daysLeft days';
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE8F0FF),
          child: Icon(Icons.assignment_outlined, color: Color(0xFF2563EB)),
        ),
        title: Text(item.title),
        subtitle: Text('${item.course} • $dueText'),
        trailing: Text(item.priority),
      ),
    );
  }
}
