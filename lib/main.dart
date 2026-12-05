// Application entry point and shared mock services for FocusNFlow.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth/splash_screen.dart';
import 'services/assignment_service.dart';
import 'services/auth_service.dart';
import 'services/group_service.dart';
import 'services/resource_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const FocusNFlowApp());
}

class FocusNFlowApp extends StatefulWidget {
  const FocusNFlowApp({super.key});

  @override
  State<FocusNFlowApp> createState() => _FocusNFlowAppState();
}

class _FocusNFlowAppState extends State<FocusNFlowApp> {
  // Keep service instances alive so mock changes persist while navigating.
  final AuthService _authService = AuthService();
  final AssignmentService _assignmentService = AssignmentService();
  final GroupService _groupService = GroupService();
  final ResourceService _resourceService = ResourceService();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FocusNFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: SplashScreen(
        authService: _authService,
        assignmentService: _assignmentService,
        groupService: _groupService,
        resourceService: _resourceService,
      ),
    );
  }
}