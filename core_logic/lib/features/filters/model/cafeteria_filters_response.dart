import 'applied_date_filter.dart';
import 'date_filter_option.dart';

class CafeteriaFiltersResponse {
  final CafeteriaFiltersData? data;
  final Map<String, String> cityNames;
  final Map<String, String> companyNames;
  final Map<String, String> locationNames;
  final Map<String, String> vendorNames;
  final OrderTypeFilters orderTypeFilters;
  final String lastSyncedAt;
  final String nextSyncAt;
  final AppliedDateFilter? appliedDateFilter;
  final DateFilters dateFilters;
  final bool cacheData;

  CafeteriaFiltersResponse({
    this.data,
    this.cityNames = const {},
    this.companyNames = const {},
    this.locationNames = const {},
    this.vendorNames = const {},
    this.orderTypeFilters = const OrderTypeFilters(),
    this.lastSyncedAt = '',
    this.nextSyncAt = '',
    this.appliedDateFilter,
    this.dateFilters = const DateFilters(),
    this.cacheData = false,
  });

  factory CafeteriaFiltersResponse.fromJson(Map<String, dynamic> json) {
    Map<String, String> decodeStringMap(dynamic value) {
      if (value == null || value is! Map) return {};
      return value.map(
        (k, v) => MapEntry(k?.toString() ?? '', v?.toString() ?? ''),
      );
    }

    final dataMap = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : <String, dynamic>{};

    final rawFilter = dataMap['applied_date_filter'];
    final rawOrderTypes = dataMap['order_type_filters'];
    final rawDateFilters = dataMap['date_filters'];
    return CafeteriaFiltersResponse(
      data: dataMap.isNotEmpty ? CafeteriaFiltersData.fromJson(dataMap) : null,
      cityNames: decodeStringMap(dataMap['city_names']),
      companyNames: decodeStringMap(dataMap['company_names']),
      locationNames: decodeStringMap(dataMap['location_names']),
      vendorNames: decodeStringMap(dataMap['vendor_names']),
      orderTypeFilters: rawOrderTypes is Map<String, dynamic>
          ? OrderTypeFilters.fromJson(rawOrderTypes)
          : const OrderTypeFilters(),
      lastSyncedAt: dataMap['last_synced_at']?.toString() ?? '',
      nextSyncAt: dataMap['next_sync_at']?.toString() ?? '',
      appliedDateFilter: rawFilter is Map<String, dynamic>
          ? AppliedDateFilter.fromJson(rawFilter)
          : null,
      dateFilters: rawDateFilters is Map<String, dynamic>
          ? DateFilters.fromJson(rawDateFilters)
          : const DateFilters(),
      cacheData: json['cache_data'] == true,
    );
  }

  /// The same response offering [dateFilters] as its date ranges.
  CafeteriaFiltersResponse withDateFilters(DateFilters dateFilters) =>
      CafeteriaFiltersResponse(
        data: data,
        cityNames: cityNames,
        companyNames: companyNames,
        locationNames: locationNames,
        vendorNames: vendorNames,
        orderTypeFilters: orderTypeFilters,
        lastSyncedAt: lastSyncedAt,
        nextSyncAt: nextSyncAt,
        appliedDateFilter: appliedDateFilter,
        dateFilters: dateFilters,
        cacheData: cacheData,
      );

  Map<String, dynamic> toJson() {
    return {
      'data': {
        'cities': data?.cities.map((city) => city.toJson()).toList() ??
            const <Map<String, dynamic>>[],
        'city_names': cityNames,
        'company_names': companyNames,
        'location_names': locationNames,
        'vendor_names': vendorNames,
        'order_type_filters': orderTypeFilters.toJson(),
        'next_sync_at': nextSyncAt,
        'date_filters': dateFilters.toJson(),
      },
      'cache_data': cacheData,
    };
  }
}

class OrderTypeFilters {
  final bool showSubscriptionFilter;
  final bool showBulkOrderFilter;
  final bool showGuestOrderFilter;

  const OrderTypeFilters({
    this.showSubscriptionFilter = false,
    this.showBulkOrderFilter = false,
    this.showGuestOrderFilter = false,
  });

  factory OrderTypeFilters.fromJson(Map<String, dynamic> json) {
    bool parseBool(dynamic value) =>
        value is bool ? value : value?.toString().toLowerCase() == 'true';
    return OrderTypeFilters(
      showSubscriptionFilter: parseBool(json['show_subscription_filter']),
      showBulkOrderFilter: parseBool(json['show_bulk_order_filter']),
      showGuestOrderFilter: parseBool(json['show_guest_order_filter']),
    );
  }

  bool get hasAnyOrderTypeFilter =>
      showSubscriptionFilter || showBulkOrderFilter || showGuestOrderFilter;

  Map<String, dynamic> toJson() => {
        'show_subscription_filter': showSubscriptionFilter,
        'show_bulk_order_filter': showBulkOrderFilter,
        'show_guest_order_filter': showGuestOrderFilter,
      };
}

class CafeteriaFiltersData {
  final List<CafeteriaFilterCity> cities;

  CafeteriaFiltersData({this.cities = const <CafeteriaFilterCity>[]});

  factory CafeteriaFiltersData.fromJson(Map<String, dynamic> json) {
    final list = json['cities'];
    if (list == null || list is! List) {
      return CafeteriaFiltersData();
    }
    return CafeteriaFiltersData(
      cities: list
          .map<CafeteriaFilterCity>(
              (e) => CafeteriaFilterCity.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class CafeteriaFilterCity {
  final String cityId;
  final List<CafeteriaFilterCompanyDetails> companyDetails;

  CafeteriaFilterCity({
    required this.cityId,
    this.companyDetails = const <CafeteriaFilterCompanyDetails>[],
  });

  factory CafeteriaFilterCity.fromJson(Map<String, dynamic> json) {
    final list = json['company_details'];
    if (list == null || list is! List) {
      return CafeteriaFilterCity(
        cityId: json['city_id']?.toString() ?? '',
      );
    }
    return CafeteriaFilterCity(
      cityId: json['city_id']?.toString() ?? '',
      companyDetails: list
          .map<CafeteriaFilterCompanyDetails>((e) =>
              CafeteriaFilterCompanyDetails.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'city_id': cityId,
      'company_details':
          companyDetails.map((company) => company.toJson()).toList(),
    };
  }
}

class CafeteriaFilterCompanyDetails {
  final String companyId;
  final List<CafeteriaFilterCafeteria> cafeterias;
  final List<CafeteriaFilterOccasion> occasions;
  final List<CafeteriaFilterEmployeeType> employeeTypes;

  CafeteriaFilterCompanyDetails({
    required this.companyId,
    this.cafeterias = const <CafeteriaFilterCafeteria>[],
    this.occasions = const <CafeteriaFilterOccasion>[],
    this.employeeTypes = const <CafeteriaFilterEmployeeType>[],
  });

  factory CafeteriaFilterCompanyDetails.fromJson(Map<String, dynamic> json) {
    List<CafeteriaFilterCafeteria> parseCafeterias(dynamic raw) {
      if (raw is! List) return const <CafeteriaFilterCafeteria>[];
      return raw
          .map<CafeteriaFilterCafeteria>((e) =>
              CafeteriaFilterCafeteria.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    List<CafeteriaFilterOccasion> parseOccasions(dynamic raw) {
      if (raw is! List) return const <CafeteriaFilterOccasion>[];
      return raw
          .map<CafeteriaFilterOccasion>((e) =>
              CafeteriaFilterOccasion.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    List<CafeteriaFilterEmployeeType> parseEmployeeTypes(dynamic raw) {
      if (raw is! List) return const <CafeteriaFilterEmployeeType>[];
      return raw
          .map<CafeteriaFilterEmployeeType>((e) =>
              CafeteriaFilterEmployeeType.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return CafeteriaFilterCompanyDetails(
      companyId: json['company_id']?.toString() ?? '',
      cafeterias: parseCafeterias(json['cafeterias']),
      occasions: parseOccasions(json['occasions']),
      employeeTypes: parseEmployeeTypes(json['employee_types']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'company_id': companyId,
      'cafeterias': cafeterias.map((cafeteria) => cafeteria.toJson()).toList(),
      'occasions': occasions.map((occasion) => occasion.toJson()).toList(),
      'employee_types':
          employeeTypes.map((employeeType) => employeeType.toJson()).toList(),
    };
  }
}

class CafeteriaFilterCafeteria {
  final String vendorId;
  final String locationId;

  CafeteriaFilterCafeteria({
    required this.vendorId,
    required this.locationId,
  });

  factory CafeteriaFilterCafeteria.fromJson(Map<String, dynamic> json) {
    return CafeteriaFilterCafeteria(
      vendorId: json['vendor_id']?.toString() ?? '',
      locationId: json['location_id']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vendor_id': vendorId,
      'location_id': locationId,
    };
  }
}

class CafeteriaFilterOccasion {
  final String id;
  final String name;

  CafeteriaFilterOccasion({required this.id, required this.name});

  factory CafeteriaFilterOccasion.fromJson(Map<String, dynamic> json) {
    return CafeteriaFilterOccasion(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class CafeteriaFilterEmployeeType {
  final String id;
  final String name;

  CafeteriaFilterEmployeeType({required this.id, required this.name});

  factory CafeteriaFilterEmployeeType.fromJson(Map<String, dynamic> json) {
    return CafeteriaFilterEmployeeType(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}
