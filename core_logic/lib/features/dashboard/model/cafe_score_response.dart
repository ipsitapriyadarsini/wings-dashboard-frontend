import 'cafeteria_rank.dart';
import 'score_trend.dart';
import 'scorecard_summary.dart';

class CafeScoreResponse {
  /// Null when no cafeteria in scope has a score for the period.
  final double? score;
  final int maxScore;
  final String dateFilter;
  final String label;
  final DateTime? lastUpdatedOn;
  final DateTime? nextUpdateOn;
  final String? noScoreMessage;
  final List<ScorePoint> trendPoints;
  final List<CafeteriaRank> best;
  final List<CafeteriaRank> worst;

  /// Why the backend left the rankings empty: `no_scores` or `single_cafe`.
  final String? rankingsHiddenReason;

  static const String _singleCafe = 'single_cafe';

  const CafeScoreResponse({
    required this.score,
    required this.maxScore,
    required this.dateFilter,
    required this.label,
    required this.lastUpdatedOn,
    required this.nextUpdateOn,
    required this.noScoreMessage,
    required this.trendPoints,
    required this.best,
    required this.worst,
    required this.rankingsHiddenReason,
  });

  factory CafeScoreResponse.fromJson(Map<String, dynamic> json) {
    final data = _map(json['data']);
    final rankings = _map(data['rankings']);
    final breakdown = _list(data['breakdown']);

    // The overall score is the sum of the breakdown's earned points, so its
    // ceiling is the sum of the breakdown maxima.
    final maxSum = breakdown
        .map((b) => _toDouble(_map(b)['max']) ?? 0)
        .fold<double>(0, (a, b) => a + b);

    return CafeScoreResponse(
      score: _toDouble(data['score']),
      maxScore: maxSum > 0 ? maxSum.round() : 100,
      dateFilter: data['date_filter']?.toString() ?? '',
      label: data['label']?.toString() ?? '',
      lastUpdatedOn: DateTime.tryParse('${data['last_updated_on']}'),
      nextUpdateOn: DateTime.tryParse('${data['next_update_on']}'),
      noScoreMessage: data['no_score_message']?.toString(),
      trendPoints: [
        for (final p in _list(_map(data['trend'])['points']))
          ScorePoint(
            label: _map(p)['label']?.toString() ?? '',
            score: _toDouble(_map(p)['score']),
          ),
      ],
      best: _ranks(rankings['best']),
      worst: _ranks(rankings['worst']),
      rankingsHiddenReason: rankings['hidden_reason']?.toString(),
    );
  }

  ScorecardSummary toSummary() => ScorecardSummary(
        lastUpdatedOn: lastUpdatedOn,
        trend: ScoreTrend(
          currentScore: score,
          maxScore: maxScore,
          nextUpdateOn: nextUpdateOn,
          points: trendPoints,
        ),
        topCafeterias: best,
        bottomCafeterias: worst,
        noScoreMessage: noScoreMessage,
        showRankings: rankingsHiddenReason != _singleCafe,
      );

  // TODO: ranking item keys are unconfirmed; the API returned empty lists.
  static List<CafeteriaRank> _ranks(dynamic raw) => [
        for (final r in _list(raw))
          CafeteriaRank(
            name: (_map(r)['name'] ?? _map(r)['cafe_name'])?.toString() ?? '',
            city: (_map(r)['city'] ?? _map(r)['city_name'])?.toString() ?? '',
            score: _toDouble(_map(r)['score']) ?? 0,
          ),
      ];

  static Map<String, dynamic> _map(dynamic v) =>
      v is Map ? v.cast<String, dynamic>() : <String, dynamic>{};

  static List<dynamic> _list(dynamic v) => v is List ? v : const [];

  static double? _toDouble(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse('$v');
}
