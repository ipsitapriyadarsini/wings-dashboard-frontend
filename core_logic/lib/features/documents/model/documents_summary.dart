import 'package:equatable/equatable.dart';

import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/utils/selected_filter_ids.dart';
import 'document_type_count.dart';

/// The filters of the documents APIs: the summary takes them as they are, the
/// list adds its own to them. An empty list means no restriction.
class DocumentsSummaryRequestParams extends Equatable {
  final List<String> cityIds;
  final List<String> companyIds;
  final List<String> locationIds;
  final List<String> vendorIds;

  const DocumentsSummaryRequestParams({
    this.cityIds = const [],
    this.companyIds = const [],
    this.locationIds = const [],
    this.vendorIds = const [],
  });

  factory DocumentsSummaryRequestParams.fromFilter(SelectedFilter filter) {
    return DocumentsSummaryRequestParams(
      cityIds: filter.cityIds,
      companyIds: filter.companyIds,
      locationIds: filter.locationIds,
      vendorIds: filter.vendorIds,
    );
  }

  /// Whether nothing is picked, so every document in the user's scope shows.
  bool get isEmpty =>
      cityIds.isEmpty &&
      companyIds.isEmpty &&
      locationIds.isEmpty &&
      vendorIds.isEmpty;

  Map<String, dynamic> toJson() {
    return {
      if (cityIds.isNotEmpty) 'city_id': cityIds,
      if (companyIds.isNotEmpty) 'company_id': companyIds,
      if (locationIds.isNotEmpty) 'location_id': locationIds,
      if (vendorIds.isNotEmpty) 'vendor_id': vendorIds,
    };
  }

  @override
  List<Object?> get props => [cityIds, companyIds, locationIds, vendorIds];
}

/// The document counts shown in the tiles at the top of the page. A count is
/// null until the API has answered.
class DocumentsSummary extends Equatable {
  final int? total;

  /// Not expired yet; includes the ones expiring soon.
  final int? compliant;
  final int? expired;
  final int? expiringSoon;

  /// How many documents each category tab holds; null until the API has
  /// answered.
  final DocumentTypeCounts? typeCounts;

  /// Display names for the counts, e.g. `expired` -> "Expired Documents".
  final Map<String, String> labels;

  const DocumentsSummary({
    this.total,
    this.compliant,
    this.expired,
    this.expiringSoon,
    this.typeCounts,
    this.labels = const {},
  });

  static const DocumentsSummary empty = DocumentsSummary();

  String label(String key, String fallback) {
    final value = labels[key];
    return value == null || value.isEmpty ? fallback : value;
  }

  factory DocumentsSummary.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final map = data is Map ? data : const {};
    final labels = map['labels'];
    final byType = map['by_type'];

    int? count(String key) {
      final value = map[key];
      return value is num ? value.toInt() : null;
    }

    return DocumentsSummary(
      total: count('total_documents'),
      compliant: count('compliant'),
      expired: count('expired'),
      expiringSoon: count('expiring_soon'),
      typeCounts: byType is List ? DocumentTypeCounts.fromByType(byType) : null,
      labels: {
        if (labels is Map)
          for (final entry in labels.entries) '${entry.key}': '${entry.value}',
      },
    );
  }

  @override
  List<Object?> get props =>
      [total, compliant, expired, expiringSoon, typeCounts, labels];
}
