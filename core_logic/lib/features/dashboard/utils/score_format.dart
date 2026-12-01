/// Number formats used on the dashboard cards.
class ScoreFormat {
  ScoreFormat._();

  static const String _missing = '—';

  /// "91", "31.5" or "0.31": at most two decimals, no trailing zeros.
  static String score(num value) {
    final text = value.toStringAsFixed(2);
    return text.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  /// [score], or "—" when there is no value.
  static String scoreOrDash(num? value) =>
      value == null ? _missing : score(value);

  /// "72%", "31.5%", or "—" when there is no value.
  static String percent(num? value) =>
      value == null ? _missing : '${score(value)}%';
}
