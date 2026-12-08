import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/utils/selected_filter_ids.dart';

/// The cities, companies and cafeterias picked in the Dashboard's filter, as
/// its three APIs (cafe_score, metrics_tiles, insights) take them. An empty
/// list means no restriction.
class DashboardScope {
  final List<String> cityIds;
  final List<String> companyIds;
  final List<String> locationIds;

  const DashboardScope({
    this.cityIds = const [],
    this.companyIds = const [],
    this.locationIds = const [],
  });

  factory DashboardScope.fromFilter(SelectedFilter filter) => DashboardScope(
        cityIds: filter.cityIds,
        companyIds: filter.companyIds,
        locationIds: filter.locationIds,
      );

  Map<String, dynamic> toJson() => {
        if (cityIds.isNotEmpty) 'city_id': cityIds,
        if (companyIds.isNotEmpty) 'company_id': companyIds,
        if (locationIds.isNotEmpty) 'location_id': locationIds,
      };
}
