import 'package:equatable/equatable.dart';

import 'document_category.dart';
import 'documents_summary.dart';

/// One page of the documents table: the tiles' filters plus the category tab,
/// the search box and paging.
class DocumentsRequestParams extends Equatable {
  /// The API takes a search only from this many characters.
  static const int minSearchLength = 3;

  /// The city, company, cafeteria and vendor picked, as the tiles send them,
  /// so the table lists the documents the tiles count.
  final DocumentsSummaryRequestParams filters;
  final DocumentCategory category;
  final int page;
  final int limit;
  final String searchText;

  const DocumentsRequestParams({
    this.filters = const DocumentsSummaryRequestParams(),
    this.category = DocumentCategory.all,
    this.page = 1,
    this.limit = 10,
    this.searchText = '',
  });

  DocumentsRequestParams copyWith({
    DocumentsSummaryRequestParams? filters,
    DocumentCategory? category,
    int? page,
    int? limit,
    String? searchText,
  }) {
    return DocumentsRequestParams(
      filters: filters ?? this.filters,
      category: category ?? this.category,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      searchText: searchText ?? this.searchText,
    );
  }

  Map<String, dynamic> toJson() {
    final type = category.apiValue;
    final search = searchText.trim();

    return {
      ...filters.toJson(),
      if (type != null) 'document_type': type,
      if (search.length >= minSearchLength) 'search_text': search,
      'page': page,
      'limit': limit,
    };
  }

  @override
  List<Object?> get props => [filters, category, page, limit, searchText];
}
