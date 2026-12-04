import 'package:core_logic/features/attendance/model/attendance_breakdown_request_params.dart';
import '../model/attendance_summary_request_params.dart';

sealed class AttendanceEvent {}

class FetchAttendanceSummary extends AttendanceEvent {
  final AttendanceSummaryRequestParams params;

  FetchAttendanceSummary({
    this.params = const AttendanceSummaryRequestParams(),
  });
}

class FetchAttendanceBreakdown extends AttendanceEvent {
  final AttendanceBreakdownRequestParams params;

  /// Whether the table's rows are dropped before the request, as when the
  /// filters change. A re-sort or a switch of bucket keeps them on screen
  /// until the new rows arrive.
  final bool reset;

  FetchAttendanceBreakdown({
    required this.params,
    this.reset = false,
  });
}
