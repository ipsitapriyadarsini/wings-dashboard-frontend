import 'admin_session.dart';

// The native module has no admin web login to read and no page domain.

AdminSession readAdminSession() => AdminSession.empty;

String currentHostBaseUrl() => '';

bool redirectToAdminLogin() => false;
