
class AttendanceBreakdownRequestParams {
  final String dateFilter;
  final List<String> cityIds;
  final List<String> companyIds;
  final List<String> locationIds;
  static const groupByOptions = [
    'cafeteria',
    'site_manager',
    'area_manager',
  ];
  final String groupBy;
  final String bucket;
  final String sortBy;
  final String sortDir;
  final bool split;

  const AttendanceBreakdownRequestParams({
    this.dateFilter = 'last_month',
    this.cityIds = const [],
    this.companyIds = const [],
    this.locationIds = const [],
    required this.groupBy,
    this.bucket = 'top',
    this.sortBy = 'attendance',
    this.sortDir = 'asc',
    this.split = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'date_filter': dateFilter,
      'city_ids': cityIds,
      'company_ids': companyIds,
      'location_ids': locationIds,
      'group_by': groupBy,
      'bucket': bucket,
      'sort_by': sortBy,
      'sort_dir': sortDir,
      'split': split,
    };
  }

  AttendanceBreakdownRequestParams copyWith({
    String? dateFilter,
    List<String>? cityIds,
    List<String>? companyIds,
    List<String>? locationIds,
    String? groupBy,
    String? bucket,
    String? sortBy,
    String? sortDir,
    bool? split,
  }) {
    return AttendanceBreakdownRequestParams(
      dateFilter: dateFilter ?? this.dateFilter,
      cityIds: cityIds ?? this.cityIds,
      companyIds: companyIds ?? this.companyIds,
      locationIds: locationIds ?? this.locationIds,
      groupBy: groupBy ?? this.groupBy,
      bucket: bucket ?? this.bucket,
      sortBy: sortBy ?? this.sortBy,
      sortDir: sortDir ?? this.sortDir,
      split: split ?? this.split,
    );
  }
}
