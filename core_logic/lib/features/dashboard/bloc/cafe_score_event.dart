sealed class CafeScoreEvent {}

class GetCafeScore extends CafeScoreEvent {
  final String dateFilter;

  GetCafeScore({required this.dateFilter});
}
