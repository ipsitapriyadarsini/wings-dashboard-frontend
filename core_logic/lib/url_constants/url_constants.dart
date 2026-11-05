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
  static const String documentList = "api/v3/admin_app/list-documents";
}
