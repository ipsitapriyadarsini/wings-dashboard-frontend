import '../model/scorecard.dart';

sealed class ScorecardState {
  const ScorecardState();
}

class ScorecardInitial extends ScorecardState {
  const ScorecardInitial();
}

class ScorecardLoading extends ScorecardState {
  const ScorecardLoading();
}

class ScorecardLoaded extends ScorecardState {
  final ScorecardPage page;
  const ScorecardLoaded(this.page);
}

class ScorecardError extends ScorecardState {
  const ScorecardError();
}
