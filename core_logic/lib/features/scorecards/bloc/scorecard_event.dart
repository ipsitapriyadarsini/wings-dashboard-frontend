import '../api/scorecard_api.dart';

sealed class ScorecardEvent {
  const ScorecardEvent();
}

class LoadScorecards extends ScorecardEvent {
  /// True for the SM scorecards, false for the cafeteria scorecards.
  final bool siteManagers;

  /// 1-based.
  final int page;
  final int limit;

  /// Applies to the cafeteria scorecards only.
  final String dateFilter;

  final ScorecardScope scope;

  const LoadScorecards({
    required this.siteManagers,
    required this.page,
    required this.limit,
    required this.dateFilter,
    this.scope = const ScorecardScope(),
  });
}
