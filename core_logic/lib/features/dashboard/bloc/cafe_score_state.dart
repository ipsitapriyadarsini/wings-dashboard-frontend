import 'package:core_flutter/core/network/failure/network_failure.dart';

import '../model/cafe_score_response.dart';

sealed class CafeScoreState {}

class CafeScoreLoading extends CafeScoreState {}

class CafeScoreError extends CafeScoreState {
  final NetworkFailure networkFailure;
  CafeScoreError({required this.networkFailure});
}

class CafeScoreLoaded extends CafeScoreState {
  final CafeScoreResponse response;
  CafeScoreLoaded({required this.response});
}
