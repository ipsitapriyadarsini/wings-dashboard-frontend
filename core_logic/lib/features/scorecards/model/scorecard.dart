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

  // TODO: shown for rows without a `trend`; remove once every row has one.
  static const List<ScorecardTrendPoint> dummy = [
    ScorecardTrendPoint(label: "Jan'26", score: 81),
    ScorecardTrendPoint(label: "Feb'26", score: 55),
    ScorecardTrendPoint(label: "Mar'26", score: 67),
    ScorecardTrendPoint(label: "Apr'26", score: 29),
    ScorecardTrendPoint(label: "May'26", score: 42),
    ScorecardTrendPoint(label: "Jun'26", score: 71),
  ];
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
    this.trend = ScorecardTrendPoint.dummy,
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
      trend: j.containsKey('trend')
          ? ScorecardTrendPoint.listFrom(j['trend'])
          : ScorecardTrendPoint.dummy,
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

  const ScorecardPage({
    required this.items,
    required this.total,
    required this.inScope,
    required this.scored,
    required this.lastUpdatedOn,
    required this.nextUpdateOn,
    required this.labels,
  });

  // TODO: remove once the APIs return real rows. Dummy data shown while `rows`
  // is empty, keeping the API's own dates and labels.
  ScorecardPage withDummyRows({required bool siteManagers}) => ScorecardPage(
        items: [
          for (var i = 0; i < 3; i++)
            Scorecard(
              userId: '${1001 + i}',
              details: SmDetails.dummy,
              name: siteManagers
                  ? ['sm01', 'sm02', 'sm03'][i]
                  : ['Marathahalli', 'Whitefield', 'Koramangala'][i],
              company: siteManagers ? '' : 'Zerospace',
              city: siteManagers ? '' : 'Bangalore',
              areaManager: 'Ritik Roi',
              grade: ['A+', 'A', 'B'][i],
              score: [91, 82, 67][i].toDouble(),
              earned: [91, 82, 67][i].toDouble(),
              max: 100,
              percent: [91, 82, 67][i].toDouble(),
              weeks: 26,
              totalRosters: siteManagers ? 24 : 120,
              presentRosters: siteManagers ? 20 : [114, 105, 88][i],
              totalQuestions: siteManagers ? 240 : 480,
              checklistsMapped: siteManagers ? 20 : 60,
              checklistsFilled: siteManagers ? 20 : [55, 48, 37][i],
            ),
        ],
        total: 25,
        inScope: inScope,
        scored: scored,
        lastUpdatedOn: lastUpdatedOn,
        nextUpdateOn: nextUpdateOn,
        labels: labels,
      );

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
    );
  }
}

Map<String, dynamic> _map(dynamic v) =>
    v is Map ? v.cast<String, dynamic>() : <String, dynamic>{};

num _num(dynamic v) => v is num ? v : num.tryParse('$v') ?? 0;
