class MetricValue {
  final String label;
  final int percent;

  const MetricValue({required this.label, required this.percent});
}

class OperationsSummary {
  final double averageRating;
  final List<MetricValue> attendance;
  final List<MetricValue> checklist;

  const OperationsSummary({
    required this.averageRating,
    required this.attendance,
    required this.checklist,
  });
}
