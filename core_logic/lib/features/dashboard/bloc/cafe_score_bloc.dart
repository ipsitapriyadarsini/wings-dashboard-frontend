// ignore_for_file: depend_on_referenced_packages

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/failure/network_failure.dart';
import 'package:core_flutter/core/network/network_manager.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../url_constants/url_constants.dart';
import '../model/cafe_score_response.dart';
import 'cafe_score_event.dart';
import 'cafe_score_state.dart';

class CafeScoreBloc extends Bloc<CafeScoreEvent, CafeScoreState> {
  CafeScoreBloc() : super(CafeScoreLoading()) {
    // restartable: a newer filter selection cancels the in-flight request.
    on<GetCafeScore>(_onGetCafeScore, transformer: restartable());
  }

  Future<void> _onGetCafeScore(
    GetCafeScore event,
    Emitter<CafeScoreState> emit,
  ) async {
    emit(CafeScoreLoading());
    final result = await NetworkManager.getInstance().request(
      URLConstants.wingsCafeScore,
      RequestMethod.post,
      data: <String, dynamic>{
        if (event.dateFilter != null) 'date_filter': event.dateFilter,
        ...event.scope.toJson(),
      },
    );
    result.fold(
      (failure) =>
          emit(CafeScoreError(networkFailure: failure as NetworkFailure)),
      (res) {
        final data = res.response.data;
        final json =
            data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
        emit(CafeScoreLoaded(response: CafeScoreResponse.fromJson(json)));
      },
    );
  }
}
