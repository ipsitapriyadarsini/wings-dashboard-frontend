/// One "20/25" style score. [value] is null when the API sent none.
class ScorePart {
  final double? value;
  final double max;

  const ScorePart(this.value, this.max);

  double get fraction =>
      value == null || max <= 0 ? 0 : (value! / max).clamp(0, 1).toDouble();

  /// Accepts a plain number or `{score|earned, max}`.
  factory ScorePart.parse(dynamic raw, double max) {
    if (raw is Map) {
      return ScorePart(
        _toDouble(raw['score'] ?? raw['earned']),
        _toDouble(raw['max']) ?? max,
      );
    }
    return ScorePart(_toDouble(raw), max);
  }

  static double? _toDouble(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse('$v');
}

/// The attendance and checklist breakdown of a site manager's score.
class SmDetails {
  final ScorePart attendance;
  final ScorePart attendanceScore;
  final ScorePart punctuality;
  final ScorePart markedIn;
  final ScorePart markedOut;
  final ScorePart atSiteIn;
  final ScorePart atSiteOut;
  final ScorePart checklist;
  final ScorePart fillRate;
  final ScorePart quality;

  const SmDetails({
    this.attendance = const ScorePart(null, 50),
    this.attendanceScore = const ScorePart(null, 25),
    this.punctuality = const ScorePart(null, 25),
    this.markedIn = const ScorePart(null, 25),
    this.markedOut = const ScorePart(null, 25),
    this.atSiteIn = const ScorePart(null, 25),
    this.atSiteOut = const ScorePart(null, 25),
    this.checklist = const ScorePart(null, 50),
    this.fillRate = const ScorePart(null, 25),
    this.quality = const ScorePart(null, 25),
  });

  // TODO: no row with `attendance` or `checklist` has been seen, so the keys
  // below are unconfirmed.
  factory SmDetails.fromJson(
    Map<String, dynamic> attendance,
    Map<String, dynamic> checklist,
  ) =>
      SmDetails(
        attendance: ScorePart.parse(attendance, 50),
        attendanceScore: ScorePart.parse(attendance['attendance_score'], 25),
        punctuality: ScorePart.parse(attendance['punctuality_score'], 25),
        markedIn: ScorePart.parse(attendance['marked_in'], 25),
        markedOut: ScorePart.parse(attendance['marked_out'], 25),
        atSiteIn: ScorePart.parse(attendance['at_site_in'], 25),
        atSiteOut: ScorePart.parse(attendance['at_site_out'], 25),
        checklist: ScorePart.parse(checklist, 50),
        fillRate: ScorePart.parse(checklist['fill_rate'], 25),
        quality: ScorePart.parse(checklist['quality_score'], 25),
      );

  // TODO: remove with the dummy rows once the API returns real ones.
  static const SmDetails dummy = SmDetails(
    attendance: ScorePart(41, 50),
    attendanceScore: ScorePart(20, 25),
    punctuality: ScorePart(20, 25),
    markedIn: ScorePart(12, 25),
    markedOut: ScorePart(12, 25),
    atSiteIn: ScorePart(12, 25),
    atSiteOut: ScorePart(12, 25),
    checklist: ScorePart(41, 50),
    fillRate: ScorePart(20, 25),
    quality: ScorePart(20, 25),
  );
}
