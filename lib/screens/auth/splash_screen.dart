// Brief startup screen that routes according to the mock auth state.
import 'package:flutter/material.dart';

import '../../services/assignment_service.dart';
import '../../services/auth_service.dart';
import '../../services/group_service.dart';
import '../../services/resource_service.dart';
import '../dashboard/home_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.authService,
    required this.assignmentService,
    required this.groupService,
    required this.resourceService,
  });

  final AuthService authService;
  final AssignmentService assignmentService;
  final GroupService groupService;
  final ResourceService resourceService;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _openNextScreen();
  }

  Future<void> _openNextScreen() async {
    // TODO: Listen to Firebase Auth state instead of checking the mock user.
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    final user = widget.authService.currentUser;
    final screen = user == null
        ? LoginScreen(
            authService: widget.authService,
            assignmentService: widget.assignmentService,
            groupService: widget.groupService,
            resourceService: widget.resourceService,
          )
        : HomeScreen(
            authService: widget.authService,
            assignmentService: widget.assignmentService,
            groupService: widget.groupService,
            resourceService: widget.resourceService,
          );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, size: 56, color: Color(0xFF2563EB)),
            SizedBox(height: 12),
            Text(
              'FocusNFlow',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
