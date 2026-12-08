class ScorePoint {
  final String label;

  /// Null when no score was recorded for the period.
  final double? score;

  const ScorePoint({required this.label, this.score});
}

class ScoreTrend {
  /// Null when the period has no score, which is not a score of zero.
  final double? currentScore;
  final int maxScore;
  final DateTime? nextUpdateOn;
  final List<ScorePoint> points;

  const ScoreTrend({
    required this.currentScore,
    required this.maxScore,
    required this.nextUpdateOn,
    required this.points,
  });
}
