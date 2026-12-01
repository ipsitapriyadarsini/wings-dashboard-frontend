sealed class FilterEvent {}

class GetCafeteriaFilters extends FilterEvent {
  final String startDate;
  final String endDate;

  /// Offers the score card's own date ranges (whole weeks and months) instead
  /// of the top bar's. The scorecard APIs reject the top-bar ranges.
  final bool scoreDates;

  GetCafeteriaFilters({
    required this.startDate,
    required this.endDate,
    this.scoreDates = false,
  });
}
