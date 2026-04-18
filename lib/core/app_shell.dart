import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'constants/app_colors.dart';
import 'constants/app_strings.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_event.dart';
import '../features/auth/presentation/bloc/auth_state.dart';
import '../features/classroom/presentation/bloc/classroom_bloc.dart';
import '../features/classroom/presentation/bloc/classroom_event.dart';
import '../features/notebook/domain/entities/notebook_entity.dart';

class StudentShell extends StatelessWidget {
  final Widget child;
  const StudentShell({super.key, required this.child});

  int _currentIndex(String location) {
    if (location.startsWith('/student/notebooks')) return 0;
    if (location.startsWith('/student/home')) return 1;
    if (location.startsWith('/student/classrooms')) return 2;
    if (location.startsWith('/student/templates')) return 3;
    if (location.startsWith('/student/submissions')) return 4;
    return 5;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    return Scaffold(
      appBar: AppBar(
        title: const Text('MedClass LMS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, size: 28, color: AppColors.kmuGreen),
            onPressed: () => _showJoinDialog(context),
            tooltip: 'Join Class',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF30363D))),
        ),
        child: NavigationBar(
          backgroundColor: AppColors.bgSurface,
          selectedIndex: _currentIndex(location),
          indicatorColor: AppColors.kmuGreen.withOpacity(0.15),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (idx) {
            switch (idx) {
              case 0: context.go('/student/notebooks'); break;
              case 1: context.go('/student/home'); break;
              case 2: context.go('/student/classrooms'); break;
              case 3: context.go('/student/templates'); break;
              case 4: context.go('/student/submissions'); break;
              case 5: context.go('/student/profile'); break;
            }
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.book_outlined),
              selectedIcon: Icon(Icons.book, color: AppColors.kmuGreen),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard, color: AppColors.kmuGreen),
              label: 'Portal',
            ),
            const NavigationDestination(
              icon: Icon(Icons.school_outlined),
              selectedIcon: Icon(Icons.school, color: AppColors.kmuGreen),
              label: 'Classes',
            ),
            const NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view, color: AppColors.kmuGreen),
              label: 'Templates',
            ),
            const NavigationDestination(
              icon: Icon(Icons.upload_outlined),
              selectedIcon: Icon(Icons.upload, color: AppColors.kmuGreen),
              label: 'Submit',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: AppColors.kmuGreen),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  void _showJoinDialog(BuildContext context) {
    final codeCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Join Classroom', style: TextStyle(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter the 6-character code provided by your teacher.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 16),
            TextField(
              controller: codeCtrl,
              style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, letterSpacing: 2),
              textAlign: TextAlign.center,
              maxLength: 6,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(hintText: 'CODE', counterText: ''),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final code = codeCtrl.text.trim().toUpperCase();
              if (code.length != 6) return;
              final authState = context.read<AuthBloc>().state;
              if (authState is AuthAuthenticated) {
                context.read<ClassroomBloc>().add(JoinClassroom(joinCode: code, studentId: authState.user.id));
              }
              Navigator.pop(ctx);
            },
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }
}


class TeacherShell extends StatelessWidget {
  final Widget child;
  const TeacherShell({super.key, required this.child});

  int _currentIndex(String location) {
    if (location.startsWith('/teacher/classrooms')) return 1;
    if (location.startsWith('/teacher/submissions')) return 2;
    if (location.startsWith('/teacher/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('KMU Practicals', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Text('Faculty Portal', style: TextStyle(fontSize: 11, color: AppColors.kmuGold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, size: 28, color: AppColors.kmuGreen),
            onPressed: () => _showTeacherCreateMenu(context),
            tooltip: 'Create',
          ),
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () {
              context.read<AuthBloc>().add(const AuthSignOutRequested());
            },
            tooltip: 'Sign Out',
          ),
        ],
      ),
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF30363D))),
        ),
        child: NavigationBar(
          backgroundColor: AppColors.bgSurface,
          selectedIndex: _currentIndex(location),
          indicatorColor: AppColors.kmuGreen.withOpacity(0.15),
          onDestinationSelected: (idx) {
            switch (idx) {
              case 0: context.go('/teacher/dashboard'); break;
              case 1: context.go('/teacher/classrooms'); break;
              case 2: context.go('/teacher/submissions'); break;
              case 3: context.go('/teacher/profile'); break;
            }
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard, color: AppColors.kmuGreen),
              label: 'Dashboard',
            ),
            const NavigationDestination(
              icon: Icon(Icons.school_outlined),
              selectedIcon: Icon(Icons.school, color: AppColors.kmuGreen),
              label: 'Classes',
            ),
            const NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment, color: AppColors.kmuGreen),
              label: 'Submissions',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: AppColors.kmuGreen),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  void _showTeacherCreateMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Teacher Actions', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            _actionTile(context, Icons.school_rounded, 'Create Classroom', 'Start a new class and get a join code', () {
              Navigator.pop(ctx);
              _showCreateClassroomDialog(context);
            }),
            const SizedBox(height: 12),
            _actionTile(context, Icons.add_task_rounded, 'Create Assignment', 'Post a new practical for your students', () {
              Navigator.pop(ctx);
              context.go('/teacher/classrooms');
            }),
          ],
        ),
      ),
    );
  }

  Widget _actionTile(BuildContext context, IconData icon, String title, String sub, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.kmuGreen.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppColors.kmuGreen)),
      title: Text(title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      subtitle: Text(sub, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 14),
    );
  }

  void _showCreateClassroomDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    NotebookSubject selectedSubject = NotebookSubject.anatomy;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppColors.bgCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Create Classroom', style: TextStyle(color: AppColors.textPrimary)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Class Name (e.g. Physiology Lab A)')),
              const SizedBox(height: 16),
              const Align(alignment: Alignment.centerLeft, child: Text('Subject', style: TextStyle(color: AppColors.textSecondary, fontSize: 12))),
              const SizedBox(height: 8),
              DropdownButton<NotebookSubject>(
                value: selectedSubject,
                dropdownColor: AppColors.bgCard,
                isExpanded: true,
                items: NotebookSubject.values.map((s) => DropdownMenuItem(value: s, child: Text(s.toString().split('.').last.toUpperCase(), style: const TextStyle(color: AppColors.textPrimary)))).toList(),
                onChanged: (val) => setState(() => selectedSubject = val!),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                final authState = context.read<AuthBloc>().state;
                if (authState is AuthAuthenticated) {
                  context.read<ClassroomBloc>().add(CreateClassroom(
                    name: nameCtrl.text.trim(),
                    subject: selectedSubject,
                    teacherId: authState.user.id,
                    teacherName: authState.user.name,
                  ));
                }
                Navigator.pop(ctx);
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}
