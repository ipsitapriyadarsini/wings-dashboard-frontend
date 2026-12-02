
class PercentFormat {
  PercentFormat._();

  /// "92%", "0.16%" or "—" when missing: at most two decimals, no trailing
  /// zeros.
  static String format(double? value) {
    if (value == null) return '—';
    final text = value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    return '$text%';
  }
}
