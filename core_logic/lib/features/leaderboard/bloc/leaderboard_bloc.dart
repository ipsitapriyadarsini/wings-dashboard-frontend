import 'package:core_logic/features/leaderboard/model/leaderboard_model.dart';
import 'package:core_logic/features/leaderboard/model/leaderboard_params.dart';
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

    final result = await repository.getLeaderboard(const LeaderboardRequestParams());

    result.fold(
      (failure) {
        emit(LeaderboardError(failure));
      },
      (response) {
        final leaderboardResponse =
            LeaderboardResponse.fromJson(response.response.data);
        final data = leaderboardResponse.data;

        emit(
          LeaderboardLoaded(data?.rows ?? const <Rows>[],labels: data?.labels),
        );
      },
    );
  }
}
