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
            label: '${p['label'] ?? ''}',
            score: _toDouble(p['score']),
          ),
    ];
  }
}

/// One scored parameter of a cafeteria's score, e.g. "Rating 25/50".
class ScoreBreakdownItem {
  final String label;
  final ScorePart part;

  const ScoreBreakdownItem({required this.label, required this.part});
}

/// One row of `cafe_scorecards` (a cafeteria) or `sm_scorecards` (a site
/// manager).
class Scorecard {
  /// Every score is out of this.
  static const double maxScore = 100;

  /// The cafeteria's `location_id` or the site manager's `user_id`.
  final String id;
  final String name;
  final String company;
  final String city;
  final String areaManager;

  /// A site manager's grade, e.g. "A+"; empty for a cafeteria.
  final String grade;

  /// Out of [maxScore]; null when there is no score.
  final double? score;

  /// A cafeteria's score per parameter; empty for a site manager.
  final List<ScoreBreakdownItem> breakdown;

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
    required this.id,
    required this.name,
    required this.company,
    required this.city,
    required this.areaManager,
    required this.grade,
    required this.score,
    this.breakdown = const [],
    this.totalRosters = 0,
    this.presentRosters = 0,
    this.totalQuestions = 0,
    this.checklistsMapped = 0,
    this.checklistsFilled = 0,
    this.trend = const [],
    this.noScoreMessage = '',
    this.details = const SmDetails(),
  });

  /// The overall score as a "90/100" part.
  ScorePart get total => ScorePart(value: score, max: maxScore);

  factory Scorecard.fromJson(Map<String, dynamic> j) {
    final attendance = _map(j['attendance']);
    final checklist = _map(j['checklist']);
    final rawBreakdown = j['breakdown'];

    return Scorecard(
      id: '${j['location_id'] ?? j['user_id'] ?? ''}',
      name: '${j['name'] ?? ''}',
      company: '${j['company'] ?? ''}',
      city: '${j['city'] ?? ''}',
      areaManager: '${j['area_manager'] ?? ''}',
      grade: '${j['grade'] ?? ''}',
      score: _toDouble(j['score']),
      breakdown: [
        if (rawBreakdown is List)
          for (final item in rawBreakdown.whereType<Map>())
            ScoreBreakdownItem(
              label: '${item['label'] ?? ''}',
              part: ScorePart.fromJson(item),
            ),
      ],
      totalRosters: _toInt(attendance['total_rosters']),
      presentRosters: _toInt(attendance['present_rosters']),
      totalQuestions: _toInt(checklist['total_questions']),
      checklistsMapped: _toInt(checklist['checklists_mapped']),
      checklistsFilled: _toInt(checklist['checklists_filled']),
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

  /// Scorecards across all pages.
  final int total;

  /// Display names for the row keys, e.g. `area_manager` -> "Area Manager".
  final Map<String, String> labels;

  /// Why there are no rows, e.g. "Cafeteria Score not available. Please
  /// update the filters and try again"; empty when the API sends none.
  final String noScoreMessage;

  const ScorecardPage({
    required this.items,
    required this.total,
    required this.labels,
    this.noScoreMessage = '',
  });

  String label(String key, String fallback) {
    final v = labels[key];
    return v == null || v.isEmpty ? fallback : v;
  }

  factory ScorecardPage.fromJson(Map<String, dynamic> json) {
    final data = _map(json['data']);
    final rows = data['rows'];
    return ScorecardPage(
      items: [
        if (rows is List)
          for (final r in rows.whereType<Map>())
            Scorecard.fromJson(r.cast<String, dynamic>()),
      ],
      total: _toInt(data['total']),
      labels: {
        for (final e in _map(data['labels']).entries) e.key: '${e.value}',
      },
      noScoreMessage: '${data['no_score_message'] ?? ''}'.trim(),
    );
  }
}

Map<String, dynamic> _map(dynamic v) =>
    v is Map ? v.cast<String, dynamic>() : <String, dynamic>{};

double? _toDouble(dynamic v) => v is num ? v.toDouble() : null;

int _toInt(dynamic v) => v is num ? v.toInt() : 0;
