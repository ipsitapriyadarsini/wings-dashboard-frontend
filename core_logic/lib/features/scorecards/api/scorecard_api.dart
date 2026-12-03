import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/network_manager.dart';

import '../../../url_constants/url_constants.dart';
import '../../filters/model/date_filter_params.dart';
import '../model/scorecard.dart';

/// The cities, companies and cafeterias picked in the filter. An empty list
/// means no restriction.
class ScorecardScope {
  final List<String> cityIds;
  final List<String> companyIds;
  final List<String> locationIds;

  const ScorecardScope({
    this.cityIds = const [],
    this.companyIds = const [],
    this.locationIds = const [],
  });

  Map<String, dynamic> toJson() => {
        if (cityIds.isNotEmpty) 'city_id': cityIds,
        if (companyIds.isNotEmpty) 'company_id': companyIds,
        if (locationIds.isNotEmpty) 'location_id': locationIds,
      };
}

/// The scorecard list APIs. [page] is 1-based. Each returns null when the
/// request fails.
class ScorecardApi {
  const ScorecardApi._();

  /// [date] is one of the score card's own ranges, or a custom range of
  /// whole weeks or whole months; not a top-bar range.
  static Future<ScorecardPage?> fetchCafeterias({
    required DateFilterParams date,
    required int page,
    required int limit,
    ScorecardScope scope = const ScorecardScope(),
  }) =>
      _post(URLConstants.wingsCafeScorecards, {
        ...date.toJson(),
        'page': page,
        'limit': limit,
        'sort': 'desc',
        ...scope.toJson(),
      });

  /// Takes no date: the SM score is always the rolling cumulative.
  static Future<ScorecardPage?> fetchSiteManagers({
    required int page,
    required int limit,
    ScorecardScope scope = const ScorecardScope(),
  }) =>
      _post(URLConstants.wingsSmScorecards, {
        'page': page,
        'limit': limit,
        'sort': 'desc',
        ...scope.toJson(),
      });

  static Future<ScorecardPage?> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final result = await NetworkManager.getInstance()
        .request(path, RequestMethod.post, data: body);
    return result.fold(
      (_) => null,
      (res) {
        final data = res.response.data;
        return ScorecardPage.fromJson(
          data is Map<String, dynamic> ? data : <String, dynamic>{},
        );
      },
    );
  }
}
