import '../../filters/model/date_filter_params.dart';
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/utils/selected_filter_ids.dart';

/// The filters every attendance API takes: the top-bar date range and the
/// picked cities, companies and cafeterias.
class AttendanceSummaryRequestParams {
  /// The top-bar date range. Without one the API uses yesterday.
  final DateFilterParams date;

  /// Empty means no restriction.
  final List<String> cityIds;
  final List<String> companyIds;
  final List<String> locationIds;

  const AttendanceSummaryRequestParams({
    this.date = const DateFilterParams(),
    this.cityIds = const [],
    this.companyIds = const [],
    this.locationIds = const [],
  });

  factory AttendanceSummaryRequestParams.fromFilter(SelectedFilter filter) {
    return AttendanceSummaryRequestParams(
      date: DateFilterParams.fromFilter(filter),
      cityIds: filter.cityIds,
      companyIds: filter.companyIds,
      locationIds: filter.locationIds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      ...date.toJson(),
      if (cityIds.isNotEmpty) 'city_id': cityIds,
      if (companyIds.isNotEmpty) 'company_id': companyIds,
      if (locationIds.isNotEmpty) 'location_id': locationIds,
    };
  }
}
