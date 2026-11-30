/// The `wings/checklist_summary` API: headline numbers for the period.
class ChecklistSummary {
  int totalChecklists = 0;
  double? completionPct;
  double? fillRatePct;
  double? qualityPct;

  String? totalChecklistsLabel;
  String? completionLabel;
  String? fillRateLabel;
  String? qualityLabel;

  ChecklistSummary();

  ChecklistSummary.fromJson(Map<String, dynamic> json) {
    if (json['data'] is! Map<String, dynamic>) return;
    final data = json['data'] as Map<String, dynamic>;

    final labels = data['labels'] is Map<String, dynamic>
        ? data['labels'] as Map<String, dynamic>
        : json['labels'] is Map<String, dynamic>
            ? json['labels'] as Map<String, dynamic>
            : const <String, dynamic>{};
    String? label(String key) {
      final value = labels[key];
      return value is String && value.trim().isNotEmpty ? value.trim() : null;
    }

    totalChecklistsLabel = label('total_checklists');
    completionLabel = label('completion_pct');
    fillRateLabel = label('fill_rate_pct');
    qualityLabel = label('quality_pct');

    if (data['total_checklists'] is num) {
      totalChecklists = (data['total_checklists'] as num).toInt();
    }
    if (data['completion_pct'] is num) {
      completionPct = (data['completion_pct'] as num).toDouble();
    }
    if (data['fill_rate_pct'] is num) {
      fillRatePct = (data['fill_rate_pct'] as num).toDouble();
    }
    if (data['quality_pct'] is num) {
      qualityPct = (data['quality_pct'] as num).toDouble();
    }
  }
}
