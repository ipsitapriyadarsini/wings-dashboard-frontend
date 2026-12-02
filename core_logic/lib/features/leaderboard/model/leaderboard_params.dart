class LeaderboardRequestParams {
  final String? dateFilter;
  final int? page;
  final int? limit;

  const LeaderboardRequestParams({
    this.dateFilter,
    this.page,
    this.limit,
  });

  Map<String, dynamic> toJson() {
    return {
      if (dateFilter != null) 'date_filter': dateFilter,
      if (page != null) 'page': page,
      if (limit != null) 'limit': limit,
    };
  }
}