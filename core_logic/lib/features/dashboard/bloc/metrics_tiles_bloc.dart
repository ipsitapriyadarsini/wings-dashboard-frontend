// ignore_for_file: depend_on_referenced_packages

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/network_manager.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../url_constants/url_constants.dart';
import '../model/operations_summary.dart';
import 'metrics_tiles_event.dart';
import 'metrics_tiles_state.dart';

/// The `wings/metrics_tiles` API: the dashboard's rating, attendance and
/// checklist tiles.
class MetricsTilesBloc extends Bloc<MetricsTilesEvent, MetricsTilesState> {
  MetricsTilesBloc() : super(MetricsTilesLoading()) {
    // restartable: a newer filter selection cancels the in-flight request.
    on<GetMetricsTiles>(_onGetMetricsTiles, transformer: restartable());
  }

  Future<void> _onGetMetricsTiles(
    GetMetricsTiles event,
    Emitter<MetricsTilesState> emit,
  ) async {
    emit(MetricsTilesLoading());
    final result = await NetworkManager.getInstance().request(
      URLConstants.wingsMetricsTiles,
      RequestMethod.post,
      data: {...event.date.toJson(), ...event.scope.toJson()},
    );
    result.fold(
      (failure) => emit(MetricsTilesError(failure: failure)),
      (res) {
        final data = res.response.data;
        final json =
            data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
        emit(MetricsTilesLoaded(summary: OperationsSummary.fromJson(json)));
      },
    );
  }
}
