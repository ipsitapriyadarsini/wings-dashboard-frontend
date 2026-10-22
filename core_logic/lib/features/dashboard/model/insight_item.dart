/// The kind of gap an insight points at. Also the filter chips' categories.
enum InsightType {
  checklistFillGap('checklist_fill_gap'),
  checklistQualityGap('checklist_quality_gap'),
  attendanceGap('attendance_gap'),
  punctualityGap('punctuality_gap');

  /// Key of the label in the strings file.
  final String labelKey;

  const InsightType(this.labelKey);
}

class InsightItem {
  final String cafeteriaName;
  final String city;
  final String description;
  final InsightType type;

  const InsightItem({
    required this.cafeteriaName,
    required this.city,
    required this.description,
    required this.type,
  });
}
