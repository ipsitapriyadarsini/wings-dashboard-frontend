import '../model/dashboard_scope.dart';

sealed class CafeScoreEvent {}

class GetCafeScore extends CafeScoreEvent {
  /// One of the score's own ranges. Null leaves the range to the API, which
  /// then uses the last completed week.
  final String? dateFilter;

  /// The cities, companies and cafeterias picked in the filter.
  final DashboardScope scope;

  GetCafeScore({this.dateFilter, this.scope = const DashboardScope()});
}
