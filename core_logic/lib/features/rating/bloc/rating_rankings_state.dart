import '../model/rating_insights.dart';

sealed class RatingRankingsState {
  final bool byCafeteria;
  final bool showTop;

  const RatingRankingsState({
    this.byCafeteria = true,
    this.showTop = true,
  });
}

class RankingsLoading extends RatingRankingsState {
  const RankingsLoading({super.byCafeteria, super.showTop});
}

class RankingsLoaded extends RatingRankingsState {
  final List<RatingRankRow> rows;

  const RankingsLoaded({
    required this.rows,
    super.byCafeteria,
    super.showTop,
  });
}
