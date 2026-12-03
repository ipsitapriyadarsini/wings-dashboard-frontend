import 'attendance_summary_request_params.dart';

/// One attendance table: who it lists ([groupBy]), which ten ([bucket]) and
/// how those ten are ordered.
class AttendanceBreakdownRequestParams {
  static const groupByOptions = [
    'cafeteria',
    'site_manager',
    'area_manager',
  ];

  static const String topBucket = 'top';
  static const String bottomBucket = 'bottom';

  final AttendanceSummaryRequestParams filters;
  final String groupBy;
  final String bucket;

  /// `attendance` or `punctuality`.
  final String sortBy;

  /// `desc` (best first) or `asc`.
  final String sortDir;

  const AttendanceBreakdownRequestParams({
    this.filters = const AttendanceSummaryRequestParams(),
    required this.groupBy,
    this.bucket = topBucket,
    this.sortBy = 'attendance',
    this.sortDir = 'desc',
  });

  Map<String, dynamic> toJson() {
    return {
      ...filters.toJson(),
      'group_by': groupBy,
      'bucket': bucket,
      'sort_by': sortBy,
      'sort_dir': sortDir,
    };
  }
}
