class PageContext {
  final int page;
  final int totalPages;
  final bool hasMorePage;
  final int totalCount;

  const PageContext({
    this.page = 1,
    this.totalPages = 1,
    this.hasMorePage = false,
    this.totalCount = 0,
  });

  factory PageContext.fromJson(Map<String, dynamic> json) {
    return PageContext(
      page: _toInt(json['page']) ?? 1,
      totalPages: _toInt(json['totalPages']) ?? 1,
      hasMorePage: json['hasMorePage'] == true,
      totalCount: _toInt(json['totalCount']) ?? 0,
    );
  }

  PageContext copyWith({
    int? page,
    int? totalPages,
    bool? hasMorePage,
    int? totalCount,
  }) {
    return PageContext(
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      hasMorePage: hasMorePage ?? this.hasMorePage,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}
