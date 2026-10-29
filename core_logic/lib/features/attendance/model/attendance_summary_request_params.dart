
class AttendanceSummaryRequestParams {
  final String dateFilter;

  const AttendanceSummaryRequestParams({
    this.dateFilter = 'last_month',
  });

  Map<String, dynamic> toJson() {
    return {
      'date_filter': dateFilter,
    };
  }
}
