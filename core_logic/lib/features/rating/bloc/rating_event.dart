sealed class RatingEvent {
  const RatingEvent();
}

class RefreshRating extends RatingEvent {
  final String dateFilter;
  const RefreshRating(this.dateFilter);
}
