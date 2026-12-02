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

class ApplyDocumentsFilter extends DocumentsEvent {
  final List<int> companyIds;
  final List<int> cityIds;
  final List<int> vendorIds;
  final List<int> cafeteriaIds;
  final String startDate;
  final String endDate;

  ApplyDocumentsFilter({
    required this.companyIds,
    required this.cityIds,
    required this.vendorIds,
    required this.cafeteriaIds,
    required this.startDate,
    required this.endDate,
  });
}

class LoadNextDocumentsPageMobile extends DocumentsEvent {}

/// Loads the tile counts for the picked filters.
class LoadDocumentsSummary extends DocumentsEvent {
  final DocumentsSummaryRequestParams params;

  LoadDocumentsSummary({
    this.params = const DocumentsSummaryRequestParams(),
  });
}
