import 'package:core_flutter/core/network/failure/failure.dart';

import '../model/operations_summary.dart';

sealed class MetricsTilesState {}

class MetricsTilesLoading extends MetricsTilesState {}

class MetricsTilesError extends MetricsTilesState {
  final Failure failure;
  MetricsTilesError({required this.failure});
}

class MetricsTilesLoaded extends MetricsTilesState {
  final OperationsSummary summary;
  MetricsTilesLoaded({required this.summary});
}
