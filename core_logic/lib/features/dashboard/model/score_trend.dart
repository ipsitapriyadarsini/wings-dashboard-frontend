class ScorePoint {
  final DateTime month;
  final int score;

  const ScorePoint({required this.month, required this.score});
}

class ScoreTrend {
  final int currentScore;
  final int maxScore;
  final DateTime nextUpdateOn;
  final List<ScorePoint> points;

  const ScoreTrend({
    required this.currentScore,
    required this.maxScore,
    required this.nextUpdateOn,
    required this.points,
  });
}
