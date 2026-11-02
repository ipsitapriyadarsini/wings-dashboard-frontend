import 'package:core_flutter/core/network/failure/failure.dart';
import 'package:core_logic/features/attendance/model/attendance_breakdown_model.dart';
import '../model/attendance_summary_model.dart';

class AttendanceState {
  final AttendanceSummaryModel? summary;
  final AttendanceBreakdownModel? ranking;
  final bool summaryLoading;
  final bool rankingLoading;
  final Failure? summaryFailure;
  final Failure? rankingFailure;

  const AttendanceState({
    this.summary,
    this.ranking,
    this.summaryLoading = false,
    this.rankingLoading = false,
    this.summaryFailure,
    this.rankingFailure,
  });

  AttendanceState copyWith({
    AttendanceSummaryModel? summary,
    AttendanceBreakdownModel? ranking,
    bool? summaryLoading,
    bool? rankingLoading,
    Failure? summaryFailure,
    Failure? rankingFailure,
    bool clearSummaryFailure = false,
    bool clearRankingFailure = false,
  }) {
    return AttendanceState(
      summary: summary ?? this.summary,
      ranking: ranking ?? this.ranking,
      summaryLoading: summaryLoading ?? this.summaryLoading,
      rankingLoading: rankingLoading ?? this.rankingLoading,
      summaryFailure: clearSummaryFailure ? null : summaryFailure ?? this.summaryFailure,
      rankingFailure: clearRankingFailure ? null : rankingFailure ?? this.rankingFailure,
    );
  }
}
