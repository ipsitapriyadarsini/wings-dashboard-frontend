class AppliedDateFilter {
  final String startDate;
  final String endDate;
  final String comparisonPeriodStartDate;
  final String comparisonPeriodEndDate;
  final bool comparisonAvailable;

  const AppliedDateFilter({
    required this.startDate,
    required this.endDate,
    required this.comparisonPeriodStartDate,
    required this.comparisonPeriodEndDate,
    this.comparisonAvailable = false,
  });

  factory AppliedDateFilter.fromJson(Map<String, dynamic> json) {
    return AppliedDateFilter(
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString() ?? '',
      comparisonPeriodStartDate:
          json['comparison_period_start_date']?.toString() ?? '',
      comparisonPeriodEndDate:
          json['comparison_period_end_date']?.toString() ?? '',
      comparisonAvailable: json['comparison_available'] == true,
    );
  }

  bool get hasComparisonRange =>
      comparisonPeriodStartDate.isNotEmpty &&
      comparisonPeriodEndDate.isNotEmpty;

  String get rangeDisplay => '$startDate - $endDate';

  String get comparisonRangeDisplay =>
      '$comparisonPeriodStartDate - $comparisonPeriodEndDate';
}
