import 'cafeteria_rank.dart';
import 'score_trend.dart';

class ScorecardSummary {
  final DateTime? lastUpdatedOn;
  final ScoreTrend trend;
  final List<CafeteriaRank> topCafeterias;
  final List<CafeteriaRank> bottomCafeterias;

  const ScorecardSummary({
    required this.lastUpdatedOn,
    required this.trend,
    required this.topCafeterias,
    required this.bottomCafeterias,
  });
}
