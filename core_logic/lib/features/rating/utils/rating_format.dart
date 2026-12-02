class RatingFormat {
  const RatingFormat._();

  /// 1250 -> `1.3k`, 487 -> `487`.
  static String compactNumber(num value) {
    final abs = value.abs();
    if (abs >= 1e6) return '${_trim(value / 1e6)}M';
    if (abs >= 1e3) return '${_trim(value / 1e3)}k';
    return _trim(value);
  }

  /// 8.6 -> `8.6%`, 36.0 -> `36%`.
  static String percent(num pct) =>
      pct % 1 == 0 ? '${pct.toInt()}%' : '${pct.toStringAsFixed(1)}%';

  static String _trim(num v) {
    final s = v.toStringAsFixed(1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }
}
