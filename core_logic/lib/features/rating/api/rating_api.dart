import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/network_manager.dart';

import '../../../url_constants/url_constants.dart';
import '../model/feedback_distribution.dart';
import '../model/rating_insights.dart';

class RatingApi {
  const RatingApi._();

  static Future<RatingSummary?> fetchSummary({required String dateFilter}) =>
      _post(URLConstants.wingsRatingSummary, {'date_filter': dateFilter},
          RatingSummary.fromJson);

  static Future<FeedbackDistribution?> fetchDistribution(
          {required String dateFilter}) =>
      _post(URLConstants.wingsRatingDistribution, {'date_filter': dateFilter},
          FeedbackDistribution.fromJson);

  static Future<List<RatingIssue>?> fetchIssues({required String dateFilter}) =>
      _post(URLConstants.wingsRatingIssues, {'date_filter': dateFilter},
          RatingIssue.listFromJson);

  static Future<List<RatingRankRow>?> fetchRankings({
    required String dateFilter,
    required String groupBy,
    required bool top,
  }) =>
      _post(
        URLConstants.wingsRatingRankings,
        {
          'date_filter': dateFilter,
          'group_by': groupBy,
          'bucket': top ? 'top' : 'bottom',
        },
        RatingRankRow.listFromJson,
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
