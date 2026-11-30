import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/network_manager.dart';

import '../../../url_constants/url_constants.dart';
import '../model/bucket_compliance.dart';
import '../model/checklist_breakdown.dart';
import '../model/checklist_summary.dart';
import '../model/worst_question.dart';

/// The checklist screen's APIs. Each returns null when the request fails.
class ChecklistApi {
  const ChecklistApi._();

  static Future<ChecklistSummary?> fetchSummary({required String dateFilter}) =>
      _post(URLConstants.wingsChecklistSummary, {'date_filter': dateFilter},
          ChecklistSummary.fromJson);

  static Future<ChecklistCompletion?> fetchCompletion(
          {required String dateFilter}) =>
      _post(URLConstants.wingsChecklistCompletion, {'date_filter': dateFilter},
          ChecklistCompletion.fromJson);

  static Future<List<BucketCompliance>?> fetchBuckets(
          {required String dateFilter}) =>
      _post(URLConstants.wingsChecklistBuckets, {'date_filter': dateFilter},
          (json) => BucketComplianceResponse.fromJson(json).buckets);

  static Future<List<WorstQuestion>?> fetchWorstQuestions(
          {required String dateFilter}) =>
      _post(URLConstants.wingsChecklistWorstQuestions,
          {'date_filter': dateFilter},
          (json) => WorstQuestionsResponse.fromJson(json).questions);

  /// Cafeterias with the best ([top]) or worst fill rates.
  static Future<List<CafeteriaFillRate>?> fetchCafeterias({
    required String dateFilter,
    required bool top,
  }) =>
      _post(
        URLConstants.wingsChecklistBreakdown,
        {
          'date_filter': dateFilter,
          'group_by': 'cafeteria',
          'bucket': top ? 'top' : 'bottom',
          'sort_by': 'fill_rate',
          'sort_dir': 'desc',
        },
        (json) => CafeteriaFillRateResponse.fromJson(json).rows,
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
