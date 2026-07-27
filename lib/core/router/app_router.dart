import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:invigil_app/core/components/app_shell.dart';
import 'package:invigil_app/core/router/app_routes.dart';
import 'package:invigil_app/features/audit/presentation/audit_screen.dart';
import 'package:invigil_app/features/dashboard/presentation/dashboard_screen.dart';
import 'package:invigil_app/features/exam_periods/presentation/exam_periods_screen.dart';
import 'package:invigil_app/features/export/presentation/export_screen.dart';
import 'package:invigil_app/features/invigilators/presentation/invigilator_profile_screen.dart';
import 'package:invigil_app/features/invigilators/presentation/invigilators_screen.dart';
import 'package:invigil_app/features/sessions/presentation/session_detail_screen.dart';
import 'package:invigil_app/features/sessions/presentation/sessions_list_screen.dart';
import 'package:invigil_app/features/settings/presentation/settings_screen.dart';
import 'package:invigil_app/features/sessions/presentation/take_attendance_screen.dart';
import 'package:invigil_app/features/venues/presentation/venues_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          _buildTabRoute(
            path: AppRoutes.home,
            child: const DashboardScreen(),
          ),
          _buildTabRoute(
            path: AppRoutes.takeAttendance,
            child: const TakeAttendanceScreen(),
          ),
          _buildTabRoute(
            path: AppRoutes.sessions,
            child: const SessionsListScreen(),
          ),
          _buildTabRoute(
            path: AppRoutes.invigilators,
            child: const InvigilatorsScreen(),
          ),
          _buildTabRoute(
            path: AppRoutes.settings,
            child: const SettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.periods,
        builder: (context, state) => const ExamPeriodsScreen(),
      ),
      GoRoute(
        path: AppRoutes.venues,
        builder: (context, state) => const VenuesScreen(),
      ),
      _buildFullScreenRoute(
        path: AppRoutes.export,
        child: const ExportScreen(),
      ),
      _buildFullScreenRoute(
        path: AppRoutes.auditLog,
        child: const AuditScreen(),
      ),
      GoRoute(
        path: AppRoutes.sessionDetail,
        builder: (context, state) => SessionDetailScreen(
          sessionId: state.pathParameters['sessionId'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.invigilatorDetail,
        builder: (context, state) => InvigilatorProfileScreen(
          invigilatorId: state.pathParameters['invigilatorId'] ?? '',
        ),
      ),
    ],
  );
});

GoRoute _buildTabRoute({
  required String path,
  required Widget child,
}) {
  return GoRoute(
    path: path,
    pageBuilder: (context, state) => NoTransitionPage<void>(child: child),
  );
}

GoRoute _buildFullScreenRoute({
  required String path,
  required Widget child,
}) {
  return GoRoute(
    path: path,
    builder: (context, state) => child,
  );
}
