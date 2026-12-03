/// Response of `rating_summary` — the tiles on top of the page.
class RatingSummary {
  /// Null when there are no ratings in the period.
  final num? average;
  final num? median;
  final int totalRatings;
  final int ordersServed;

  /// Ratings as a share of orders; null when there is nothing to divide.
  final num? capturePct;

  /// Ratings of three stars or fewer.
  final int negativeRatings;
  final num? negativePct;

  /// Display names for the keys above, e.g. `average` -> "Average Rating".
  final Map<String, String> labels;

  const RatingSummary({
    this.average,
    this.median,
    this.totalRatings = 0,
    this.ordersServed = 0,
    this.capturePct,
    this.negativeRatings = 0,
    this.negativePct,
    this.labels = const {},
  });

  factory RatingSummary.fromJson(Map<String, dynamic> json) {
    final m = _data(json);
    return RatingSummary(
      average: _numOrNull(m['average']),
      median: _numOrNull(m['median']),
      totalRatings: _num(m['total_ratings']).toInt(),
      ordersServed: _num(m['orders_served']).toInt(),
      capturePct: _numOrNull(m['capture_rate_pct']),
      negativeRatings: _num(m['negative_ratings']).toInt(),
      negativePct: _numOrNull(m['negative_pct']),
      labels: _labels(m['labels']),
    );
  }
}

/// One row of `rating_rankings`.
class RatingRankRow {
  final int id;
  final String name;
  final num average;
  final int count;

  const RatingRankRow({
    required this.id,
    required this.name,
    required this.average,
    required this.count,
  });

  factory RatingRankRow.fromJson(Map<String, dynamic> json) => RatingRankRow(
        id: _num(json['id']).toInt(),
        name: '${json['name'] ?? ''}',
        average: _num(json['average']),
        count: _num(json['count']).toInt(),
      );

}

/// Response of `rating_rankings`: the ten best or the ten worst rated.
class RatingRanking {
  final List<RatingRankRow> rows;

  /// Whether there are more than ten in all. Only then is there a bottom ten
  /// besides the top ten.
  final bool hasBottom;

  const RatingRanking({this.rows = const [], this.hasBottom = false});

  factory RatingRanking.fromJson(Map<String, dynamic> json) {
    final data = _data(json);
    return RatingRanking(
      rows: _maps(data['rows']).map(RatingRankRow.fromJson).toList(),
      hasBottom: data['split'] == true,
    );
  }
}

/// One complaint tag of `rating_issues`.
class RatingIssue {
  final String name;
  final int count;
  final num pct;

  const RatingIssue(
      {required this.name, required this.count, required this.pct});

  factory RatingIssue.fromJson(Map<String, dynamic> json) => RatingIssue(
        name: '${json['issue'] ?? json['name'] ?? ''}',
        count: _num(json['ratings'] ?? json['count']).toInt(),
        pct: _num(json['pct']),
      );

  static List<RatingIssue> listFromJson(Map<String, dynamic> json) =>
      _maps(_data(json)['issues']).map(RatingIssue.fromJson).toList();
}

Map<String, dynamic> _data(Map<String, dynamic> json) {
  final inner = json['data'];
  return inner is Map ? inner.cast<String, dynamic>() : json;
}

List<Map<String, dynamic>> _maps(dynamic raw) => raw is List
    ? raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
    : <Map<String, dynamic>>[];

Map<String, String> _labels(dynamic raw) => raw is Map
    ? raw.map((k, v) => MapEntry('$k', '$v'))
    : const <String, String>{};

num _num(dynamic v) => _numOrNull(v) ?? 0;

num? _numOrNull(dynamic v) {
  if (v is num) return v;
  return v == null ? null : num.tryParse('$v');
}
