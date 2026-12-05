import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth/splash_screen.dart';
import 'services/assignment_service.dart';
import 'services/auth_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/group_service.dart';
import 'services/resource_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final authService = FirebaseAuthService();
  await authService.restoreSession();

  runApp(FocusNFlowApp(authService: authService));
}

class FocusNFlowApp extends StatefulWidget {
  const FocusNFlowApp({super.key, this.authService});

  final AuthService? authService;

  @override
  State<FocusNFlowApp> createState() => _FocusNFlowAppState();
}

class _FocusNFlowAppState extends State<FocusNFlowApp> {
  late final AuthService _authService = widget.authService ?? AuthService();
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