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

  FetchAttendanceBreakdown({
    this.params = const AttendanceBreakdownRequestParams(),
  });
}