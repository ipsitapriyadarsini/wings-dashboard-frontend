/// One "20/25" style score, from the API's `{earned, max}`. Both are null when
/// the parameter did not apply to the period.
class ScorePart {
  final double? value;
  final double? max;

  const ScorePart({this.value, this.max});

  /// False when the parameter did not apply; shown as "N/A".
  bool get hasValue => value != null && max != null;

  double get fraction =>
      !hasValue || max! <= 0 ? 0 : (value! / max!).clamp(0, 1).toDouble();

  factory ScorePart.fromJson(dynamic raw) {
    if (raw is! Map) return const ScorePart();
    return ScorePart(
      value: _toDouble(raw['earned']),
      max: _toDouble(raw['max']),
    );
  }

  static double? _toDouble(dynamic v) => v is num ? v.toDouble() : null;
}

/// The attendance and checklist breakdown of a site manager's score: the
/// `attendance` and `checklist` groups of an `sm_scorecards` row.
class SmDetails {
  /// Attendance and punctuality together.
  final ScorePart attendance;
  final ScorePart attendanceScore;

  /// The four punctuality checks together.
  final ScorePart punctuality;
  final ScorePart markedIn;
  final ScorePart markedOut;
  final ScorePart atSiteIn;
  final ScorePart atSiteOut;

  /// Fill rate and quality together.
  final ScorePart checklist;
  final ScorePart fillRate;
  final ScorePart quality;

  const SmDetails({
    this.attendance = const ScorePart(),
    this.attendanceScore = const ScorePart(),
    this.punctuality = const ScorePart(),
    this.markedIn = const ScorePart(),
    this.markedOut = const ScorePart(),
    this.atSiteIn = const ScorePart(),
    this.atSiteOut = const ScorePart(),
    this.checklist = const ScorePart(),
    this.fillRate = const ScorePart(),
    this.quality = const ScorePart(),
  });

  factory SmDetails.fromJson(
    Map<String, dynamic> attendance,
    Map<String, dynamic> checklist,
  ) {
    // The punctuality checks arrive as a list, each naming its `param`.
    final rawChecks = attendance['checks'];
    final checks = <String, ScorePart>{
      if (rawChecks is List)
        for (final check in rawChecks.whereType<Map>())
          '${check['param']}': ScorePart.fromJson(check),
    };
    ScorePart check(String param) => checks[param] ?? const ScorePart();

    return SmDetails(
      attendance: ScorePart.fromJson(attendance),
      attendanceScore: ScorePart.fromJson(attendance['attendance']),
      punctuality: ScorePart.fromJson(attendance['punctuality']),
      markedIn: check('punctuality_checkin_time'),
      markedOut: check('punctuality_checkout_time'),
      atSiteIn: check('punctuality_checkin_location'),
      atSiteOut: check('punctuality_checkout_location'),
      checklist: ScorePart.fromJson(checklist),
      fillRate: ScorePart.fromJson(checklist['fill_rate']),
      quality: ScorePart.fromJson(checklist['quality_score']),
    );
  }
}
