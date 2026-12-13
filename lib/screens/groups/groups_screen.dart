import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/study_group_model.dart';
import '../../services/group_service.dart';
import 'group_chat_screen.dart';
import 'group_sessions_screen.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key, required this.groupService});

  final GroupService groupService;

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  late final _groups = _watchGroups();
  String _courseFilter = '';
  bool _saving = false;

  Stream<List<StudyGroupModel>> _watchGroups() async* {
    yield* widget.groupService.watchGroups();
  }

  Future<void> _save(Future<void> Function() action) async {
    if (_saving) return;
    setState(() => _saving = true);

    try {
      await action();
    } on StateError catch (error) {
      _showMessage(error.message);
    } on ArgumentError catch (error) {
      _showMessage(error.message.toString());
    } on FirebaseException catch (error) {
      _showMessage(
        error.code == 'permission-denied'
            ? 'You do not have permission to make that change.'
            : 'Could not save the change. Check your connection and try again.',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _createGroup() async {
    final formKey = GlobalKey<FormState>();
    var name = '';
    var description = '';
    var course = '';
    var capacity = 10;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create a study group'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Group name'),
                  maxLength: 80,
                  validator: _required,
                  onSaved: (value) => name = value!.trim(),
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Course'),
                  maxLength: 30,
                  validator: _required,
                  onSaved: (value) => course = value!.trim(),
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLength: 300,
                  validator: _required,
                  onSaved: (value) => description = value!.trim(),
                ),
                TextFormField(
                  initialValue: '10',
                  decoration: const InputDecoration(labelText: 'Capacity'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final number = int.tryParse(value?.trim() ?? '');
                    if (number == null || number < 2 || number > 50) {
                      return 'Enter a whole number from 2 to 50.';
                    }
                    return null;
                  },
                  onSaved: (value) => capacity = int.parse(value!.trim()),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final form = formKey.currentState!;
              if (!form.validate()) return;
              form.save();
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    await _save(() => widget.groupService.createGroup(
          name,
          description,
          course: course,
          capacity: capacity,
        ));
  }

  String? _required(String? value) {
    return value == null || value.trim().isEmpty
        ? 'This field is required.'
        : null;
  }

  Future<void> _manageMembers(StudyGroupModel group) async {
    try {
      final document = await FirebaseFirestore.instance
          .collection('groups')
          .doc(group.id)
          .get();
      if (!mounted) return;

      final members = List<String>.from(
        document.data()?['memberIds'] as List? ?? [],
      )..remove(group.ownerId);

      if (members.isEmpty) {
        _showMessage('No other members to remove.');
        return;
      }

      final memberId = await showDialog<String>(
        context: context,
        builder: (dialogContext) => SimpleDialog(
          title: const Text('Select a member to remove'),
          children: [
            for (final id in members)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(dialogContext, id),
                child: Text(id),
              ),
          ],
        ),
      );

      if (!mounted || memberId == null) return;
      await _save(() => widget.groupService.removeMember(group.id, memberId));
    } on FirebaseException {
      _showMessage('Could not load members. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Study groups')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'groups-fab',
        onPressed: _saving ? null : _createGroup,
        icon: const Icon(Icons.add),
        label: const Text('Create group'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(labelText: 'Filter by course'),
              onChanged: (value) {
                setState(() => _courseFilter = value.trim().toLowerCase());
              },
            ),
          ),
          if (_saving) const LinearProgressIndicator(),
          Expanded(
            child: StreamBuilder<List<StudyGroupModel>>(
              stream: _groups,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Could not load groups.'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final groups = snapshot.data!.where((group) {
                  return group.course.toLowerCase().contains(_courseFilter);
                }).toList();

                if (groups.isEmpty) {
                  return const Center(child: Text('No study groups found.'));
                }

                final uid = FirebaseAuth.instance.currentUser?.uid;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  children: [
                    for (final group in groups)
                      Card(
                        child: ListTile(
                          leading: group.isJoined
                              ? IconButton(
                                  tooltip: 'Open group chat',
                                  icon: const Icon(Icons.chat_outlined),
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => GroupChatScreen(
                                          groupId: group.id,
                                          groupName: group.name,
                                        ),
                                      ),
                                    );
                                  },
                                )
                              : null,
                          title: Text(group.name),
                          onTap: group.isJoined
                              ? () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => GroupSessionsScreen(
                                        groupId: group.id,
                                        groupName: group.name,
                                        isOwner: group.ownerId == uid,
                                      ),
                                    ),
                                  )
                              : null,
                          subtitle: Text(
                            '${group.course} · '
                            '${group.memberCount}/${group.capacity} members'
                            '\n${group.description}',
                          ),
                          isThreeLine: true,
                          trailing: group.ownerId == uid
                              ? TextButton(
                                  onPressed: _saving
                                      ? null
                                      : () => _manageMembers(group),
                                  child: const Text('Manage'),
                                )
                              : TextButton(
                                  onPressed: _saving
                                      ? null
                                      : () => _save(
                                            () => widget.groupService
                                                .toggleMembership(
                                              group.id,
                                              join: !group.isJoined,
                                            ),
                                          ),
                                  child: Text(
                                    group.isJoined ? 'Leave' : 'Join',
                                  ),
                                ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}