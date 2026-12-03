/// Response of `rating_distribution`: star split plus a daily trend.
class FeedbackDistribution {
  /// Null when there are no ratings in the period.
  final num? avgRating;
  final int totalRatingCount;

  /// Sorted 5 -> 1.
  final List<FeedbackBucket> buckets;

  /// One point per day that has ratings; other days are left out.
  final List<RatingTrendPoint> trend;

  /// First and last day of the range the numbers are for.
  final DateTime? periodStart;
  final DateTime? periodEnd;

  const FeedbackDistribution({
    this.avgRating,
    this.totalRatingCount = 0,
    this.buckets = const [],
    this.trend = const [],
    this.periodStart,
    this.periodEnd,
  });

  factory FeedbackDistribution.fromJson(Map<String, dynamic> json) {
    final inner = json['data'];
    final map = inner is Map ? inner.cast<String, dynamic>() : json;
    final period = map['period'];
    return FeedbackDistribution(
      periodStart: period is Map ? DateTime.tryParse('${period['start']}') : null,
      periodEnd: period is Map ? DateTime.tryParse('${period['end']}') : null,
      avgRating: _toNum(map['average']),
      totalRatingCount: _toNum(map['total_ratings'])?.toInt() ?? 0,
      buckets: _maps(map['stars']).map(FeedbackBucket.fromJson).toList()
        ..sort((a, b) => b.stars.compareTo(a.stars)),
      trend: _maps(map['trend']).map(RatingTrendPoint.fromJson).toList(),
    );
  }
}

class FeedbackBucket {
  final int stars;
  final int count;
  final num pct;

  const FeedbackBucket({
    required this.stars,
    required this.count,
    required this.pct,
  });

  factory FeedbackBucket.fromJson(Map<String, dynamic> json) => FeedbackBucket(
        stars: _toNum(json['star'])?.toInt() ?? 0,
        count: _toNum(json['count'])?.toInt() ?? 0,
        pct: _toNum(json['pct']) ?? 0,
      );
}

class RatingTrendPoint {
  final DateTime? date;

  /// Null for a day with no ratings.
  final num? average;
  final int count;

  const RatingTrendPoint({this.date, this.average, this.count = 0});

  factory RatingTrendPoint.fromJson(Map<String, dynamic> json) =>
      RatingTrendPoint(
        date: DateTime.tryParse('${json['date']}'),
        average: _toNum(json['average']),
        count: _toNum(json['count'])?.toInt() ?? 0,
      );
}

List<Map<String, dynamic>> _maps(dynamic raw) => raw is List
    ? raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
    : <Map<String, dynamic>>[];

num? _toNum(dynamic v) {
  if (v == null) return null;
  if (v is num) return v;
  return num.tryParse(v.toString());
}
