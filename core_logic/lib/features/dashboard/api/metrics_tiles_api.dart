import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/network_manager.dart';

import '../../../url_constants/url_constants.dart';
import '../../filters/model/date_filter_params.dart';
import '../model/operations_summary.dart';

class MetricsTilesApi {
  const MetricsTilesApi._();

  /// The rating, attendance and checklist tiles for the top-bar date range
  /// [date]. Without a range the API uses the top bar's default, yesterday.
  /// Returns null when the request fails.
  static Future<OperationsSummary?> fetch({
    DateFilterParams date = const DateFilterParams(),
  }) async {
    final result = await NetworkManager.getInstance().request(
      URLConstants.wingsMetricsTiles,
      RequestMethod.post,
      data: date.toJson(),
    );
    return result.fold(
      (_) => null,
      (res) {
        final data = res.response.data;
        final json =
            data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
        return OperationsSummary.fromJson(json);
      },
    );
  }
}
