import '../api/rating_api.dart';

sealed class RatingEvent {
  const RatingEvent();
}

class RefreshRating extends RatingEvent {
  final RatingFilters filters;
  const RefreshRating(this.filters);
}
