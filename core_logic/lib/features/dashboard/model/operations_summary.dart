/// One labelled percentage in a metric panel. [percent] is null when the
/// period has no data for it.
class MetricValue {
  final String label;
  final double? percent;

  const MetricValue({required this.label, required this.percent});
}

/// The `wings/metrics_tiles` API: the numbers on the dashboard's rating,
/// attendance and checklist tiles. A value is null when the period has no data
/// for it, and all are null until the response arrives.
class OperationsSummary {
  final double? averageRating;
  final double? smAttendancePct;
  final double? punctualityPct;
  final double? checklistFillRatePct;
  final double? checklistQualityPct;

  const OperationsSummary({
    this.averageRating,
    this.smAttendancePct,
    this.punctualityPct,
    this.checklistFillRatePct,
    this.checklistQualityPct,
  });

  factory OperationsSummary.fromJson(Map<String, dynamic> json) {
    final data = _map(json['data']);
    final rating = _map(data['rating']);
    final attendance = _map(data['attendance']);
    final checklist = _map(data['checklist']);

    return OperationsSummary(
      averageRating: _toDouble(rating['average']),
      smAttendancePct: _toDouble(attendance['sm_attendance_pct']),
      punctualityPct: _toDouble(attendance['punctuality_pct']),
      checklistFillRatePct: _toDouble(checklist['fill_rate_pct']),
      checklistQualityPct: _toDouble(checklist['quality_pct']),
    );
  }

  static Map<String, dynamic> _map(dynamic v) =>
      v is Map ? v.cast<String, dynamic>() : <String, dynamic>{};

  static double? _toDouble(dynamic v) => v is num ? v.toDouble() : null;
}
