// ignore_for_file: depend_on_referenced_packages

import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/failure/network_failure.dart';
import 'package:core_flutter/core/network/network_manager.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../url_constants/url_constants.dart';
import '../model/cafeteria_filters_response.dart';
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
          result.fold(
            (failure) =>
                emit(ErrorState(networkFailure: failure as NetworkFailure)),
            (res) {
              final data = res.response.data;
              final json = data is Map
                  ? data.cast<String, dynamic>()
                  : <String, dynamic>{};
              emit(CafeteriaFiltersState(
                filterResponse: CafeteriaFiltersResponse.fromJson(json),
              ));
            },
          );
          break;
      }
    });
  }
}
