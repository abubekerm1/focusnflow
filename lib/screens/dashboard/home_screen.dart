// Main app shell: holds the five bottom-navigation tabs.
import 'package:flutter/material.dart';

import '../../services/assignment_service.dart';
import '../../services/auth_service.dart';
import '../../services/group_service.dart';
import '../../services/resource_service.dart';
import '../assignments/assignments_screen.dart';
import '../auth/login_screen.dart';
import '../groups/groups_screen.dart';
import '../profile/profile_screen.dart';
import '../resources/resources_screen.dart';
import 'dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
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
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _signOut() async {
    await widget.authService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(
          authService: widget.authService,
          assignmentService: widget.assignmentService,
          groupService: widget.groupService,
          resourceService: widget.resourceService,
        ),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        user: widget.authService.currentUser,
        assignmentService: widget.assignmentService,
        groupService: widget.groupService,
        onAssignmentsTap: () => setState(() => _selectedIndex = 1),
      ),
      AssignmentsScreen(assignmentService: widget.assignmentService),
      GroupsScreen(groupService: widget.groupService),
      ResourcesScreen(resourceService: widget.resourceService),
      ProfileScreen(
        user: widget.authService.currentUser,
        onLogout: _signOut,
      ),
    ];
    const destinations = [
      NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), label: 'Home'),
      NavigationDestination(icon: Icon(Icons.assignment_outlined), label: 'Tasks'),
      NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'Groups'),
      NavigationDestination(icon: Icon(Icons.folder_outlined), label: 'Resources'),
      NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
    ];

    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _selectedIndex, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        destinations: destinations,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
