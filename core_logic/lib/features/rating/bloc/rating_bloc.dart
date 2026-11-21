import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../api/rating_api.dart';
import '../model/feedback_distribution.dart';
import '../model/rating_insights.dart';
import 'rating_event.dart';
import 'rating_state.dart';

/// All-or-nothing load of the rating page's top sections. `restartable()` so a
/// newer date filter cancels an older in-flight load.
class RatingBloc extends Bloc<RatingEvent, RatingState> {
  RatingBloc() : super(const RatingInitial()) {
    on<RefreshRating>(_onRefresh, transformer: restartable());
  }

  Future<void> _onRefresh(
    RefreshRating event,
    Emitter<RatingState> emit,
  ) async {
    emit(const RatingLoading());
    final results = await Future.wait<Object?>([
      RatingApi.fetchSummary(dateFilter: event.dateFilter),
      RatingApi.fetchDistribution(dateFilter: event.dateFilter),
      RatingApi.fetchIssues(dateFilter: event.dateFilter),
    ]);
    if (results.contains(null)) {
      emit(const RatingError());
      return;
    }
    emit(RatingLoaded(
      summary: results[0] as RatingSummary,
      distribution: results[1] as FeedbackDistribution,
      issues: results[2] as List<RatingIssue>,
    ));
  }
}
