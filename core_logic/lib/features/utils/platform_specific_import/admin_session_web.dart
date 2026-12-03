// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

import 'admin_session.dart';

AdminSession readAdminSession() =>
    AdminSession.fromStorage((key) => html.window.localStorage[key]);

/// The page's own domain, e.g. `https://admin.rc.stagehungerbox.com/`.
String currentHostBaseUrl() => '${html.window.location.origin}/';

/// Sends the user to the admin app on the same domain, which shows its login
/// page when nobody is logged in. Returns true when the page is navigating
/// away.
///
/// Skipped when this app is itself served at the domain root (local runs),
/// where going to `/` would just reload it in a loop.
bool redirectToAdminLogin() {
  final baseHref =
      html.document.querySelector('base')?.getAttribute('href') ?? '/';
  if (baseHref == '/') return false;
  html.window.location.href = currentHostBaseUrl();
  return true;
}
