import 'package:equatable/equatable.dart';

class AttendanceBreakdownModel extends Equatable {
  final String startDate;
  final String endDate;
  final String groupBy;
  final String bucket;
  final String sortBy;
  final String sortDir;
  final int total;

  /// True when there are more than ten rows, so a bottom ten exists too.
  final bool split;
  final List<AttendanceBreakdownRow> rows;
  final Map<String, dynamic> labels;

  const AttendanceBreakdownModel({
    required this.startDate,
    required this.endDate,
    required this.groupBy,
    required this.bucket,
    required this.sortBy,
    required this.sortDir,
    required this.total,
    required this.split,
    required this.rows,
    required this.labels,
  });

  factory AttendanceBreakdownModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final period = data['period'] as Map<String, dynamic>? ?? {};

    final rowsJson = data['rows'] as List<dynamic>? ?? [];

    return AttendanceBreakdownModel(
      startDate: period['start']?.toString() ?? '',
      endDate: period['end']?.toString() ?? '',
      groupBy: data['group_by']?.toString() ?? '',
      bucket: data['bucket']?.toString() ?? '',
      sortBy: data['sort_by']?.toString() ?? '',
      sortDir: data['sort_dir']?.toString() ?? '',
      total: (data['total'] as num?)?.toInt() ?? 0,
      split: data['split'] as bool? ?? false,
      rows: rowsJson
          .map(
            (row) => AttendanceBreakdownRow.fromJson(
              row as Map<String, dynamic>,
            ),
          )
          .toList(),
      labels: Map<String, dynamic>.from(
        data['labels'] as Map? ?? {},
      ),
    );
  }

  @override
  List<Object?> get props => [
        startDate,
        endDate,
        groupBy,
        bucket,
        sortBy,
        sortDir,
        total,
        split,
        rows,
        labels,
      ];
}

class AttendanceBreakdownRow extends Equatable {
  final int id;
  final String? name;
  final int totalRosters;
  final int presentRosters;
  final double? attendancePct;

  /// Null when nobody was present to be on time or late.
  final double? punctualityPct;

  /// Area manager rows only: the city with most of their cafeterias. Null
  /// when they have no cafeteria in the user's scope.
  final String? city;

  /// Area manager rows only: how many cafeterias they have.
  final int? cafeCount;

  const AttendanceBreakdownRow({
    required this.id,
    required this.name,
    required this.totalRosters,
    required this.presentRosters,
    required this.attendancePct,
    required this.punctualityPct,
    this.city,
    this.cafeCount,
  });

  factory AttendanceBreakdownRow.fromJson(
    Map<String, dynamic> json,
  ) {
    return AttendanceBreakdownRow(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString(),
      totalRosters: (json['total_rosters'] as num?)?.toInt() ?? 0,
      presentRosters: (json['present_rosters'] as num?)?.toInt() ?? 0,
      attendancePct: (json['attendance_pct'] as num?)?.toDouble(),
      punctualityPct: (json['punctuality_pct'] as num?)?.toDouble(),
      city: json['city']?.toString(),
      cafeCount: (json['cafe_count'] as num?)?.toInt(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        totalRosters,
        presentRosters,
        attendancePct,
        punctualityPct,
        city,
        cafeCount,
      ];
}
