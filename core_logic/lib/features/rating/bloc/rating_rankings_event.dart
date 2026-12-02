import '../api/rating_api.dart';

sealed class RatingRankingsEvent {
  const RatingRankingsEvent();
}

/// Fetches the ranking. Fields left null keep their current value.
class LoadRankings extends RatingRankingsEvent {
  final RatingFilters? filters;
  final bool? byCafeteria;
  final bool? showTop;

  const LoadRankings({this.filters, this.byCafeteria, this.showTop});
}
