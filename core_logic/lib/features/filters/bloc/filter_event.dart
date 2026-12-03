sealed class FilterEvent {}

class GetCafeteriaFilters extends FilterEvent {
  final String startDate;
  final String endDate;

  GetCafeteriaFilters({
    required this.startDate,
    required this.endDate,
  });
}
