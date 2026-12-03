import '../../filters/model/date_filter_params.dart';

sealed class MetricsTilesEvent {}

class GetMetricsTiles extends MetricsTilesEvent {
  /// The top-bar date range. Without one the API uses its default, yesterday.
  final DateFilterParams date;

  GetMetricsTiles({required this.date});
}
