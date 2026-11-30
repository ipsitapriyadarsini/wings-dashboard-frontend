import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/network_manager.dart';

import '../../../url_constants/url_constants.dart';
import '../model/scorecard.dart';

/// The scorecard list APIs. [page] is 1-based. Each returns null when the
/// request fails.
class ScorecardApi {
  const ScorecardApi._();

  static Future<ScorecardPage?> fetchCafeterias({
    required String dateFilter,
    required int page,
    required int limit,
  }) =>
      _post(URLConstants.wingsCafeScorecards, {
        'date_filter': dateFilter,
        'page': page,
        'limit': limit,
        'sort': 'desc',
      });

  static Future<ScorecardPage?> fetchSiteManagers({
    required int page,
    required int limit,
  }) =>
      _post(URLConstants.wingsSmScorecards, {
        'page': page,
        'limit': limit,
        'sort': 'desc',
      });

  static Future<ScorecardPage?> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final result = await NetworkManager.getInstance().requestExternalUrl(
      ScorecardApiConfig.baseUrl + path,
      RequestMethod.post,
      headers: ScorecardApiConfig.headers,
      data: body,
    );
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
