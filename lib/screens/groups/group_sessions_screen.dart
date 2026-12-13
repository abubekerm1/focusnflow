import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class GroupSessionsScreen extends StatefulWidget {
  const GroupSessionsScreen({
    super.key,
    required this.groupId,
    required this.groupName,
    required this.isOwner,
  });

  final String groupId;
  final String groupName;
  final bool isOwner;

  @override
  State<GroupSessionsScreen> createState() => _GroupSessionsScreenState();
}

class _GroupSessionsScreenState extends State<GroupSessionsScreen> {
  late final _schedule = FirebaseFirestore.instance
      .collection('groups')
      .doc(widget.groupId)
      .collection('schedule')
      .doc('current')
      .snapshots();

  bool _saving = false;

  Future<void> _changeSession(
    String action, {
    String? sessionId,
    DateTime? start,
  }) async {
    if (_saving) return;
    setState(() => _saving = true);

    try {
      await FirebaseFunctions.instance.httpsCallable('changeGroupSession').call(
        {
          'groupId': widget.groupId,
          'action': action,
          if (sessionId != null) 'sessionId': sessionId,
          if (start != null) 'startMs': start.millisecondsSinceEpoch,
        },
      );
    } on FirebaseFunctionsException catch (error) {
      _showMessage(error.message ?? 'Could not save the session.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickTime({String? sessionId}) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 90)),
    );
    if (!mounted || date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 16, minute: 0),
    );
    if (!mounted || time == null) return;

    final start = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (!start.isAfter(DateTime.now()) || time.minute % 30 != 0) {
      _showMessage('Choose a future time ending in :00 or :30.');
      return;
    }

    await _changeSession(
      sessionId == null ? 'propose' : 'revise',
      sessionId: sessionId,
      start: start,
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: Text('${widget.groupName} sessions')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saving ? null : () => _pickTime(),
        icon: const Icon(Icons.add),
        label: const Text('Propose session'),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _schedule,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load the group schedule.'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data();
          final now = DateTime.now().millisecondsSinceEpoch;
          final sessions = (data?['sessions'] as List? ?? [])
              .cast<Map<String, dynamic>>()
              .where((session) => (session['startMs'] as int) > now)
              .toList();
          final lastUpdate = switch (data?['lastAction']) {
            'propose' => 'Latest update: session proposed',
            'accept' => 'Latest update: member accepted',
            'revise' => 'Latest update: session time changed',
            _ => null,
          };

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              const Text(
                'Sessions last 30 minutes. Choose a :00 or :30 start.',
              ),
              _GroupFocusTimer(
                groupId: widget.groupId,
                isOwner: widget.isOwner,
              ),
              if (_saving) const LinearProgressIndicator(),
              if (lastUpdate != null) Text(lastUpdate),
              if (sessions.isEmpty) const Text('No upcoming sessions.'),
              for (final session in sessions)
                _sessionCard(context, session, uid),
            ],
          );
        },
      ),
    );
  }

  Widget _sessionCard(
    BuildContext context,
    Map<String, dynamic> session,
    String? uid,
  ) {
    final id = session['id'] as String;
    final start = DateTime.fromMillisecondsSinceEpoch(
      session['startMs'] as int,
    );
    final time = TimeOfDay.fromDateTime(start).format(context);
    final accepted = List<String>.from(session['acceptedIds'] as List);
    final canRevise = widget.isOwner || session['proposedBy'] == uid;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${start.month}/${start.day} at $time'),
            Text('${accepted.length} accepted'),
            Wrap(
              children: [
                TextButton(
                  onPressed: _saving || accepted.contains(uid)
                      ? null
                      : () => _changeSession('accept', sessionId: id),
                  child: Text(accepted.contains(uid) ? 'Accepted' : 'Accept'),
                ),
                if (canRevise)
                  TextButton(
                    onPressed: _saving ? null : () => _pickTime(sessionId: id),
                    child: const Text('Revise'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupFocusTimer extends StatefulWidget {
  const _GroupFocusTimer({required this.groupId, required this.isOwner});

  final String groupId;
  final bool isOwner;

  @override
  State<_GroupFocusTimer> createState() => _GroupFocusTimerState();
}

class _GroupFocusTimerState extends State<_GroupFocusTimer> {
  late final _timerStream = FirebaseFirestore.instance
      .collection('groups')
      .doc(widget.groupId)
      .collection('schedule')
      .doc('focusTimer')
      .snapshots();

  Timer? _ticker;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _changeTimer(String action) async {
    setState(() => _saving = true);
    try {
      await FirebaseFunctions.instance
          .httpsCallable('changeGroupFocusTimer')
          .call({'groupId': widget.groupId, 'action': action});
    } on FirebaseFunctionsException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message ?? 'Could not update the timer.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _timerStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ListTile(title: Text('Could not load the focus timer.'));
        }
        if (!snapshot.hasData) {
          return const ListTile(title: Text('Loading focus timer…'));
        }

        final data = snapshot.data?.data();
        final endsAtMs = data?['endsAtMs'] as int? ?? 0;
        final pausedMs = data?['pausedMs'] as int? ?? 0;
        final remainingMs = endsAtMs - DateTime.now().millisecondsSinceEpoch;
        final running = remainingMs > 0;
        final paused = pausedMs > 0;
        final seconds = ((running ? remainingMs : pausedMs) / 1000).ceil();
        final minutesText = (seconds ~/ 60).toString();
        final secondsText = (seconds % 60).toString().padLeft(2, '0');
        final status = running
            ? 'Running'
            : paused
            ? 'Paused'
            : data == null
            ? 'Ready for a two-minute session'
            : 'Session complete';
        final action = running
            ? 'pause'
            : paused
            ? 'resume'
            : 'start';
        final buttonLabel = running
            ? 'Pause'
            : paused
            ? 'Resume'
            : 'Start 2 min';

        return Card(
          child: ListTile(
            title: const Text('Shared focus timer'),
            subtitle: Text(
              running || paused
                  ? '$status · $minutesText:$secondsText'
                  : status,
            ),
            trailing: widget.isOwner
                ? TextButton(
                    onPressed: _saving ? null : () => _changeTimer(action),
                    child: Text(buttonLabel),
                  )
                : null,
          ),
        );
      },
    );
  }
}
