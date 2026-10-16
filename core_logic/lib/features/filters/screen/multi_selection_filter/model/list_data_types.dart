// ignore_for_file: depend_on_referenced_packages

import 'package:equatable/equatable.dart';

class CityForFilter extends Equatable {
  final String id;
  final String cityName;
  const CityForFilter({required this.id, required this.cityName});

  CityForFilter copyWith() {
    return CityForFilter(id: id, cityName: cityName);
  }

  @override
  List<Object?> get props => [id, cityName];
}

class CompanyForFilter extends Equatable {
  final String id;
  final String companyName;
  const CompanyForFilter({required this.id, required this.companyName});

  CompanyForFilter copyWith() {
    return CompanyForFilter(id: id, companyName: companyName);
  }

  @override
  List<Object?> get props => [id, companyName];
}

class LocationForFilter extends Equatable {
  final String id;
  final String locationName;
  final String? parentMappingId;
  final int active;

  const LocationForFilter({
    required this.id,
    required this.locationName,
    required this.active,
    this.parentMappingId,
  });

  LocationForFilter copyWith() {
    return LocationForFilter(
        id: id,
        locationName: locationName,
        active: active,
        parentMappingId: parentMappingId);
  }

  @override
  List<Object?> get props => [
        id,
        locationName,
        active,
      ];
}

class StatusForFilter extends Equatable {
  final String statusDisplayName;
  final String statusName;
  const StatusForFilter(
      {required this.statusDisplayName, required this.statusName});

  StatusForFilter copyWith() {
    return StatusForFilter(
        statusDisplayName: statusDisplayName, statusName: statusName);
  }

  @override
  List<Object?> get props => [statusName];
}

class DefaultListFilter extends Equatable {
  final String value;
  final String id;
  const DefaultListFilter({required this.id, required this.value});

  DefaultListFilter copyWith() {
    return DefaultListFilter(id: id, value: value);
  }

  @override
  List<Object?> get props => [id, value];
}

class VendorForFilter extends Equatable {
  final String vendorId;
  final String vendorName;
  final int active;
  final String companyName;

  const VendorForFilter({
    required this.vendorId,
    required this.vendorName,
    required this.active,
    required this.companyName,
  });

  VendorForFilter copyWith() {
    return VendorForFilter(
      vendorId: vendorId,
      vendorName: vendorName,
      active: active,
      companyName: companyName,
    );
  }

  @override
  List<Object?> get props => [
        vendorId,
      ];
}

class SourceStateForFilter extends Equatable {
  final String id;
  final String value;
  const SourceStateForFilter({required this.id, required this.value});

  SourceStateForFilter copyWith() {
    return SourceStateForFilter(id: id, value: value);
  }

  @override
  List<Object?> get props => [id, value];
}

class OccasionForFilter extends Equatable {
  final String id;
  final String name;
  final String parentCompanyId;
  final String companyName;

  const OccasionForFilter({
    required this.id,
    required this.name,
    required this.parentCompanyId,
    required this.companyName,
  });

  OccasionForFilter copyWith() {
    return OccasionForFilter(
      id: id,
      name: name,
      parentCompanyId: parentCompanyId,
      companyName: companyName,
    );
  }

  @override
  List<Object?> get props => [id, name, parentCompanyId, companyName];
}

class EmployeeTypeForFilter extends Equatable {
  final String id;
  final String name;
  final String parentCompanyId;
  final String companyName;

  const EmployeeTypeForFilter({
    required this.id,
    required this.name,
    required this.parentCompanyId,
    required this.companyName,
  });

  EmployeeTypeForFilter copyWith() {
    return EmployeeTypeForFilter(
      id: id,
      name: name,
      parentCompanyId: parentCompanyId,
      companyName: companyName,
    );
  }

  @override
  List<Object?> get props => [id, name, parentCompanyId, companyName];
}
