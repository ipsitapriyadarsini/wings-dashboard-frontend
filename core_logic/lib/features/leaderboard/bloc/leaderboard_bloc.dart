import 'package:core_logic/features/leaderboard/model/leaderboard_model.dart';
import 'package:core_logic/features/leaderboard/repo/leaderboard_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'leaderboard_event.dart';
import 'leaderboard_state.dart';

class LeaderboardBloc extends Bloc<LeaderboardEvent, LeaderboardState> {
  final LeaderboardRepository repository;

  LeaderboardBloc({required this.repository}) : super(LeaderboardInitial()) {
    on<FetchLeaderboard>(_onFetchLeaderboard);
  }

  Future<void> _onFetchLeaderboard(
    FetchLeaderboard event,
    Emitter<LeaderboardState> emit,
  ) async {
    emit(LeaderboardLoading());

    final result = await repository.getLeaderboard();

    result.fold(
      (failure) => emit(LeaderboardError(failure)),
      (response) {
        final data = response.response.data;
        final json =
            data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
        final rows = LeaderboardResponse.fromJson(json).data?.rows;
        emit(LeaderboardLoaded(rows ?? const <Rows>[]));
      },
    );
  }
}
