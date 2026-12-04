import 'package:core_logic/features/documents/shared/model/page_context.dart';
import 'document_entry.dart';

/// One page of the documents table, as the `documents_list` API sends it.
class DocumentResponse {
  final List<DocumentEntry> documents;
  final PageContext pageContext;

  const DocumentResponse({
    required this.documents,
    this.pageContext = const PageContext(),
  });

  factory DocumentResponse.fromJson(dynamic json) {
    final data = json is Map ? json['data'] : null;
    if (data is! Map) return const DocumentResponse(documents: []);

    final documents = data['documents'];

    return DocumentResponse(
      documents: [
        if (documents is List)
          for (final item in documents)
            if (item is Map<String, dynamic>) DocumentEntry.fromJson(item),
      ],
      pageContext: PageContext.fromJson(data),
    );
  }
}
