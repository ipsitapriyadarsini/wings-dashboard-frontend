import '../../filters/model/date_filter_params.dart';
import '../model/dashboard_scope.dart';

sealed class MetricsTilesEvent {}

class GetMetricsTiles extends MetricsTilesEvent {
  /// The top-bar date range. Without one the API uses its default, yesterday.
  final DateFilterParams date;

  /// The cities, companies and cafeterias picked in the filter.
  final DashboardScope scope;

  GetMetricsTiles({required this.date, this.scope = const DashboardScope()});
}
