import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/singleton/singleton.dart';

import '../../access/model/wings_access.dart';
import '../../access/model/wings_permission.dart';
import '../screen/filter_home_screen/model/enums.dart';
import '../screen/filter_home_screen/model/models.dart';
import '../screen/multi_selection_filter/model/mutli_selection_list_type.dart';

/// Which lists a page's filter offers. The chips above a page and the lists
/// inside the filter are both built from [listTypes], so they always match.
class FilterPresets {
  FilterPresets._();

  /// The permission a list needs. A list that is not here is for everyone.
  static const Map<ListType, WingsPermission> _requiredPermission = {
    ListType.city: WingsPermission.filterByCity,
  };

  /// The heading of each list inside the filter.
  static const Map<ListType, String> _labelKeys = {
    ListType.city: 'cities',
    ListType.company: 'companies',
    ListType.cafe: 'cafeterias',
    ListType.vendor: 'vendors',
  };

  /// The lists the signed-in user may filter by, in the order they show.
  /// [vendor] adds the vendor list, for the pages that have it.
  static List<ListType> listTypes({bool vendor = false}) => [
        for (final type in [
          ListType.city,
          ListType.company,
          ListType.cafe,
          if (vendor) ListType.vendor,
        ])
          if (_isAllowed(type)) type,
      ];

  /// Selected filters, then cities, companies and cafeterias. The date range
  /// is not among them: it is picked from the date chip's own menu.
  static List<FilterData> location() => _filterOf(listTypes());

  /// [location] plus vendors.
  static List<FilterData> locationAndVendor() =>
      _filterOf(listTypes(vendor: true));

  static bool _isAllowed(ListType type) {
    final permission = _requiredPermission[type];
    return permission == null || WingsAccess.current.allows(permission);
  }

  static List<FilterData> _filterOf(List<ListType> types) => [
        FilterData(
          filterLabel: _text('selected_filters'),
          filterType: FilterType.selectedFilters,
          optionWidgetState: OptionWidgetState.unselected,
        ),
        for (final type in types)
          FilterData(
            filterLabel: _text(_labelKeys[type]!),
            filterType: FilterType.checkboxList,
            listType: type,
            optionWidgetState: OptionWidgetState.unselected,
            selectAllOption: true,
          ),
      ];

  static String _text(String key) => inject<StringManager>().getText(key: key);
}
