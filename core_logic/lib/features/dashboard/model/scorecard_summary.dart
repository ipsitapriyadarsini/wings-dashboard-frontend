import 'cafeteria_rank.dart';
import 'score_trend.dart';

class ScorecardSummary {
  final DateTime? lastUpdatedOn;
  final ScoreTrend trend;
  final List<CafeteriaRank> topCafeterias;
  final List<CafeteriaRank> bottomCafeterias;

  /// The backend's words for a period without a score; null when it has one.
  final String? noScoreMessage;

  /// False when only one cafeteria has a score: it cannot be both the best
  /// and the worst, so the PRD (6.1) shows the score without the two lists.
  final bool showRankings;

  const ScorecardSummary({
    required this.lastUpdatedOn,
    required this.trend,
    required this.topCafeterias,
    required this.bottomCafeterias,
    this.noScoreMessage,
    this.showRankings = true,
  });

  /// Whether the period has a cafeteria score. The PRD (6.1) keeps a period
  /// without one apart from a period that scored zero.
  bool get hasScore => trend.currentScore != null;
}
