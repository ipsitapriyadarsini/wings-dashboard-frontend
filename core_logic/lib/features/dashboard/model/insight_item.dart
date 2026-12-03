/// The kind of gap an insight points at. Also the filter chips' categories.
enum InsightType {
  checklistFillGap('checklist_fill_gap', 'checklist_fill'),
  checklistQualityGap('checklist_quality_gap', 'checklist_quality'),
  attendanceGap('attendance_gap', 'attendance'),
  punctualityGap('punctuality_gap', 'punctuality');

  /// Key of the label in the strings file.
  final String labelKey;

  /// The gap's name in the insights API (`gap` request field, `counts` keys).
  final String apiKey;

  const InsightType(this.labelKey, this.apiKey);

  static InsightType? fromApiKey(String? key) {
    for (final type in values) {
      if (type.apiKey == key) return type;
    }
    return null;
  }
}

class InsightItem {
  final String cafeteriaName;
  final String city;
  final String description;
  final InsightType type;

  /// The API's name for the gap (`gap_label`); null when it sends none.
  final String? label;

  const InsightItem({
    required this.cafeteriaName,
    required this.city,
    required this.description,
    required this.type,
    this.label,
  });
}
