import 'package:core_flutter/core/network/failure/failure.dart';
import 'package:core_logic/features/attendance/model/attendance_summary_model.dart';

sealed class AttendanceState {}

class AttendanceInitial extends AttendanceState {}

class AttendanceLoading extends AttendanceState {}

class AttendanceSuccess extends AttendanceState {
  final AttendanceSummaryModel summary;

  AttendanceSuccess(this.summary);
}

class AttendanceFailure extends AttendanceState {
  final Failure failure;

  AttendanceFailure(this.failure);
}