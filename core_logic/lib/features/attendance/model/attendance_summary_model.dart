import 'package:equatable/equatable.dart';

class AttendanceSummaryModel extends Equatable {
  final String startDate;
  final String endDate;

  final int totalRosters;
  final int presentRosters;

  final double smAttendancePct;
  final double punctualityPct;
  final double noShowPct;

  final Map<String, dynamic> labels;

  const AttendanceSummaryModel({
    required this.startDate,
    required this.endDate,
    required this.totalRosters,
    required this.presentRosters,
    required this.smAttendancePct,
    required this.punctualityPct,
    required this.noShowPct,
    required this.labels,
  });

  factory AttendanceSummaryModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final period = data['period'] as Map<String, dynamic>? ?? {};

    return AttendanceSummaryModel(
      startDate: period['start']?.toString() ?? '',
      endDate: period['end']?.toString() ?? '',
      totalRosters: (data['total_rosters'] as num?)?.toInt() ?? 0,
      presentRosters: (data['present_rosters'] as num?)?.toInt() ?? 0,
      smAttendancePct: (data['sm_attendance_pct'] as num?)?.toDouble() ?? 0,
      punctualityPct: (data['punctuality_pct'] as num?)?.toDouble() ?? 0,
      noShowPct: (data['no_show_pct'] as num?)?.toDouble() ?? 0,
      labels: Map<String, dynamic>.from(data['labels'] ?? {}),
    );
  }

  @override
  List<Object?> get props => [
        startDate,
        endDate,
        totalRosters,
        presentRosters,
        smAttendancePct,
        punctualityPct,
        noShowPct,
        labels,
      ];
}