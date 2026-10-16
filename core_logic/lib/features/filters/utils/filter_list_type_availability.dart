import '../model/cafeteria_filters_response.dart';
import '../screen/multi_selection_filter/model/mutli_selection_list_type.dart';

class FilterListTypeAvailability {
  const FilterListTypeAvailability._();

  static Set<ListType> availableTypes(CafeteriaFiltersResponse response) {
    return {
      for (final type in const [
        ListType.city,
        ListType.company,
        ListType.cafe,
        ListType.vendor,
        ListType.occasion,
        ListType.employeeType,
      ])
        if (hasOptions(response, type)) type,
    };
  }

  static bool hasOptions(
    CafeteriaFiltersResponse response,
    ListType type,
  ) {
    final cities = response.data?.cities ?? const <CafeteriaFilterCity>[];
    switch (type) {
      case ListType.city:
        return cities.isNotEmpty;
      case ListType.company:
        // Mirror the actual company options, which are built from companyDetails
        // (companyNames is only a name lookup). Empty companyDetails => no company
        // to pick => chip disables, consistent with the other filter types.
        for (final city in cities) {
          if (city.companyDetails.isNotEmpty) return true;
        }
        return false;
      case ListType.cafe:
        return _locationCount(cities) > 0;
      case ListType.vendor:
        return _vendorCount(cities) > 0;
      case ListType.occasion:
        return _occasionCount(cities) > 0;
      case ListType.employeeType:
        return _employeeTypeCount(cities) > 0;
      default:
        return true;
    }
  }

  static int _locationCount(List<CafeteriaFilterCity> cities) {
    final ids = <String>{};
    for (final city in cities) {
      for (final company in city.companyDetails) {
        for (final cafeteria in company.cafeterias) {
          if (cafeteria.locationId.isNotEmpty) {
            ids.add(cafeteria.locationId);
          }
        }
      }
    }
    return ids.length;
  }

  static int _vendorCount(List<CafeteriaFilterCity> cities) {
    final ids = <String>{};
    for (final city in cities) {
      for (final company in city.companyDetails) {
        for (final cafeteria in company.cafeterias) {
          if (cafeteria.vendorId.isNotEmpty) {
            ids.add(cafeteria.vendorId);
          }
        }
      }
    }
    return ids.length;
  }

  static int _occasionCount(List<CafeteriaFilterCity> cities) {
    var count = 0;
    for (final city in cities) {
      for (final company in city.companyDetails) {
        count += company.occasions.length;
      }
    }
    return count;
  }

  static int _employeeTypeCount(List<CafeteriaFilterCity> cities) {
    var count = 0;
    for (final city in cities) {
      for (final company in city.companyDetails) {
        count += company.employeeTypes.length;
      }
    }
    return count;
  }
}
