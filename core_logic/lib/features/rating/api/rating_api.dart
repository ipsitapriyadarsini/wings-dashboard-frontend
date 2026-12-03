import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/network_manager.dart';

import '../../../url_constants/url_constants.dart';
import '../../filters/model/date_filter_params.dart';
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/utils/selected_filter_ids.dart';
import '../model/feedback_distribution.dart';
import '../model/rating_insights.dart';

/// The filters every rating API takes: the top-bar date range and the picked
/// cities, companies and cafeterias.
class RatingFilters {
  /// The top-bar date range. Without one the API uses yesterday.
  final DateFilterParams date;

  /// Empty means no restriction.
  final List<String> cityIds;
  final List<String> companyIds;
  final List<String> locationIds;

  const RatingFilters({
    this.date = const DateFilterParams(),
    this.cityIds = const [],
    this.companyIds = const [],
    this.locationIds = const [],
  });

  factory RatingFilters.fromFilter(SelectedFilter filter) {
    return RatingFilters(
      date: DateFilterParams.fromFilter(filter),
      cityIds: filter.cityIds,
      companyIds: filter.companyIds,
      locationIds: filter.locationIds,
    );
  }

  Map<String, dynamic> toJson() => {
        ...date.toJson(),
        if (cityIds.isNotEmpty) 'city_id': cityIds,
        if (companyIds.isNotEmpty) 'company_id': companyIds,
        if (locationIds.isNotEmpty) 'location_id': locationIds,
      };
}

/// The rating screen's APIs. Each returns null when the request fails.
class RatingApi {
  const RatingApi._();

  static Future<RatingSummary?> fetchSummary(RatingFilters filters) => _post(
      URLConstants.wingsRatingSummary, filters.toJson(), RatingSummary.fromJson);

  static Future<FeedbackDistribution?> fetchDistribution(
          RatingFilters filters) =>
      _post(URLConstants.wingsRatingDistribution, filters.toJson(),
          FeedbackDistribution.fromJson);

  static Future<List<RatingIssue>?> fetchIssues(RatingFilters filters) => _post(
      URLConstants.wingsRatingIssues,
      filters.toJson(),
      RatingIssue.listFromJson);

  /// The ten best ([top]) or worst rated cafeterias or vendors.
  static Future<RatingRanking?> fetchRankings(
    RatingFilters filters, {
    required bool byCafeteria,
    required bool top,
  }) =>
      _post(
        URLConstants.wingsRatingRankings,
        {
          ...filters.toJson(),
          'group_by': byCafeteria ? 'cafeteria' : 'vendor',
          'bucket': top ? 'top' : 'bottom',
        },
        RatingRanking.fromJson,
      );

  static Future<T?> _post<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic> json) parse,
  ) async {
    final result = await NetworkManager.getInstance()
        .request(path, RequestMethod.post, data: body);
    return result.fold(
      (_) => null,
      (res) {
        final data = res.response.data;
        return parse(
          data is Map<String, dynamic> ? data : <String, dynamic>{},
        );
      },
    );
  }
}
