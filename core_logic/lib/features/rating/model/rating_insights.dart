/// Response of `rating_summary` — the tiles on top of the page.
class RatingSummary {
  final num average;
  final num median;
  final int totalRatings;
  final int ordersServed;
  final num capturePct;
  final int negativeRatings;
  final num negativePct;
  final Map<String, String> labels;

  const RatingSummary({
    this.average = 0,
    this.median = 0,
    this.totalRatings = 0,
    this.ordersServed = 0,
    this.capturePct = 0,
    this.negativeRatings = 0,
    this.negativePct = 0,
    this.labels = const {},
  });

  factory RatingSummary.fromJson(Map<String, dynamic> json) {
    final m = _data(json);
    return RatingSummary(
      average: _num(m['average']),
      median: _num(m['median']),
      totalRatings: _num(m['total_ratings']).toInt(),
      ordersServed: _num(m['orders_served']).toInt(),
      capturePct: _num(m['capture_rate_pct']),
      negativeRatings: _num(m['negative_ratings']).toInt(),
      negativePct: _num(m['negative_pct']),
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

  static List<RatingRankRow> listFromJson(Map<String, dynamic> json) =>
      _maps(_data(json)['rows']).map(RatingRankRow.fromJson).toList();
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

num _num(dynamic v) {
  if (v is num) return v;
  return num.tryParse('$v') ?? 0;
}
