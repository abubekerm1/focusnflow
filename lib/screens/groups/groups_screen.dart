// Browse, create, and join or leave mock study groups.
import 'package:flutter/material.dart';

import '../../models/study_group_model.dart';
import '../../services/group_service.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key, required this.groupService});

  final GroupService groupService;

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  Future<void> _createGroup() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create a study group'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Group name'),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: _required,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              widget.groupService.createGroup(
                nameController.text.trim(),
                descriptionController.text.trim(),
              );
              Navigator.pop(context, true);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
    nameController.dispose();
    descriptionController.dispose();
    if (created == true && mounted) setState(() {});
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;

  @override
  Widget build(BuildContext context) {
    final groups = widget.groupService.getGroups();
    return Scaffold(
      appBar: AppBar(title: const Text('Study groups')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'groups-fab',
        onPressed: _createGroup,
        icon: const Icon(Icons.add),
        label: const Text('Create group'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: groups.length,
        itemBuilder: (context, index) => _GroupCard(
          group: groups[index],
          onMembershipChanged: () {
            widget.groupService.toggleMembership(groups[index].id);
            setState(() {});
          },
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.group,
    required this.onMembershipChanged,
  });

  final StudyGroupModel group;
  final VoidCallback onMembershipChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.groups_outlined)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(group.name,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                Text('${group.memberCount} members'),
              ],
            ),
            const SizedBox(height: 12),
            Text(group.description),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: group.isJoined
                  ? OutlinedButton(
                      onPressed: onMembershipChanged,
                      child: const Text('Leave group'),
                    )
                  : FilledButton(
                      onPressed: onMembershipChanged,
                      child: const Text('Join group'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
