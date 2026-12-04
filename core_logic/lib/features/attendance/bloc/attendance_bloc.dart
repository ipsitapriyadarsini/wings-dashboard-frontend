import 'dart:convert';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core_flutter/core/network/failure/unknown_failure.dart';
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
    // restartable: a newer filter selection cancels the in-flight request.
    on<FetchAttendanceSummary>(_onFetchSummary, transformer: restartable());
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
          // A response that cannot be read counts as a failed request, so the
          // tiles show the error with its retry.
          emit(state.copyWith(
            summaryLoading: false,
            summaryFailure: const UnknownFailure(),
          ));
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
      rankings: event.reset ? ({...state.rankings}..remove(groupBy)) : null,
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
            rankingFailures: {
              ...state.rankingFailures,
              groupBy: const UnknownFailure(),
            },
          ));
        }
      },
    );
  }
}
