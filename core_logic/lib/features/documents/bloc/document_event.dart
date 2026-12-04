import '../model/document_category.dart';
import 'package:core_logic/features/documents/model/documents_summary.dart';

sealed class DocumentsEvent {}

class LoadDocuments extends DocumentsEvent {
  final bool fullScreen;
  final String? searchText;

  LoadDocuments({this.fullScreen = true, this.searchText});
}

class RetryDocuments extends DocumentsEvent {}

class ChangeDocumentsCategory extends DocumentsEvent {
  final DocumentCategory category;
  ChangeDocumentsCategory(this.category);
}

class ChangeDocumentsPage extends DocumentsEvent {
  final int page;
  ChangeDocumentsPage(this.page);
}

class ChangeDocumentsPageSize extends DocumentsEvent {
  final int pageSize;
  ChangeDocumentsPageSize(this.pageSize);
}

/// Shows the table for the filters picked in the chips.
class ApplyDocumentsFilter extends DocumentsEvent {
  final DocumentsSummaryRequestParams filters;

  ApplyDocumentsFilter(this.filters);
}

class LoadNextDocumentsPageMobile extends DocumentsEvent {}

/// Loads the tile counts for the picked filters.
class LoadDocumentsSummary extends DocumentsEvent {
  final DocumentsSummaryRequestParams params;

  LoadDocumentsSummary({
    this.params = const DocumentsSummaryRequestParams(),
  });
}
