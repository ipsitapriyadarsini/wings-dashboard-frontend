sealed class RatingRankingsEvent {
  const RatingRankingsEvent();
}

/// Fetches the ranking. Fields left null keep their current value.
class LoadRankings extends RatingRankingsEvent {
  final String? dateFilter;
  final bool? byCafeteria;
  final bool? showTop;

  const LoadRankings({this.dateFilter, this.byCafeteria, this.showTop});
}
