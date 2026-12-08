sealed class CafeScoreEvent {}

class GetCafeScore extends CafeScoreEvent {
  /// One of the score's own ranges. Null leaves the range to the API, which
  /// then uses the last completed week.
  final String? dateFilter;

  GetCafeScore({this.dateFilter});
}
