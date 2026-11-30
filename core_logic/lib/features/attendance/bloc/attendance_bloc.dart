import 'dart:convert';
import 'package:core_logic/features/attendance/model/attendance_breakdown_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/attendance_summary_model.dart';
import '../repository/attendance_repository.dart';
import 'attendance_event.dart';
import 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final AttendanceSummaryRepository repository;

  AttendanceBloc({required this.repository}) : super(const AttendanceState()) {
    on<FetchAttendanceSummary>(_onFetchSummary);
    on<FetchAttendanceBreakdown>(_onFetchRanking);
  }

  Map<String, dynamic> _parseResponse(dynamic rawData) {
    final decoded = rawData is String ? jsonDecode(rawData) : rawData;
    return Map<String, dynamic>.from(decoded as Map);
  }

  Future<void> _onFetchSummary(
    FetchAttendanceSummary event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(state.copyWith(
      summaryLoading: true,
      clearSummaryFailure: true,
    ));

    final result = await repository.getAttendanceSummary(event.params);

    result.fold(
      (failure) {
        emit(state.copyWith(
          summaryLoading: false,
          summaryFailure: failure,
        ));
      },
      (response) {
        try {
          final summary = AttendanceSummaryModel.fromJson(
            _parseResponse(response.response.data),
          );

          emit(state.copyWith(
            summary: summary,
            summaryLoading: false,
            clearSummaryFailure: true,
          ));
        } catch (e, stackTrace) {
          debugPrint('Failed to parse attendance summary: $e');
          debugPrintStack(stackTrace: stackTrace);
          emit(state.copyWith(summaryLoading: false));
        }
      },
    );
  }

  Future<void> _onFetchRanking(
    FetchAttendanceBreakdown event,
    Emitter<AttendanceState> emit,
  ) async {
    final groupBy = event.params.groupBy;
    final loadingGroups = {...state.rankingLoadingGroups, groupBy};
    final failures = {...state.rankingFailures}..remove(groupBy);
    emit(state.copyWith(
      rankingLoadingGroups: loadingGroups,
      rankingFailures: failures,
    ));

    final result = await repository.getAttendanceRanking(event.params);

    result.fold(
      (failure) {
        final updatedLoadingGroups = {...state.rankingLoadingGroups}
          ..remove(groupBy);
        final updatedFailures = {...state.rankingFailures, groupBy: failure};
        emit(state.copyWith(
          rankingLoadingGroups: updatedLoadingGroups,
          rankingFailures: updatedFailures,
        ));
      },
      (response) {
        try {
          final ranking = AttendanceBreakdownModel.fromJson(
            _parseResponse(response.response.data),
          );

          final updatedLoadingGroups = {...state.rankingLoadingGroups}
            ..remove(groupBy);
          final updatedRankings = {...state.rankings, groupBy: ranking};
          emit(state.copyWith(
            rankings: updatedRankings,
            rankingLoadingGroups: updatedLoadingGroups,
          ));
        } catch (e, stackTrace) {
          debugPrint('Failed to parse attendance ranking: $e');
          debugPrintStack(stackTrace: stackTrace);
          final updatedLoadingGroups = {...state.rankingLoadingGroups}
            ..remove(groupBy);
          emit(state.copyWith(
            rankingLoadingGroups: updatedLoadingGroups,
          ));
        }
      },
    );
  }
}
