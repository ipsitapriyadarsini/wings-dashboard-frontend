import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/navigation/navigation_service.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../base_widget/app_shell.dart';
import '../features/attendance/screens/attendance_screen.dart';
import '../features/checklist/screens/checklist_screen.dart';
import '../features/filters/model/filter_date_range.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/documents/screens/documents_screen.dart';
import '../features/filters/screen/filter_home_screen/filters.dart';
import '../features/filters/screen/filter_home_screen/model/enums.dart';
import '../features/filters/screen/filter_home_screen/model/models.dart';
import '../features/filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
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
  leaderboard,
  filter;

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
      case AppRoutes.filter:
        return '/filter';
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
      case AppRoutes.filter:
        return 'Filters';
    }
  }

  String get pageTitle => this == AppRoutes.dashboard
      ? inject<StringManager>().getText(key: 'welcome_to_wings_dashboard')
      : title;

  /// Whether the page draws its own title row on web, to put its controls on
  /// the same row as the title. The web shell then leaves the title out.
  bool get drawsOwnTitle => this == AppRoutes.scorecards;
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

  /// [navigatorKey] is for the dashboard inside another app, whose own
  /// navigator already holds the shared [NavigationService] key.
  HBRouter({GlobalKey<NavigatorState>? navigatorKey}) {
    router = GoRouter(
      navigatorKey: navigatorKey ?? NavigationService.navigatorKey,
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
          builder: (context, state, child) => AppShell(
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
        //For mobile screens
        GoRoute(
          name: AppRoutes.filter.name,
          path: AppRoutes.filter.fullPath,
          builder: (context, state) {
            final filterData = state.extra as Map<String, dynamic>;
            return Filter(
              filterData: filterData['filtersList'] as List<FilterData>,
              mappingRequiredListType:
                  filterData['mappingRequiredTypes'] as Set<ListType>?,
              originalSelectedFilter:
                  filterData['selectedFilter'] as SelectedFilter,
              initialFilterType: filterData['initialFilterType'] as ListType?,
              onFilterApplyClick: (updated, mapping) {
                Navigator.pop(context, [updated, mapping]);
              },
              onFilterResetClick: () {
                Navigator.pop(context, null);
              },
              screen: filterData['screenName'] as Screen,
              dateRange: filterData['dateRange'] as FilterDateRange,
              bulkOrderSelected:
                  filterData['bulkOrderSelected'] as bool? ?? false,
            );
          },
          redirect: (context, state) {
            if (state.extra == null) {
              return AppRoutes.dashboard.fullPath;
            }
            return null;
          },
        ),
      ],
    );
  }

  void goBack(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    }
  }
}
