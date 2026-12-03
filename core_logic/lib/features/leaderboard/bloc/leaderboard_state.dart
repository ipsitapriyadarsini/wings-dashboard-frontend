import 'package:core_flutter/core/network/failure/failure.dart';
import 'package:core_logic/features/leaderboard/model/leaderboard_model.dart';

sealed class LeaderboardState {}

class LeaderboardInitial extends LeaderboardState {}

class LeaderboardLoading extends LeaderboardState {}

class LeaderboardLoaded extends LeaderboardState {
  /// The site managers on the board, best rank first.
  final List<Rows> leaderboardData;

  LeaderboardLoaded(this.leaderboardData);
}

class LeaderboardError extends LeaderboardState {
  final Failure failure;

  LeaderboardError(this.failure);
}
