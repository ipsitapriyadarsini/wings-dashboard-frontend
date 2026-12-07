import '../model/wings_access.dart';

/// Why a signed-in user is kept out of the dashboard.
enum AccessDeniedReason {
  /// The user holds none of the dashboard roles.
  noRole,

  /// The user holds a role, but no cafeteria is mapped to them.
  nothingMapped,
}

/// Where the check of the signed-in user's access stands.
sealed class AccessState {
  const AccessState();
}

class AccessChecking extends AccessState {
  const AccessChecking();
}

class AccessGranted extends AccessState {
  final WingsAccess access;

  const AccessGranted(this.access);
}

class AccessDenied extends AccessState {
  final AccessDeniedReason reason;

  const AccessDenied(this.reason);
}

/// The check itself did not go through, so the user's access is not known.
class AccessCheckFailed extends AccessState {
  const AccessCheckFailed();
}
