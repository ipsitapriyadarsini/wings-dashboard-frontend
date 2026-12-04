import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../api/rating_api.dart';
import 'rating_rankings_event.dart';
import 'rating_rankings_state.dart';

/// The cafeteria or vendor ranking, which reloads on its own when one of its
/// two switches changes. `restartable()` so a newer pick cancels an older
/// in-flight load.
class RatingRankingsBloc
    extends Bloc<RatingRankingsEvent, RatingRankingsState> {
  RatingFilters _filters = const RatingFilters();

  RatingRankingsBloc() : super(const RankingsLoading()) {
    on<LoadRankings>(_onLoad, transformer: restartable());
  }

  Future<void> _onLoad(
    LoadRankings event,
    Emitter<RatingRankingsState> emit,
  ) async {
    _filters = event.filters ?? _filters;
    final byCafeteria = event.byCafeteria ?? state.byCafeteria;
    var showTop = event.showTop ?? state.showTop;

    emit(RankingsLoading(
      byCafeteria: byCafeteria,
      showTop: showTop,
      hasBottom: state.hasBottom,
    ));
    var ranking = await RatingApi.fetchRankings(
      _filters,
      byCafeteria: byCafeteria,
      top: showTop,
    );
    // With ten or fewer in all there is no bottom ten, so go back to the
    // top ten rather than show an empty list.
    if (ranking != null && !ranking.hasBottom && !showTop) {
      showTop = true;
      ranking = await RatingApi.fetchRankings(
        _filters,
        byCafeteria: byCafeteria,
        top: true,
      );
    }
    if (ranking == null) {
      emit(RankingsFailed(
        byCafeteria: byCafeteria,
        showTop: showTop,
        hasBottom: state.hasBottom,
      ));
      return;
    }
    emit(RankingsLoaded(
      rows: ranking.rows,
      byCafeteria: byCafeteria,
      showTop: showTop,
      hasBottom: ranking.hasBottom,
    ));
  }
}
