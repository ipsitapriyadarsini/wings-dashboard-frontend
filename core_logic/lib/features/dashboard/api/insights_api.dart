// ignore_for_file: depend_on_referenced_packages

import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/network_manager.dart';

import '../../../url_constants/url_constants.dart';
import '../model/insight_item.dart';
import '../model/insights_page.dart';

class InsightsApi {
  const InsightsApi._();

  /// Without a [dateFilter] the API uses the top bar's default, yesterday.
  static Future<InsightsPage?> fetch({
    String? dateFilter,
    InsightType? gap,
    required int page,
    required int limit,
  }) async {
    final result = await NetworkManager.getInstance().request(
      URLConstants.wingsInsights,
      RequestMethod.post,
      data: <String, dynamic>{
        if (dateFilter != null) 'date_filter': dateFilter,
        if (gap != null) 'gap': gap.apiKey,
        'page': page,
        'limit': limit,
      },
    );
    return result.fold(
      (_) => null,
      (res) {
        final data = res.response.data;
        final json =
            data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
        return InsightsPage.fromJson(json);
      },
    );
  }
}
