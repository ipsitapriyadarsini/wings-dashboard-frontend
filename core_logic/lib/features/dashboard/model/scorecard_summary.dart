import 'cafeteria_rank.dart';
import 'score_trend.dart';

class ScorecardSummary {
  final DateTime? lastUpdatedOn;
  final ScoreTrend trend;
  final List<CafeteriaRank> topCafeterias;
  final List<CafeteriaRank> bottomCafeterias;

  /// The backend's words for a period without a score; null when it has one.
  final String? noScoreMessage;

  const ScorecardSummary({
    required this.lastUpdatedOn,
    required this.trend,
    required this.topCafeterias,
    required this.bottomCafeterias,
    this.noScoreMessage,
  });

  /// Whether the period has a cafeteria score. The PRD (6.1) keeps a period
  /// without one apart from a period that scored zero.
  bool get hasScore => trend.currentScore != null;
}
