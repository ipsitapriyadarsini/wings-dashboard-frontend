import 'package:core_flutter/core/singleton/singleton.dart';

import 'wings_permission.dart';
import 'wings_role.dart';

/// What the signed-in user may see and do, from their [role].
class WingsAccess {
  /// Who may do what. A role holds only what is listed for it, so a new role
  /// starts with nothing and a new permission with nobody.
  static const Map<WingsRole, Set<WingsPermission>> _granted = {
    WingsRole.superAdmin: {WingsPermission.filterByCity},
    WingsRole.cityOpsHead: {WingsPermission.filterByCity},
    WingsRole.areaManager: {},
  };

  final WingsRole role;

  const WingsAccess(this.role);

  /// The signed-in user's access. The access check sets it before any page
  /// is built, so a page can always read it.
  static WingsAccess get current => inject<WingsAccess>();

  static set current(WingsAccess access) {
    if (inject.isRegistered<WingsAccess>()) inject.unregister<WingsAccess>();
    inject.registerSingleton<WingsAccess>(access);
  }

  bool allows(WingsPermission permission) =>
      _granted[role]?.contains(permission) ?? false;
}
