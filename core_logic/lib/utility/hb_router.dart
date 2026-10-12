import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/navigation/navigation_service.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../base_widget/base_layout_web.dart';
import '../features/attendance/screens/attendance_screen.dart';
import '../features/checklist/screens/checklist_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/documents/screens/documents_screen.dart';
import '../features/leaderboard/screens/leaderboard_screen.dart';
import '../features/rating/screens/rating_screen.dart';
import '../features/scorecards/screens/scorecards_screen.dart';

abstract class RouteBase {
  String get name;
  String get fullPath;
}

enum AppRoutes implements RouteBase {
  dashboard,
  scorecards,
  attendance,
  checklist,
  rating,
  documents,
  leaderboard;

  @override
  String get name => toString();

  @override
  String get fullPath {
    switch (this) {
      case AppRoutes.dashboard:
        return '/';
      case AppRoutes.scorecards:
        return '/scorecards';
      case AppRoutes.attendance:
        return '/attendance';
      case AppRoutes.checklist:
        return '/checklist';
      case AppRoutes.rating:
        return '/rating';
      case AppRoutes.documents:
        return '/documents';
      case AppRoutes.leaderboard:
        return '/leaderboard';
    }
  }

  String get title {
    switch (this) {
      case AppRoutes.dashboard:
        return 'Dashboard';
      case AppRoutes.scorecards:
        return 'Scorecards';
      case AppRoutes.attendance:
        return 'Attendance';
      case AppRoutes.checklist:
        return 'Checklist';
      case AppRoutes.rating:
        return 'Rating';
      case AppRoutes.documents:
        return 'Documents';
      case AppRoutes.leaderboard:
        return 'Leaderboard';
    }
  }

  String get pageTitle => this == AppRoutes.dashboard
      ? inject<StringManager>().getText(key: 'welcome_to_wings_dashboard')
      : title;
}

class HBRouter {
  late final GoRouter router;

  CustomTransitionPage _page(GoRouterState state, Widget child) {
    return CustomTransitionPage(
      key: state.pageKey,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          child,
    );
  }

  HBRouter() {
    router = GoRouter(
      navigatorKey: NavigationService.navigatorKey,
      debugLogDiagnostics: true,
      initialLocation: AppRoutes.dashboard.fullPath,
      errorBuilder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Text('Page not found: ${state.matchedLocation}'),
        ),
      ),
      routes: [
        ShellRoute(
          builder: (context, state, child) => BaseLayoutWeb(
            location: state.uri.path,
            child: child,
          ),
          routes: [
            GoRoute(
              name: AppRoutes.dashboard.name,
              path: AppRoutes.dashboard.fullPath,
              pageBuilder: (context, state) =>
                  _page(state, const DashboardScreen()),
            ),
            GoRoute(
              name: AppRoutes.scorecards.name,
              path: AppRoutes.scorecards.fullPath,
              pageBuilder: (context, state) =>
                  _page(state, const ScorecardsScreen()),
            ),
            GoRoute(
              name: AppRoutes.attendance.name,
              path: AppRoutes.attendance.fullPath,
              pageBuilder: (context, state) =>
                  _page(state, const AttendanceScreen()),
            ),
            GoRoute(
              name: AppRoutes.checklist.name,
              path: AppRoutes.checklist.fullPath,
              pageBuilder: (context, state) =>
                  _page(state, const ChecklistScreen()),
            ),
            GoRoute(
              name: AppRoutes.rating.name,
              path: AppRoutes.rating.fullPath,
              pageBuilder: (context, state) =>
                  _page(state, const RatingScreen()),
            ),
            GoRoute(
              name: AppRoutes.documents.name,
              path: AppRoutes.documents.fullPath,
              pageBuilder: (context, state) =>
                  _page(state, const DocumentsScreen()),
            ),
            GoRoute(
              name: AppRoutes.leaderboard.name,
              path: AppRoutes.leaderboard.fullPath,
              pageBuilder: (context, state) =>
                  _page(state, const LeaderboardScreen()),
            ),
          ],
        ),
      ],
    );
  }
}
