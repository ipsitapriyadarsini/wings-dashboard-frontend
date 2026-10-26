import 'document_category.dart';

class DocumentTypeCounts {
  final int compliance;
  final int foodSafety;
  final int business;
  final int itSecurity;
  final int policies;

  const DocumentTypeCounts({
    this.compliance = 0,
    this.foodSafety = 0,
    this.business = 0,
    this.itSecurity = 0,
    this.policies = 0,
  });

  static const DocumentTypeCounts empty = DocumentTypeCounts();

  int get all => compliance + foodSafety + business + itSecurity + policies;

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
    }
  }

  factory DocumentTypeCounts.fromJson(Map<String, dynamic> json) {
    return DocumentTypeCounts(
      compliance: json['clra'],
      foodSafety: json['food_safety'],
      business: json['business'],
      itSecurity: json['it_security'],
      policies: json['ciso_policies'],
    );
  }
}
