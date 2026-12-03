import 'package:core_logic/features/documents/model/document_type_count.dart';
import 'package:core_logic/features/documents/shared/model/page_context.dart';
import 'document_entry.dart';

class DocumentResponse {
  final List<DocumentEntry> documents;
  final PageContext? pageContext;
  final DocumentTypeCounts? typeCounts;

  const DocumentResponse({
    required this.documents,
    this.pageContext,
    this.typeCounts,
  });

  factory DocumentResponse.fromJson(dynamic json) {
    if (json is List) {
      return DocumentResponse(documents: _parseDocuments(json));
    }

    final map = json as Map<String, dynamic>;
    final data = map['data'] is List ? map['data'] as List : const [];
    final rawPageContext = map['pageContext'];
    final rawTypeCounts = map['typeCounts'];

    return DocumentResponse(
      documents: _parseDocuments(data),
      pageContext: rawPageContext is Map<String, dynamic>
          ? PageContext.fromJson(rawPageContext)
          : null,
      typeCounts: rawTypeCounts is Map<String, dynamic>
          ? DocumentTypeCounts.fromJson(rawTypeCounts)
          : null,
    );
  }

  static List<DocumentEntry> _parseDocuments(List data) {
    return [
      for (final item in data)
        DocumentEntry.fromJson(item as Map<String, dynamic>),
    ];
  }
}
