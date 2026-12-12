import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.user,
    required this.onLogout,
  });

  final UserModel? user;
  final VoidCallback onLogout;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _coursesController = TextEditingController();
  final _availabilityController = TextEditingController();

  bool _allowContact = false;
  bool _loading = true;
  bool _saving = false;
  String? _loadError;

  DocumentReference<Map<String, dynamic>> get _profile {
    return FirebaseFirestore.instance.collection('users').doc(widget.user!.id);
  }

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    if (widget.user == null) {
      setState(() {
        _loading = false;
        _loadError = 'Sign in to view your profile.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _loadError = null;
    });

    try {
      final document = await _profile.get();
      if (!mounted) return;

      final data = document.data();
      final courses = data?['courses'];
      final availability = data?['availability'];

      _coursesController.text =
          courses is List ? courses.whereType<String>().join(', ') : '';
      _availabilityController.text = availability is String ? availability : '';

      setState(() {
        _allowContact = data?['allowContact'] == true;
      });
    } on FirebaseException {
      if (mounted) {
        setState(() {
          _loadError = 'Could not load your profile. Please try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveProfile() async {
    final user = widget.user;
    if (user == null || _loading || _saving || _loadError != null) return;

    final courses = _coursesController.text
        .split(',')
        .map((course) => course.trim())
        .where((course) => course.isNotEmpty)
        .toSet()
        .toList();

    setState(() => _saving = true);

    try {
      await _profile.set({
        'name': user.name,
        'email': user.email,
        'courses': courses,
        'availability': _availabilityController.text.trim(),
        'allowContact': _allowContact,
      }, SetOptions(merge: true));

      if (mounted) _showMessage('Profile saved.');
    } on FirebaseException {
      if (mounted) _showMessage('Could not save your profile. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _coursesController.dispose();
    _availabilityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.user?.name ?? 'Student';
    final email = widget.user?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: const Color(0xFFE8F0FF),
                    child: Text(
                      name.isEmpty ? 'S' : name[0].toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF2563EB),
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(name, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(email),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Study preferences',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_loadError != null) ...[
            Text(_loadError!),
            if (widget.user != null)
              TextButton(
                onPressed: _loadProfile,
                child: const Text('Try again'),
              ),
          ] else ...[
            TextField(
              controller: _coursesController,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Courses',
                hintText: 'CSC 4360, CSC 4520',
                helperText: 'Separate courses with commas.',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _availabilityController,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Study availability',
                hintText: 'Tuesday 2–4 PM',
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Open to study group contact'),
              value: _allowContact,
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _allowContact = value),
            ),
            FilledButton(
              onPressed: _saving ? null : _saveProfile,
              child: Text(_saving ? 'Saving…' : 'Save profile'),
            ),
          ],
          const SizedBox(height: 24),
          Text('Settings', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Reminders'),
                  subtitle: const Text('Manage assignment notifications'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showMessage(
                    'Settings will be available in a future update.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text('Privacy'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showMessage(
                    'Your study preferences are private to your account.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}