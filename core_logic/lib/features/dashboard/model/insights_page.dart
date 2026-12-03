import 'insight_item.dart';

/// One page of the `wings/insights` API.
class InsightsPage {
  final List<InsightItem> items;

  /// Insights per gap type across all pages, for the filter chips.
  final Map<InsightType, int> countsByType;

  /// Insights across all gap types.
  final int allCount;

  /// Insights matching the requested gap, across all pages.
  final int total;

  /// False when the API withholds insights for the selection; see
  /// [hiddenReason].
  final bool visible;
  final String? hiddenReason;

  const InsightsPage({
    required this.items,
    required this.countsByType,
    required this.allCount,
    required this.total,
    required this.visible,
    required this.hiddenReason,
  });

  factory InsightsPage.fromJson(Map<String, dynamic> json) {
    final data = _map(json['data']);
    final counts = _map(data['counts']);

    final items = <InsightItem>[];
    for (final raw in data['rows'] is List ? data['rows'] as List : const []) {
      final row = _map(raw);
      final type = InsightType.fromApiKey(row['gap']?.toString());
      if (type == null) continue;
      final label = row['gap_label']?.toString().trim() ?? '';
      items.add(InsightItem(
        cafeteriaName: row['name']?.toString() ?? '',
        city: row['city']?.toString() ?? '',
        description: row['content']?.toString() ?? '',
        type: type,
        label: label.isEmpty ? null : label,
      ));
    }

    return InsightsPage(
      items: items,
      countsByType: {
        for (final type in InsightType.values)
          type: _toInt(counts[type.apiKey]),
      },
      allCount: _toInt(counts['all']),
      total: _toInt(data['total']),
      visible: data['visible'] != false,
      hiddenReason: data['hidden_reason']?.toString(),
    );
  }

  static Map<String, dynamic> _map(dynamic v) =>
      v is Map ? v.cast<String, dynamic>() : <String, dynamic>{};

  static int _toInt(dynamic v) => v is num ? v.toInt() : 0;
}
