import 'package:flutter/foundation.dart';

import '../features/utils/platform_specific_import/platform_admin_session.dart';

/// Single source of truth for the API host and auth, set once at start-up by
/// [ApiConfig.init].
///
/// Release web builds are served from the admin domain at `/wings/`, so they
/// call the API on that same domain (CloudFront sends `/api/*` to the backend)
/// with the admin app's login and headers, read from local storage.
///
/// Local (debug) runs have no admin login, so they call RC and need a token:
///
///     flutter run -d chrome --dart-define=WINGS_DEV_ACCESS_TOKEN=<RC token>
///
/// Optional: `WINGS_API_BASE_URL` to call another host, and
/// `WINGS_DEV_SCORECARD_ACCESS_TOKEN` if the scorecards API needs its own
/// token. Dev tokens are ignored in release builds. Never commit tokens.
class ApiConfig {
  const ApiConfig._();

  /// Used by debug runs and the native module, which have no admin domain.
  static const String _rcBaseUrl = 'https://admin.rc.stagehungerbox.com/';

  static const String _baseUrlOverride =
      String.fromEnvironment('WINGS_API_BASE_URL');
  static const String _devAccessToken =
      String.fromEnvironment('WINGS_DEV_ACCESS_TOKEN');

  static String _baseUrl = _rcBaseUrl;
  static String? _accessToken;
  static Map<String, dynamic> _headers = const {};

  static String get baseUrl => _baseUrl;
  static String? get accessToken => _accessToken;
  static Map<String, dynamic> get headers => _headers;

  /// [hostBaseUrl] is the page's own domain, or empty off the web.
  static void init({
    required AdminSession session,
    required String hostBaseUrl,
  }) {
    _baseUrl = _pickBaseUrl(hostBaseUrl);
    _accessToken = session.accessToken ?? _devOnly(_devAccessToken);

    // Same headers hb-admin's TokenInterceptor sends on /api calls.
    _headers = {
      if (_accessToken != null) 'Authorization': 'Bearer $_accessToken',
      'Content-Type': 'application/json',
      'X-Origin': 'admin',
      if (session.companyId != null) 'CurrentCompanyId': session.companyId,
      if (session.userRole != null) 'userrole': session.userRole,
    };
  }

  static String _pickBaseUrl(String hostBaseUrl) {
    if (_baseUrlOverride.isNotEmpty) {
      return _baseUrlOverride.endsWith('/')
          ? _baseUrlOverride
          : '$_baseUrlOverride/';
    }
    if (kReleaseMode && hostBaseUrl.isNotEmpty) return hostBaseUrl;
    return _rcBaseUrl;
  }

  static String? _devOnly(String token) =>
      !kReleaseMode && token.isNotEmpty ? token : null;
}

/// The scorecards API, which lives on a different host than
/// [ApiConfig.baseUrl]. It is called with the admin login token.
///
/// TODO(backend): confirm this API accepts the admin login token and allows
/// calls from the admin domains (CORS). Set the host per environment with
/// `--dart-define=WINGS_SCORECARD_API_BASE_URL=...`.
class ScorecardApiConfig {
  const ScorecardApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'WINGS_SCORECARD_API_BASE_URL',
    defaultValue: 'https://rest.rc.stagehungerbox.com/',
  );

  static const String _devAccessToken =
      String.fromEnvironment('WINGS_DEV_SCORECARD_ACCESS_TOKEN');

  static Map<String, dynamic> get headers {
    final token = ApiConfig._devOnly(_devAccessToken) ?? ApiConfig.accessToken;
    return {
      if (token != null) 'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }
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
