import 'package:core_flutter/core/network/failure/failure.dart';
import 'package:core_logic/features/attendance/model/attendance_breakdown_model.dart';
import '../model/attendance_summary_model.dart';

class AttendanceState {
  final AttendanceSummaryModel? summary;
  final Map<String, AttendanceBreakdownModel> rankings;
  final Set<String> rankingLoadingGroups;
  final Map<String, Failure> rankingFailures;
  final bool summaryLoading;
  final Failure? summaryFailure;

  const AttendanceState({
    this.summary,
    this.rankings = const {},
    this.rankingLoadingGroups = const {},
    this.rankingFailures = const {},
    this.summaryLoading = false,
    this.summaryFailure,
  });

  AttendanceState copyWith({
    AttendanceSummaryModel? summary,
    Map<String, AttendanceBreakdownModel>? rankings,
    Set<String>? rankingLoadingGroups,
    Map<String, Failure>? rankingFailures,
    bool? summaryLoading,
    Failure? summaryFailure,
    bool clearSummaryFailure = false,
  }) {
    return AttendanceState(
      summary: summary ?? this.summary,
      rankings: rankings ?? this.rankings,
      rankingLoadingGroups: rankingLoadingGroups ?? this.rankingLoadingGroups,
      rankingFailures: rankingFailures ?? this.rankingFailures,
      summaryLoading: summaryLoading ?? this.summaryLoading,
      summaryFailure: clearSummaryFailure ? null : summaryFailure ?? this.summaryFailure,
    );
  }
}
