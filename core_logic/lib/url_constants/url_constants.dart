/// Single source of truth for the API host and auth.
///
/// Every API caller reads [ApiConfig.baseUrl] and [ApiConfig.headers] (or
/// passes [ApiConfig.headers] per request) so the access token is defined in
/// exactly one place.
class ApiConfig {
  const ApiConfig._();

  static const String baseUrl = 'https://admin.rc.stagehungerbox.com/';

  // TODO: hard-coded RC/staging access token for development only.
  // Replace with the real auth flow (token issued at login) before production.
  static const String accessToken = 'woU9jk36VSjc8Cf7Ks14rI8jFfNY9P';

  static Map<String, dynamic> get headers => {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      };
}

/// API endpoint paths (appended to [ApiConfig.baseUrl]). No leading slash.
class URLConstants {
  const URLConstants._();

  static const String wingsDashboardFilters =
      'api/v3/wings/wings_dashboard_filters';

  static const String wingsCafeScore = 'api/v3/wings/cafe_score';

  static const String wingsInsights = 'api/v3/wings/insights';

  static const String attendanceSummary = 'api/v3/wings/attendance_summary';
  static const String attendanceBreakdown = 'api/v3/wings/attendance_breakdown';

  static const String leaderboard = 'api/v3/wings/sm_leaderboard';
}
