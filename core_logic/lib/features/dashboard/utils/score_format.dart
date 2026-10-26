/// Number formats used on the dashboard score cards.
class ScoreFormat {
  ScoreFormat._();

  /// "91", "31.5" or "0.31": at most two decimals, no trailing zeros.
  static String score(num value) {
    final text = value.toStringAsFixed(2);
    return text.replaceFirst(RegExp(r'\.?0+$'), '');
  }
}
