
class AttendanceSummaryRequestParams {
  final String dateFilter;
  final List<String> cityIds;
  final List<String> companyIds;
  final List<String> locationIds;

  const AttendanceSummaryRequestParams({
    this.dateFilter = 'last_month',
    this.cityIds = const [],
    this.companyIds = const [],
    this.locationIds = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'date_filter': dateFilter,
      'city_ids': cityIds,
      'company_ids': companyIds,
      'location_ids': locationIds,
    };
  }
}
