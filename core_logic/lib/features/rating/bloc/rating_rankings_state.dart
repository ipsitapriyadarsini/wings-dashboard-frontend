import '../model/rating_insights.dart';

sealed class RatingRankingsState {
  final bool byCafeteria;
  final bool showTop;

  /// Whether there are enough rows for a bottom ten. The Top / Bottom switch
  /// is offered only then.
  final bool hasBottom;

  const RatingRankingsState({
    this.byCafeteria = true,
    this.showTop = true,
    this.hasBottom = false,
  });
}

class RankingsLoading extends RatingRankingsState {
  const RankingsLoading({super.byCafeteria, super.showTop, super.hasBottom});
}

/// The request failed; the switches keep the values it was sent with.
class RankingsFailed extends RatingRankingsState {
  const RankingsFailed({super.byCafeteria, super.showTop, super.hasBottom});
}

class RankingsLoaded extends RatingRankingsState {
  final List<RatingRankRow> rows;

  const RankingsLoaded({
    required this.rows,
    super.byCafeteria,
    super.showTop,
    super.hasBottom,
  });
}
