import '../../filters/model/date_filter_params.dart';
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
  final DateFilterParams date;

  final ScorecardScope scope;

  const LoadScorecards({
    required this.siteManagers,
    required this.page,
    required this.limit,
    required this.date,
    this.scope = const ScorecardScope(),
  });
}
