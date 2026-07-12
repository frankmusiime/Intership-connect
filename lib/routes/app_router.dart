import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/signup_screen.dart';
import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/onboarding/presentation/role_select_screen.dart';
import '../features/student/presentation/student_home_shell.dart';
import '../features/student/presentation/student_dashboard.dart';
import '../features/startup/presentation/startup_home_shell.dart';
import '../features/startup/presentation/startup_dashboard.dart';
import '../features/startup/presentation/startup_internships_screen.dart';
import '../features/startup/presentation/startup_edit_internship_screen.dart';
import '../features/admin/presentation/admin_home_shell.dart';
import '../features/admin/presentation/admin_dashboard.dart';
import '../features/admin/presentation/admin_startups_screen.dart';
import '../features/internships/presentation/internship_detail_screen.dart';
import '../features/internships/presentation/post_internship_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/applications/presentation/applications_screen.dart';
import '../features/applications/presentation/applicants_screen.dart';
import '../features/chat/presentation/chat_list_screen.dart';
import '../features/chat/presentation/chat_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/bookmarks/presentation/bookmarks_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/profile/presentation/edit_profile_screen.dart';
import '../features/startup/presentation/startup_register_screen.dart';
import '../features/startup/presentation/verification_screen.dart';
import '../features/auth/auth_controller.dart';
import '../models/user_role.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshNotifier(ref),
    redirect: (ctx, state) {
      final loc = state.matchedLocation;
      final user = auth.value;
      final loggedIn = user != null;

      debugPrint(
          'Router redirect: location=$loc, isLoading=${auth.isLoading}, loggedIn=$loggedIn, user=$user');

      if (loc == '/splash') {
        if (auth.isLoading) {
          debugPrint('Router: Still loading auth state');
          return null;
        }
        if (!loggedIn) {
          debugPrint(
              'Router: No user logged in, redirecting to role selection');
          return '/role';
        }
        debugPrint(
            'Router: User logged in as ${user.role}, redirecting accordingly');
        switch (user.role) {
          case UserRole.student:
            return '/student';
          case UserRole.founder:
            return '/startup';
          case UserRole.admin:
            return '/admin';
        }
      }

      final atAuth = loc.startsWith('/login') ||
          loc.startsWith('/signup') ||
          loc.startsWith('/forgot') ||
          loc.startsWith('/role');
      if (!loggedIn && !atAuth) {
        debugPrint(
            'Router: Not logged in and not at auth page, redirecting to login');
        return '/login';
      }
      if (loggedIn && atAuth) {
        debugPrint(
            'Router: Logged in but at auth page, redirecting to dashboard');
        switch (user.role) {
          case UserRole.student:
            return '/student';
          case UserRole.founder:
            return '/startup';
          case UserRole.admin:
            return '/admin';
        }
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const _Splash()),
      GoRoute(path: '/role', builder: (_, __) => const RoleSelectScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(
          path: '/signup',
          builder: (_, s) => SignupScreen(
              role: UserRole.fromString(s.uri.queryParameters['role']))),
      GoRoute(
          path: '/forgot', builder: (_, __) => const ForgotPasswordScreen()),

      // Student
      ShellRoute(
        builder: (ctx, st, child) => StudentHomeShell(child: child),
        routes: [
          GoRoute(
              path: '/student', builder: (_, __) => const StudentDashboard()),
          GoRoute(
              path: '/student/search',
              builder: (_, __) => const SearchScreen()),
          GoRoute(
              path: '/student/applications',
              builder: (_, __) => const ApplicationsScreen()),
          GoRoute(
              path: '/student/bookmarks',
              builder: (_, __) => const BookmarksScreen()),
          GoRoute(
              path: '/student/profile',
              builder: (_, __) => const ProfileScreen()),
        ],
      ),

      // Founder
      ShellRoute(
        builder: (ctx, st, child) => StartupHomeShell(child: child),
        routes: [
          GoRoute(
              path: '/startup', builder: (_, __) => const StartupDashboard()),
          GoRoute(
              path: '/startup/internships',
              builder: (_, __) => const StartupInternshipsScreen()),
          GoRoute(
              path: '/startup/internships/:id/edit',
              builder: (_, s) => StartupEditInternshipScreen(
                  internshipId: s.pathParameters['id']!)),
          GoRoute(
              path: '/startup/post',
              builder: (_, __) => const PostInternshipScreen()),
          GoRoute(
              path: '/startup/applicants',
              builder: (_, s) =>
                  ApplicantsScreen(internshipId: s.uri.queryParameters['id'])),
          GoRoute(
              path: '/startup/profile',
              builder: (_, __) => const ProfileScreen()),
        ],
      ),

      // Admin
      ShellRoute(
        builder: (ctx, st, child) => AdminHomeShell(child: child),
        routes: [
          GoRoute(path: '/admin', builder: (_, __) => const AdminDashboard()),
          GoRoute(
              path: '/admin/startups',
              builder: (_, __) => const AdminStartupsScreen()),
          GoRoute(
              path: '/admin/profile',
              builder: (_, __) => const ProfileScreen()),
        ],
      ),

      // Shared
      GoRoute(
          path: '/internship/:id',
          builder: (_, s) =>
              InternshipDetailScreen(id: s.pathParameters['id']!)),
      GoRoute(path: '/chats', builder: (_, __) => const ChatListScreen()),
      GoRoute(
          path: '/chat/:id',
          builder: (_, s) => ChatScreen(
              chatId: s.pathParameters['id']!,
              otherName: s.uri.queryParameters['name'] ?? '')),
      GoRoute(
          path: '/notifications',
          builder: (_, __) => const NotificationsScreen()),
      GoRoute(
          path: '/profile/edit', builder: (_, __) => const EditProfileScreen()),
      GoRoute(
          path: '/startup/register',
          builder: (_, __) => const StartupRegisterScreen()),
      GoRoute(
          path: '/startup/verify/:id',
          builder: (_, s) =>
              VerificationScreen(startupId: s.pathParameters['id']!)),
    ],
  );
});

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
}

class GoRouterRefreshNotifier extends ChangeNotifier {
  GoRouterRefreshNotifier(Ref ref) {
    ref.listen(authControllerProvider, (_, __) => notifyListeners());
  }
}
