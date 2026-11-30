import '../model/feedback_distribution.dart';
import '../model/rating_insights.dart';

sealed class RatingState {
  const RatingState();
}

class RatingInitial extends RatingState {
  const RatingInitial();
}

class RatingLoading extends RatingState {
  const RatingLoading();
}

class RatingLoaded extends RatingState {
  final RatingSummary summary;
  final FeedbackDistribution distribution;
  final List<RatingIssue> issues;

  const RatingLoaded({
    required this.summary,
    required this.distribution,
    required this.issues,
  });
}

class RatingError extends RatingState {
  const RatingError();
}
