/// The roles that may use the dashboard, under the names the backend gives
/// them. The backend picks the widest one a user holds.
enum WingsRole {
  /// Sees every cafeteria.
  superAdmin('super-admin'),

  /// Sees the cafeterias of the cities mapped to them.
  cityOpsHead('city-ops-head'),

  /// Sees the cafeterias mapped to them.
  areaManager('area-manager');

  const WingsRole(this.apiValue);

  /// The role's name in the filters API.
  final String apiValue;

  /// The role [value] names, or null when it names none of them: the user
  /// then has no dashboard role.
  static WingsRole? fromApi(Object? value) {
    for (final role in values) {
      if (role.apiValue == value) return role;
    }
    return null;
  }
}
