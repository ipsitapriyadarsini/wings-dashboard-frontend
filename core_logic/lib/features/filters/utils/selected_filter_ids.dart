import '../screen/filter_home_screen/model/models.dart';
import '../screen/multi_selection_filter/model/list_data_types.dart';
import '../screen/multi_selection_filter/model/mutli_selection_list_type.dart';

/// The ids picked in the filter, as the APIs take them. Each list is empty,
/// meaning no restriction, while nothing or the whole list is picked.
extension SelectedFilterIds on SelectedFilter {
  List<String> get cityIds =>
      _pickedIds<CityForFilter>(ListType.city, (city) => city.id);

  List<String> get companyIds =>
      _pickedIds<CompanyForFilter>(ListType.company, (company) => company.id);

  List<String> get locationIds =>
      _pickedIds<LocationForFilter>(ListType.cafe, (location) => location.id);

  List<String> get vendorIds =>
      _pickedIds<VendorForFilter>(ListType.vendor, (vendor) => vendor.vendorId);

  List<String> _pickedIds<T>(ListType type, String Function(T option) idOf) {
    if (isAllSelected(type)) return const [];
    final options = optionsSelected[type] ?? const {};
    return [
      for (final entry in options.entries)
        if (entry.value && entry.key is T) idOf(entry.key as T),
    ];
  }
}
