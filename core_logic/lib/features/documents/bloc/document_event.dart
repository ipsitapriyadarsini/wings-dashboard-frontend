import '../model/document_category.dart';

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
  final List<int> vendorIds;
  final List<int> cafeteriaIds;

  ApplyDocumentsFilter({
    required this.companyIds,
    required this.vendorIds,
    required this.cafeteriaIds,
  });
}

class LoadNextDocumentsPageMobile extends DocumentsEvent {}
