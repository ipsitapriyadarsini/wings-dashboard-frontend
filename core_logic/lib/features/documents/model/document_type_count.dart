import 'package:equatable/equatable.dart';

import 'document_category.dart';

/// How many documents each category tab holds.
class DocumentTypeCounts extends Equatable {
  final int compliance;
  final int foodSafety;
  final int business;
  final int itSecurity;
  final int policies;

  /// Null when there are no incident documents; the Incident tab is then
  /// left out.
  final int? incident;

  const DocumentTypeCounts({
    this.compliance = 0,
    this.foodSafety = 0,
    this.business = 0,
    this.itSecurity = 0,
    this.policies = 0,
    this.incident,
  });

  bool get hasIncident => incident != null;

  int get all =>
      compliance +
      foodSafety +
      business +
      itSecurity +
      policies +
      (incident ?? 0);

  int countFor(DocumentCategory category) {
    switch (category) {
      case DocumentCategory.all:
        return all;
      case DocumentCategory.compliance:
        return compliance;
      case DocumentCategory.foodSafety:
        return foodSafety;
      case DocumentCategory.business:
        return business;
      case DocumentCategory.itSecurity:
        return itSecurity;
      case DocumentCategory.policies:
        return policies;
      case DocumentCategory.incident:
        return incident ?? 0;
    }
  }

  /// From the summary API's `by_type`: one `{type, total_documents}` entry
  /// per document type, with 0 for a type that has no document.
  factory DocumentTypeCounts.fromByType(List<dynamic> byType) {
    final counts = <DocumentCategory, int>{};
    for (final entry in byType) {
      if (entry is! Map) continue;
      final category =
          DocumentCategoryExtension.fromValue(entry['type']?.toString());
      if (category == DocumentCategory.all) continue;
      counts[category] = _toInt(entry['total_documents']) ?? 0;
    }

    final incidents = counts[DocumentCategory.incident] ?? 0;

    return DocumentTypeCounts(
      compliance: counts[DocumentCategory.compliance] ?? 0,
      foodSafety: counts[DocumentCategory.foodSafety] ?? 0,
      business: counts[DocumentCategory.business] ?? 0,
      itSecurity: counts[DocumentCategory.itSecurity] ?? 0,
      policies: counts[DocumentCategory.policies] ?? 0,
      incident: incidents > 0 ? incidents : null,
    );
  }

  static int? _toInt(Object? value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  @override
  List<Object?> get props =>
      [compliance, foodSafety, business, itSecurity, policies, incident];
}
