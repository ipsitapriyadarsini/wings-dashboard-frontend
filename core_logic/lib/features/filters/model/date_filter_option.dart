/// Preset date ranges from `data.date_filters` of the wings dashboard filters API.
class DateFilters {
  /// Key of the option the dashboard starts on (e.g. `yesterday`).
  final String defaultKey;
  final List<DateFilterOption> options;

  const DateFilters({
    this.defaultKey = '',
    this.options = const <DateFilterOption>[],
  });

  factory DateFilters.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    return DateFilters(
      defaultKey: json['default']?.toString() ?? '',
      options: rawOptions is List
          ? rawOptions
              .whereType<Map>()
              .map((e) => DateFilterOption.fromJson(e.cast<String, dynamic>()))
              .toList()
          : const <DateFilterOption>[],
    );
  }

  /// Options that carry concrete dates. `custom` has none and needs a date
  /// picker, so it is left out until one exists.
  List<DateFilterOption> get presetOptions =>
      options.where((option) => option.hasDates).toList();

  DateFilterOption? optionForKey(String? key) {
    for (final option in presetOptions) {
      if (option.key == key) return option;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'default': defaultKey,
        'options': options.map((option) => option.toJson()).toList(),
      };
}

class DateFilterOption {
  final String key;
  final String label;
  final String startDate;
  final String endDate;
  final String compareStartDate;
  final String compareEndDate;
  final bool comparisonAvailable;

  const DateFilterOption({
    required this.key,
    required this.label,
    this.startDate = '',
    this.endDate = '',
    this.compareStartDate = '',
    this.compareEndDate = '',
    this.comparisonAvailable = false,
  });

  factory DateFilterOption.fromJson(Map<String, dynamic> json) {
    return DateFilterOption(
      key: json['key']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString() ?? '',
      compareStartDate: json['compare_start_date']?.toString() ?? '',
      compareEndDate: json['compare_end_date']?.toString() ?? '',
      comparisonAvailable: json['comparison_available'] == true,
    );
  }

  bool get hasDates => startDate.isNotEmpty && endDate.isNotEmpty;

  /// `2026-10-14` for single-day ranges, otherwise `2026-10-09 - 2026-10-15`.
  String get rangeDisplay =>
      startDate == endDate ? startDate : '$startDate - $endDate';

  Map<String, dynamic> toJson() => {
        'key': key,
        'label': label,
        'start_date': startDate,
        'end_date': endDate,
        'compare_start_date': compareStartDate,
        'compare_end_date': compareEndDate,
        'comparison_available': comparisonAvailable,
      };
}
