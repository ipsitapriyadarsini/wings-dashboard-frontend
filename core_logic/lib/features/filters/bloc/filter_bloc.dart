// ignore_for_file: depend_on_referenced_packages

import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/failure/network_failure.dart';
import 'package:core_flutter/core/network/network_manager.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../url_constants/url_constants.dart';
import '../model/cafeteria_filters_response.dart';
import '../model/date_filter_option.dart';
import 'filter_event.dart';
import 'filter_state.dart';

class FilterBloc extends Bloc<FilterEvent, FilterState> {
  FilterBloc() : super(Loading()) {
    on<FilterEvent>((event, emit) async {
      switch (event) {
        case GetCafeteriaFilters():
          emit(Loading());
          final result = await NetworkManager.getInstance().request(
            URLConstants.wingsDashboardFilters,
            RequestMethod.post,
            data: const <String, dynamic>{},
          );
          // Loaded before folding, as a fold callback cannot await.
          final scoreDates =
              event.scoreDates ? await _fetchScoreDateFilters() : null;
          result.fold(
            (failure) =>
                emit(ErrorState(networkFailure: failure as NetworkFailure)),
            (res) {
              final data = res.response.data;
              final json = data is Map
                  ? data.cast<String, dynamic>()
                  : <String, dynamic>{};
              final response = CafeteriaFiltersResponse.fromJson(json);
              emit(CafeteriaFiltersState(
                filterResponse: scoreDates == null
                    ? response
                    : response.withDateFilters(scoreDates),
              ));
            },
          );
          break;
      }
    });
  }

  /// The score card's date ranges; empty when the request fails, and the
  /// filter then offers no date range.
  Future<DateFilters> _fetchScoreDateFilters() async {
    final result = await NetworkManager.getInstance().request(
      URLConstants.wingsScoreDateFilters,
      RequestMethod.get,
    );
    return result.fold(
      (_) => const DateFilters(),
      (res) {
        final data = res.response.data;
        final body = data is Map ? data['data'] : null;
        return body is Map
            ? DateFilters.fromJson(body.cast<String, dynamic>())
            : const DateFilters();
      },
    );
  }
}
