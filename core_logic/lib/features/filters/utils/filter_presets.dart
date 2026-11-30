import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/singleton/singleton.dart';

import '../screen/filter_home_screen/model/enums.dart';
import '../screen/filter_home_screen/model/models.dart';
import '../screen/multi_selection_filter/model/mutli_selection_list_type.dart';

class FilterPresets {
  FilterPresets._();

  static FilterData selectedFilters() => FilterData(
        filterLabel: _text('selected_filters'),
        filterType: FilterType.selectedFilters,
        optionWidgetState: OptionWidgetState.unselected,
      );

  static FilterData dateRange() => FilterData(
        filterLabel: _text('date_range'),
        filterType: FilterType.dateRangePicker,
        optionType: OptionType.radioBtn,
        optionWidgetState: OptionWidgetState.unselected,
      );

  static FilterData cities() => _checkboxList('cities', ListType.city);

  static FilterData companies() => _checkboxList('companies', ListType.company);

  static FilterData cafeterias() => _checkboxList('cafeterias', ListType.cafe);

  static FilterData vendors() => _checkboxList('vendors', ListType.vendor);

  /// Selected filters, date range, cities, companies and cafeterias.
  static List<FilterData> dateAndLocation() => [
        selectedFilters(),
        dateRange(),
        cities(),
        companies(),
        cafeterias(),
      ];

  static FilterData vendors() => _checkboxList('vendors', ListType.vendor);

  /// [dateAndLocation] plus vendors.
  static List<FilterData> dateLocationAndVendor() => [
        ...dateAndLocation(),
        vendors(),
      ];

  static FilterData _checkboxList(String labelKey, ListType listType) =>
      FilterData(
        filterLabel: _text(labelKey),
        filterType: FilterType.checkboxList,
        listType: listType,
        optionWidgetState: OptionWidgetState.unselected,
        selectAllOption: true,
      );

  static String _text(String key) => inject<StringManager>().getText(key: key);
}
