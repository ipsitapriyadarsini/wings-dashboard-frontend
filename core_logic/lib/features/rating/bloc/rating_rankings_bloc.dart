import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../api/rating_api.dart';
import 'rating_rankings_event.dart';
import 'rating_rankings_state.dart';


class RatingRankingsBloc
    extends Bloc<RatingRankingsEvent, RatingRankingsState> {
  String _dateFilter = '';

  RatingRankingsBloc() : super(const RankingsLoading()) {
    on<LoadRankings>(_onLoad, transformer: restartable());
  }

  Future<void> _onLoad(
    LoadRankings event,
    Emitter<RatingRankingsState> emit,
  ) async {
    _dateFilter = event.dateFilter ?? _dateFilter;
    final byCafeteria = event.byCafeteria ?? state.byCafeteria;
    final showTop = event.showTop ?? state.showTop;

    emit(RankingsLoading(byCafeteria: byCafeteria, showTop: showTop));
    final rows = await RatingApi.fetchRankings(
      dateFilter: _dateFilter,
      groupBy: byCafeteria ? 'cafeteria' : 'vendor',
      top: showTop,
    );
    emit(RankingsLoaded(
      rows: rows ?? const [],
      byCafeteria: byCafeteria,
      showTop: showTop,
    ));
  }
}
