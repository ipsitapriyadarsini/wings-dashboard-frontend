import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/utils/selected_filter_ids.dart';

/// The filters every attendance API takes: the top-bar date range and the
/// picked cities, companies and cafeterias.
class AttendanceSummaryRequestParams {
  /// A top-bar range key, e.g. `last_month`. Null leaves it to the API, which
  /// uses yesterday.
  final String? dateFilter;

  /// Empty means no restriction.
  final List<String> cityIds;
  final List<String> companyIds;
  final List<String> locationIds;

  const AttendanceSummaryRequestParams({
    this.dateFilter,
    this.cityIds = const [],
    this.companyIds = const [],
    this.locationIds = const [],
  });

  factory AttendanceSummaryRequestParams.fromFilter(SelectedFilter filter) {
    return AttendanceSummaryRequestParams(
      dateFilter: filter.selectedDateFilterKey,
      cityIds: filter.cityIds,
      companyIds: filter.companyIds,
      locationIds: filter.locationIds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (dateFilter != null) 'date_filter': dateFilter,
      if (cityIds.isNotEmpty) 'city_id': cityIds,
      if (companyIds.isNotEmpty) 'company_id': companyIds,
      if (locationIds.isNotEmpty) 'location_id': locationIds,
    };
  }
}
