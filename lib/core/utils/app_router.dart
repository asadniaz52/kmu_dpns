import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/profile_screen.dart';

import '../../features/notebook/presentation/screens/student_home_screen.dart';
import '../../features/notebook/presentation/screens/notebook_list_screen.dart';
import '../../features/notebook/presentation/screens/new_notebook_screen.dart';
import '../../features/notebook/presentation/screens/notebook_editor_screen.dart';

import '../../features/templates/presentation/screens/templates_screen.dart';
import '../../features/submission/presentation/screens/submissions_screen.dart';

import '../../features/dashboard/presentation/screens/teacher_dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/teacher_submissions_screen.dart';

// Classroom screens
import '../../features/classroom/presentation/screens/teacher_classrooms_screen.dart';
import '../../features/classroom/presentation/screens/classroom_detail_screen.dart';
import '../../features/classroom/presentation/screens/assignment_submissions_screen.dart';
import '../../features/classroom/presentation/screens/student_classrooms_screen.dart';
import '../../features/classroom/presentation/screens/student_classroom_detail_screen.dart';

import '../app_shell.dart';

class AppRouter {
  static GoRouter createRouter(AuthBloc authBloc) {
    return GoRouter(
      initialLocation: '/login',
      redirect: (context, state) {
        final authState = authBloc.state;
        final isLoginOrRegister =
            state.matchedLocation == '/login' || state.matchedLocation == '/register';

        if (authState is AuthAuthenticated) {
          if (isLoginOrRegister) {
            return authState.user.isTeacher
                ? '/teacher/dashboard'
                : '/student/home';
          }
        } else if (authState is AuthUnauthenticated || authState is AuthInitial) {
          if (!isLoginOrRegister) return '/login';
        }
        return null;
      },
      refreshListenable: _AuthStateNotifier(authBloc),
      routes: [
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          name: 'register',
          builder: (context, state) => const RegisterScreen(),
        ),
        // Un-shelled routes
        GoRoute(
          path: '/student/notebooks/new',
          name: 'new-notebook',
          builder: (context, state) => const NewNotebookScreen(),
        ),
        GoRoute(
          path: '/student/notebooks/editor',
          name: 'notebook-editor',
          builder: (context, state) => const NotebookEditorScreen(),
        ),
        // Student classroom detail (un-shelled for nested nav)
        GoRoute(
          path: '/student/classrooms/:classroomId',
          name: 'student-classroom-detail',
          builder: (context, state) => StudentClassroomDetailScreen(
            classroomId: state.pathParameters['classroomId']!,
          ),
        ),
        // Teacher classroom detail (un-shelled)
        GoRoute(
          path: '/teacher/classrooms/:classroomId',
          name: 'teacher-classroom-detail',
          builder: (context, state) => ClassroomDetailScreen(
            classroomId: state.pathParameters['classroomId']!,
          ),
        ),
        // Teacher assignment submissions (un-shelled)
        GoRoute(
          path: '/teacher/classrooms/:classroomId/assignments/:assignmentId',
          name: 'assignment-submissions',
          builder: (context, state) => AssignmentSubmissionsScreen(
            assignmentId: state.pathParameters['assignmentId']!,
          ),
        ),
        // Student shell
        ShellRoute(
          builder: (context, state, child) => StudentShell(child: child),
          routes: [
            GoRoute(
              path: '/student/home',
              name: 'student-home',
              builder: (context, state) => const StudentHomeScreen(),
            ),
            GoRoute(
              path: '/student/notebooks',
              name: 'student-notebooks',
              builder: (context, state) => const NotebookListScreen(),
            ),
            GoRoute(
              path: '/student/classrooms',
              name: 'student-classrooms',
              builder: (context, state) => const StudentClassroomsScreen(),
            ),
            GoRoute(
              path: '/student/templates',
              name: 'student-templates',
              builder: (context, state) => const TemplatesScreen(),
            ),
            GoRoute(
              path: '/student/submissions',
              name: 'student-submissions',
              builder: (context, state) => const SubmissionsScreen(),
            ),
            GoRoute(
              path: '/student/profile',
              name: 'student-profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
        // Teacher shell
        ShellRoute(
          builder: (context, state, child) => TeacherShell(child: child),
          routes: [
            GoRoute(
              path: '/teacher/dashboard',
              name: 'teacher-dashboard',
              builder: (context, state) => const TeacherDashboardScreen(),
            ),
            GoRoute(
              path: '/teacher/classrooms',
              name: 'teacher-classrooms',
              builder: (context, state) => const TeacherClassroomsScreen(),
            ),
            GoRoute(
              path: '/teacher/submissions',
              name: 'teacher-submissions',
              builder: (context, state) => const TeacherSubmissionsScreen(),
            ),
            GoRoute(
              path: '/teacher/profile',
              name: 'teacher-profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    );
  }
}

class _AuthStateNotifier extends ChangeNotifier {
  final AuthBloc authBloc;

  _AuthStateNotifier(this.authBloc) {
    authBloc.stream.listen((_) => notifyListeners());
  }
}
