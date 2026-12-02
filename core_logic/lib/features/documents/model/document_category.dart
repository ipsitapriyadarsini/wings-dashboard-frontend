enum DocumentCategory {
  all,
  compliance,
  foodSafety,
  business,
  itSecurity,
  policies,

  /// Offered only while the list has incident documents.
  incident,
}

extension DocumentCategoryExtension on DocumentCategory {
  String? get apiValue {
    switch (this) {
      case DocumentCategory.all:
        return null;
      case DocumentCategory.compliance:
        return 'clra';
      case DocumentCategory.foodSafety:
        return 'food_safety';
      case DocumentCategory.business:
        return 'business';
      case DocumentCategory.itSecurity:
        return 'it_security';
      case DocumentCategory.policies:
        return 'ciso_policies';
      case DocumentCategory.incident:
        return 'incident';
    }
  }

  String get labelKey {
    switch (this) {
      case DocumentCategory.all:
        return 'documents_category_all';
      case DocumentCategory.compliance:
        return 'documents_category_compliance';
      case DocumentCategory.foodSafety:
        return 'documents_category_food_safety';
      case DocumentCategory.business:
        return 'documents_category_business';
      case DocumentCategory.itSecurity:
        return 'documents_category_it_security';
      case DocumentCategory.policies:
        return 'documents_category_policies';
      case DocumentCategory.incident:
        return 'documents_category_incident';
    }
  }

  static DocumentCategory fromValue(String? value) {
    switch (value) {
      case 'clra':
        return DocumentCategory.compliance;
      case 'food_safety':
        return DocumentCategory.foodSafety;
      case 'business':
        return DocumentCategory.business;
      case 'it_security':
        return DocumentCategory.itSecurity;
      case 'ciso_policies':
        return DocumentCategory.policies;
      case 'incident':
        return DocumentCategory.incident;
      default:
        return DocumentCategory.all;
    }
  }
}
