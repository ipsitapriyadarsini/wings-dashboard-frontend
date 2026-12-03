import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/network_manager.dart';

import '../../../url_constants/url_constants.dart';
import '../../filters/model/date_filter_params.dart';
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/utils/selected_filter_ids.dart';
import '../model/bucket_compliance.dart';
import '../model/checklist_breakdown.dart';
import '../model/checklist_summary.dart';
import '../model/worst_question.dart';

/// The filters every checklist API takes: the top-bar date range and the
/// picked cities, companies, cafeterias and vendors.
class ChecklistFilters {
  /// The top-bar date range. Without one the API uses yesterday.
  final DateFilterParams date;

  /// Empty means no restriction.
  final List<String> cityIds;
  final List<String> companyIds;
  final List<String> locationIds;
  final List<String> vendorIds;

  const ChecklistFilters({
    this.date = const DateFilterParams(),
    this.cityIds = const [],
    this.companyIds = const [],
    this.locationIds = const [],
    this.vendorIds = const [],
  });

  factory ChecklistFilters.fromFilter(SelectedFilter filter) {
    return ChecklistFilters(
      date: DateFilterParams.fromFilter(filter),
      cityIds: filter.cityIds,
      companyIds: filter.companyIds,
      locationIds: filter.locationIds,
      vendorIds: filter.vendorIds,
    );
  }

  Map<String, dynamic> toJson() => {
        ...date.toJson(),
        if (cityIds.isNotEmpty) 'city_id': cityIds,
        if (companyIds.isNotEmpty) 'company_id': companyIds,
        if (locationIds.isNotEmpty) 'location_id': locationIds,
        if (vendorIds.isNotEmpty) 'vendor_id': vendorIds,
      };
}

/// The checklist screen's APIs. Each returns null when the request fails.
class ChecklistApi {
  const ChecklistApi._();

  static Future<ChecklistSummary?> fetchSummary(ChecklistFilters filters) =>
      _post(URLConstants.wingsChecklistSummary, filters.toJson(),
          ChecklistSummary.fromJson);

  static Future<ChecklistCompletion?> fetchCompletion(
          ChecklistFilters filters) =>
      _post(URLConstants.wingsChecklistCompletion, filters.toJson(),
          ChecklistCompletion.fromJson);

  static Future<List<BucketCompliance>?> fetchBuckets(
          ChecklistFilters filters) =>
      _post(URLConstants.wingsChecklistBuckets, filters.toJson(),
          (json) => BucketComplianceResponse.fromJson(json).buckets);

  static Future<List<WorstQuestion>?> fetchWorstQuestions(
          ChecklistFilters filters) =>
      _post(URLConstants.wingsChecklistWorstQuestions, filters.toJson(),
          (json) => WorstQuestionsResponse.fromJson(json).questions);

  /// Cafeterias with the best ([top]) or worst fill rates.
  static Future<List<CafeteriaFillRate>?> fetchCafeterias(
    ChecklistFilters filters, {
    required bool top,
  }) =>
      _post(
        URLConstants.wingsChecklistBreakdown,
        {
          ...filters.toJson(),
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
