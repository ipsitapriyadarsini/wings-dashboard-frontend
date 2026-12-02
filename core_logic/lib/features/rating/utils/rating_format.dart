import 'package:intl/intl.dart';

class RatingFormat {
  const RatingFormat._();

  static const String _missing = '—';

  /// A star rating with one or two decimals: 4 -> `4.0`, 4.5 -> `4.5`,
  /// 4.43 -> `4.43`; `—` when there is no value.
  static String rating(num? value) {
    if (value == null) return _missing;
    final text = value.toStringAsFixed(2);
    return text.endsWith('0') ? text.substring(0, text.length - 1) : text;
  }

  /// 3769 -> `3,769`.
  static String count(num value) =>
      NumberFormat.decimalPattern('en_IN').format(value);

  /// 1250 -> `1.3k`, 487 -> `487`.
  static String compactNumber(num value) {
    final abs = value.abs();
    if (abs >= 1e6) return '${_trim(value / 1e6)}M';
    if (abs >= 1e3) return '${_trim(value / 1e3)}k';
    return _trim(value);
  }

  /// One decimal at most: 8.62 -> `8.6%`, 81.03 -> `81%`.
  static String percent(num pct) => '${_trim(pct)}%';

  static String _trim(num v) {
    final s = v.toStringAsFixed(1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }
}
