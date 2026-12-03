import 'document_category.dart';

class DocumentTypeCounts {
  final int compliance;
  final int foodSafety;
  final int business;
  final int itSecurity;
  final int policies;

  /// Null when the list has no incident documents; the API then leaves the
  /// count out.
  final int? incident;

  const DocumentTypeCounts({
    this.compliance = 0,
    this.foodSafety = 0,
    this.business = 0,
    this.itSecurity = 0,
    this.policies = 0,
    this.incident,
  });

  static const DocumentTypeCounts empty = DocumentTypeCounts();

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

  factory DocumentTypeCounts.fromJson(Map<String, dynamic> json) {
    return DocumentTypeCounts(
      compliance: _toInt(json['clra']) ?? 0,
      foodSafety: _toInt(json['food_safety']) ?? 0,
      business: _toInt(json['business']) ?? 0,
      itSecurity: _toInt(json['it_security']) ?? 0,
      policies: _toInt(json['ciso_policies']) ?? 0,
      incident: _toInt(json['incident']),
    );
  }

  static int? _toInt(Object? value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
