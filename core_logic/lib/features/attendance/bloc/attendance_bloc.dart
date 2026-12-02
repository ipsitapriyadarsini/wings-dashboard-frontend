import 'dart:convert';

// import 'package:core_flutter/core/network/failure/failure.dart';
import 'package:core_logic/features/attendance/bloc/attendance_event.dart';
import 'package:core_logic/features/attendance/bloc/attendance_state.dart';
import 'package:core_logic/features/attendance/model/attendance_summary_model.dart';
import 'package:core_logic/features/attendance/model/attendance_summary_request_params.dart';
import 'package:core_logic/features/attendance/repository/attendance_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final AttendanceSummaryRepository repository;

  AttendanceBloc({
    required this.repository,
  }) : super(AttendanceInitial()) {
    on<FetchAttendanceSummary>(_onFetchAttendanceSummary);
  }

  Future<void> _onFetchAttendanceSummary(
    FetchAttendanceSummary event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());

    final result = await repository.getAttendanceSummary(
      const AttendanceSummaryRequestParams(
        dateFilter: 'last_month',
      ),
    );

    result.fold(
      (failure) {
        debugPrint('Attendance Summary API failed: $failure');
        emit(AttendanceFailure(failure));
      },
      (response) {
        try {
          final rawData = response.response.data;

          final json = rawData is String
              ? jsonDecode(rawData) as Map<String, dynamic>
              : Map<String, dynamic>.from(rawData as Map);

          final summary = AttendanceSummaryModel.fromJson(json);

          debugPrint(
            'Attendance Summary: '
            'total=${summary.totalRosters}, '
            'present=${summary.presentRosters}, '
            'attendance=${summary.smAttendancePct}, '
            'punctuality=${summary.punctualityPct}, '
            'noShow=${summary.noShowPct}',
          );

          emit(AttendanceSuccess(summary));
        } catch (e, stackTrace) {
          debugPrint('Failed to parse Attendance Summary: $e');
          debugPrintStack(stackTrace: stackTrace);

          // Your existing Failure class may require a specific constructor.
          // If so, replace this with your project's standard parsing-failure handling.
          rethrow;
        }
      },
    );
  }
}
