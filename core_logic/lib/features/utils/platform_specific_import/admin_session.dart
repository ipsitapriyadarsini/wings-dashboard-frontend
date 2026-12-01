import 'dart:convert';

/// The admin app's login, as saved in the browser's local storage.
///
/// On web, Wings Dashboard is served from the admin domain (under `/wings/`),
/// so it shares local storage with the admin app (the AngularJS app at `/` and
/// hb-admin at `/va/`) and can read the keys those apps save at login.
class AdminSession {
  const AdminSession({
    this.accessToken,
    this.companyId,
    this.userRole,
    this.userName,
  });

  static const AdminSession empty = AdminSession();

  static const String _keyPrefix = 'Hungerbox-admin-';

  /// Token sent as `Authorization: Bearer <token>`.
  final String? accessToken;

  /// Company picked in the admin app: its id, or `All`. Sent as the
  /// `CurrentCompanyId` header.
  final String? companyId;

  /// Sent as the `userrole` header.
  final String? userRole;

  /// The logged-in user's name, shown in the top bar.
  final String? userName;

  /// Builds the session from local storage. [read] returns the stored value
  /// for a key, or null.
  ///
  /// Like hb-admin's TokenInterceptor, `externalToken` wins over `sessionID`.
  factory AdminSession.fromStorage(String? Function(String key) read) {
    final activeCompany = _decode(read('${_keyPrefix}activeCompany'));
    final currentUser = _decode(read('${_keyPrefix}currentUser'));
    return AdminSession(
      userName: _text(currentUser is Map ? currentUser['name'] : null),
      accessToken: _text(_decode(read('${_keyPrefix}externalToken'))) ??
          _text(_decode(read('${_keyPrefix}sessionID'))),
      companyId:
          _text(activeCompany is Map ? activeCompany['id'] : activeCompany),
      userRole: _text(_decode(read('${_keyPrefix}userRole'))),
    );
  }

  /// The admin apps save some values JSON-encoded (`"abc"`) and some raw
  /// (`abc`), so fall back to the raw value when it isn't JSON.
  static Object? _decode(String? raw) {
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return raw;
    }
  }

  static String? _text(Object? value) {
    if (value is! String && value is! num) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
