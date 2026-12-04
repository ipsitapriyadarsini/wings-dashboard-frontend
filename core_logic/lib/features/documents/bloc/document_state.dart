import 'package:core_flutter/core/network/failure/failure.dart';
import 'package:core_logic/features/documents/model/documents_summary.dart';
import 'package:equatable/equatable.dart';

import '../model/document_category.dart';
import '../model/document_entry.dart';
import '../model/document_type_count.dart';
import '../model/document_request_params.dart';
import '../shared/model/page_context.dart';

enum DocumentsStatus { initial, loading, tableLoading, success, error }

class DocumentsState extends Equatable {
  final DocumentsStatus status;
  final Failure? failure;
  final List<DocumentEntry> currentPageEntries;
  final List<DocumentEntry> allPageEntries;
  final DocumentsRequestParams params;
  final PageContext pageContext;
  final String searchQuery;
  final DocumentCategory category;
  final DocumentTypeCounts typeCounts;

  /// The tile counts; all missing until the summary API answers.
  final DocumentsSummary summary;
  final bool summaryLoading;
  final Failure? summaryFailure;

  const DocumentsState({
    this.status = DocumentsStatus.initial,
    this.failure,
    this.currentPageEntries = const [],
    this.allPageEntries = const [],
    this.params = const DocumentsRequestParams(),
    this.pageContext = const PageContext(),
    this.searchQuery = '',
    this.category = DocumentCategory.all,
    this.typeCounts = DocumentTypeCounts.empty,
    this.summary = DocumentsSummary.empty,
    this.summaryLoading = false,
    this.summaryFailure,
  });

  bool get isFilterApplied =>
      params.companyIds.isNotEmpty ||
      params.cityIds.isNotEmpty ||
      params.vendorIds.isNotEmpty ||
      params.cafeteriaIds.isNotEmpty ||
      params.startDate.isNotEmpty ||
      searchQuery.trim().length > 2 ||
      category != DocumentCategory.all;

  DocumentsState copyWith({
    DocumentsStatus? status,
    Failure? failure,
    bool clearFailure = false,
    List<DocumentEntry>? currentPageEntries,
    List<DocumentEntry>? allPageEntries,
    DocumentsRequestParams? params,
    PageContext? pageContext,
    String? searchQuery,
    DocumentCategory? category,
    DocumentTypeCounts? typeCounts,
    DocumentsSummary? summary,
    bool? summaryLoading,
    Failure? summaryFailure,
    bool clearSummaryFailure = false,
  }) {
    return DocumentsState(
      status: status ?? this.status,
      failure: clearFailure ? null : (failure ?? this.failure),
      currentPageEntries: currentPageEntries ?? this.currentPageEntries,
      allPageEntries: allPageEntries ?? this.allPageEntries,
      params: params ?? this.params,
      pageContext: pageContext ?? this.pageContext,
      searchQuery: searchQuery ?? this.searchQuery,
      category: category ?? this.category,
      typeCounts: typeCounts ?? this.typeCounts,
      summary: summary ?? this.summary,
      summaryLoading: summaryLoading ?? this.summaryLoading,
      summaryFailure:
          clearSummaryFailure ? null : summaryFailure ?? this.summaryFailure,
    );
  }

  @override
  List<Object?> get props => [
        status,
        failure,
        currentPageEntries,
        allPageEntries,
        params,
        pageContext,
        searchQuery,
        category,
        typeCounts,
        summary,
        summaryLoading,
        summaryFailure,
      ];
}
