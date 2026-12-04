/// Where a page sits in a paged list.
class PageContext {
  final int page;
  final int totalPages;
  final bool hasMorePage;

  const PageContext({
    this.page = 1,
    this.totalPages = 1,
    this.hasMorePage = false,
  });

  /// From a list API's reply: `page`, `total_pages` and `has_more_pages`.
  factory PageContext.fromJson(Map<dynamic, dynamic> json) {
    return PageContext(
      page: _toInt(json['page']) ?? 1,
      totalPages: _toInt(json['total_pages']) ?? 1,
      hasMorePage: json['has_more_pages'] == true,
    );
  }

  PageContext copyWith({
    int? page,
    int? totalPages,
    bool? hasMorePage,
  }) {
    return PageContext(
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      hasMorePage: hasMorePage ?? this.hasMorePage,
    );
  }
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}
