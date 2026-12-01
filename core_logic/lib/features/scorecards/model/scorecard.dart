import 'sm_details.dart';

class ScorecardTrendPoint {
  final String label;
  final double? score;

  const ScorecardTrendPoint({required this.label, this.score});

  /// Parses `trend`: `{grain, points: [...]}`.
  static List<ScorecardTrendPoint> listFrom(dynamic trend) {
    final points = _map(trend)['points'];
    return [
      if (points is List)
        for (final p in points.whereType<Map>())
          ScorecardTrendPoint(
            label: '${p['label'] ?? p['week_start'] ?? ''}',
            score: p['score'] == null ? null : _num(p['score']).toDouble(),
          ),
    ];
  }
}

/// One row of `cafe_scorecards` (a cafeteria) or `sm_scorecards` (a site
/// manager).
class Scorecard {
  final String userId;

  /// The cafeteria's name.
  final String name;
  final String company;
  final String city;
  final String areaManager;
  final String grade;
  final double score;
  final double earned;
  final double max;
  final double percent;
  final int weeks;
  final int totalRosters;
  final int presentRosters;
  final int totalQuestions;
  final int checklistsMapped;
  final int checklistsFilled;
  final List<ScorecardTrendPoint> trend;

  /// Why there is no score, e.g. no rosters this week; empty when scored.
  final String noScoreMessage;

  /// Used by the SM scorecard only.
  final SmDetails details;

  const Scorecard({
    required this.userId,
    required this.name,
    required this.company,
    required this.city,
    required this.areaManager,
    required this.grade,
    required this.score,
    required this.earned,
    required this.max,
    required this.percent,
    required this.weeks,
    required this.totalRosters,
    required this.presentRosters,
    required this.totalQuestions,
    required this.checklistsMapped,
    required this.checklistsFilled,
    this.trend = const [],
    this.noScoreMessage = '',
    this.details = const SmDetails(),
  });

  // TODO: no response with rows has been seen, so these keys are unconfirmed.
  factory Scorecard.fromJson(Map<String, dynamic> j) {
    final attendance = _map(j['attendance']);
    final checklist = _map(j['checklist']);
    dynamic nested(Map<String, dynamic> group, String key) =>
        group[key] ?? j[key];
    return Scorecard(
      userId: '${j['user_id'] ?? ''}',
      name: '${j['name'] ?? ''}',
      company: '${j['company'] ?? ''}',
      city: '${j['city'] ?? ''}',
      areaManager: '${j['area_manager'] ?? ''}',
      grade: '${j['grade'] ?? ''}',
      score: _num(j['score']).toDouble(),
      earned: _num(j['earned'] ?? j['score']).toDouble(),
      max: _num(j['max'] ?? 100).toDouble(),
      percent: _num(j['percent'] ?? j['score']).toDouble(),
      weeks: _num(j['weeks']).toInt(),
      totalRosters: _num(nested(attendance, 'total_rosters')).toInt(),
      presentRosters: _num(nested(attendance, 'present_rosters')).toInt(),
      totalQuestions: _num(nested(checklist, 'total_questions')).toInt(),
      checklistsMapped: _num(nested(checklist, 'checklists_mapped')).toInt(),
      checklistsFilled: _num(nested(checklist, 'checklists_filled')).toInt(),
      // No `trend` gives an empty list, and the cards then hide the chart.
      trend: ScorecardTrendPoint.listFrom(j['trend']),
      noScoreMessage: '${j['no_score_message'] ?? ''}',
      details: SmDetails.fromJson(attendance, checklist),
    );
  }
}

/// One page of scorecards plus the response's page-level info.
class ScorecardPage {
  final List<Scorecard> items;
  final int total;
  final int inScope;
  final int scored;
  final DateTime? lastUpdatedOn;
  final DateTime? nextUpdateOn;

  /// Display names for the row keys, e.g. `present_rosters` -> "Rosters Present".
  final Map<String, String> labels;

  /// Why there are no rows, e.g. "Cafeteria Score not available. Please
  /// update the filters and try again"; empty when the API sends none.
  final String noScoreMessage;

  const ScorecardPage({
    required this.items,
    required this.total,
    required this.inScope,
    required this.scored,
    required this.lastUpdatedOn,
    required this.nextUpdateOn,
    required this.labels,
    this.noScoreMessage = '',
  });

  String label(String key, String fallback) {
    final v = labels[key];
    return v == null || v.isEmpty ? fallback : v;
  }

  factory ScorecardPage.fromJson(Map<String, dynamic> json) {
    final data = _map(json['data']);
    final managers = _map(data['site_managers']);
    final items = data['rows'] is List
        ? [
            for (final r in data['rows'] as List)
              if (r is Map) Scorecard.fromJson(r.cast<String, dynamic>()),
          ]
        : <Scorecard>[];
    return ScorecardPage(
      items: items,
      total: _num(data['total']).toInt(),
      inScope: _num(managers['in_scope']).toInt(),
      scored: _num(managers['scored']).toInt(),
      lastUpdatedOn: DateTime.tryParse('${data['last_updated_on']}'),
      nextUpdateOn: DateTime.tryParse('${data['next_update_on']}'),
      labels: {
        for (final e in _map(data['labels']).entries) e.key: '${e.value}',
      },
      noScoreMessage: '${data['no_score_message'] ?? ''}'.trim(),
    );
  }
}

Map<String, dynamic> _map(dynamic v) =>
    v is Map ? v.cast<String, dynamic>() : <String, dynamic>{};

num _num(dynamic v) => v is num ? v : num.tryParse('$v') ?? 0;
