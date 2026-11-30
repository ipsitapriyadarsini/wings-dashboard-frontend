
import 'package:core_flutter/core/network/enum/request_method.dart';
import 'package:core_flutter/core/network/failure/failure.dart';
import 'package:core_flutter/core/network/model/network_response.dart';
import 'package:core_flutter/core/network/network_manager.dart';
import 'package:core_logic/features/attendance/model/attendance_breakdown_request_params.dart';
import 'package:core_logic/url_constants/url_constants.dart';
import 'package:dartz/dartz.dart';
import '../model/attendance_summary_request_params.dart';

class AttendanceSummaryRepository {
  Future<Either<Failure, NetworkResponse>> getAttendanceSummary(
    AttendanceSummaryRequestParams params,
  ) async {
    return NetworkManager.getInstance().request(
      URLConstants.attendanceSummary,
      RequestMethod.post,
      data: params.toJson(),
    );
  }

  Future<Either<Failure, NetworkResponse>> getAttendanceRanking(
    AttendanceBreakdownRequestParams params,
  ) async {
    return NetworkManager.getInstance().request(
      URLConstants.attendanceBreakdown,
      RequestMethod.post,
      data: params.toJson(),
    );
  }
}
