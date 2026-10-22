import 'package:equatable/equatable.dart';

import 'document_category.dart';

class DocumentsRequestParams extends Equatable {
  final List<int> companyIds;
  final List<int> vendorIds;
  final List<int> cafeteriaIds;
  final DocumentCategory category;
  final bool onlyActive;
  final int page;
  final int limit;
  final String searchText;

  const DocumentsRequestParams({
    this.companyIds = const [],
    this.vendorIds = const [],
    this.cafeteriaIds = const [],
    this.category = DocumentCategory.all,
    this.onlyActive = false,
    this.page = 1,
    this.limit = 10,
    this.searchText = '',
  });

  DocumentsRequestParams copyWith({
    List<int>? companyIds,
    List<int>? vendorIds,
    List<int>? cafeteriaIds,
    DocumentCategory? category,
    bool? onlyActive,
    int? page,
    int? limit,
    String? searchText,
  }) {
    return DocumentsRequestParams(
      companyIds: companyIds ?? this.companyIds,
      vendorIds: vendorIds ?? this.vendorIds,
      cafeteriaIds: cafeteriaIds ?? this.cafeteriaIds,
      category: category ?? this.category,
      onlyActive: onlyActive ?? this.onlyActive,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      searchText: searchText ?? this.searchText,
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'location_ids': cafeteriaIds,
      'vendor_ids': vendorIds,
      'company_ids': companyIds,
      'only_active': onlyActive,
      'document_type': category.apiValue,
      'page': page,
      'limit': limit,
    };
    final trimmedSearch = searchText.trim();
    if (trimmedSearch.isNotEmpty) {
      data['search_text'] = trimmedSearch;
    }
    return data;
  }

  @override
  List<Object?> get props => [
        companyIds,
        vendorIds,
        cafeteriaIds,
        category,
        onlyActive,
        page,
        limit,
        searchText,
      ];
}
