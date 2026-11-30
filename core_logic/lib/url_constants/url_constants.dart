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

/// Host and token of the scorecards API, which lives on a different host than
/// [ApiConfig.baseUrl].
class ScorecardApiConfig {
  const ScorecardApiConfig._();

  static const String baseUrl = 'https://rest.rc.stagehungerbox.com/';

  // TODO: hard-coded RC/staging access token for development only.
  static const String accessToken = '9rPkG6cOMnGP7L09MllgfRhqjozVaX';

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

  static const String wingsChecklistSummary = 'api/v3/wings/checklist_summary';

  static const String wingsChecklistCompletion =
      'api/v3/wings/checklist_completion';

  static const String wingsChecklistBuckets = 'api/v3/wings/checklist_buckets';

  static const String wingsChecklistBreakdown =
      'api/v3/wings/checklist_breakdown';

  static const String wingsChecklistWorstQuestions =
      'api/v3/wings/checklist_worst_questions';
  static const String wingsRatingSummary = 'api/v3/wings/rating_summary';
  static const String wingsRatingDistribution =
      'api/v3/wings/rating_distribution';
  static const String wingsRatingRankings = 'api/v3/wings/rating_rankings';
  static const String wingsRatingIssues = 'api/v3/wings/rating_issues';

  /// Both are appended to [ScorecardApiConfig.baseUrl].
  static const String wingsCafeScorecards = 'api/v3/wings/cafe_scorecards';
  static const String wingsSmScorecards = 'api/v3/wings/sm_scorecards';
  static const String attendanceSummary = 'api/v3/wings/attendance_summary';
  static const String attendanceBreakdown = 'api/v3/wings/attendance_breakdown';
  static const String documentList = "api/v3/admin_app/list-documents";
}
