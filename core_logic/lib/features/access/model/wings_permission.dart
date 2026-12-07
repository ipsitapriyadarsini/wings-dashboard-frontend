/// What a role may see or do on top of the pages every dashboard role gets.
///
/// One value per rule; who holds it is listed in `WingsAccess`. Screens ask
/// for a permission and never look at the role, so a rule changes in one
/// place.
enum WingsPermission {
  /// Filter the pages by city. An area manager filters by company and
  /// cafeteria only (PRD 5, "Role Level").
  filterByCity,
}
