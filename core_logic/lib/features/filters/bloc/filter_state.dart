import 'package:core_flutter/core/network/failure/network_failure.dart';

import '../model/cafeteria_filters_response.dart';

sealed class FilterState {}

class Loading extends FilterState {}

class ErrorState extends FilterState {
  final NetworkFailure networkFailure;
  ErrorState({required this.networkFailure});
}

class CafeteriaFiltersState extends FilterState {
  final CafeteriaFiltersResponse filterResponse;
  CafeteriaFiltersState({required this.filterResponse});
}
