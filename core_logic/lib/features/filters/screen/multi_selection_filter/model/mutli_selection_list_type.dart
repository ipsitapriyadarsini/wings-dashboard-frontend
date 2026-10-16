enum ListType {
  city,
  company,
  cafe,
  defaultList,
  status,
  vendor,
  sourceState,
  occasion,
  employeeType,
}

extension ListTypeValue on ListType {
  String get value {
    switch (this) {
      case ListType.city:
        return 'city';
      case ListType.company:
        return 'company';
      case ListType.cafe:
        return 'cafeteria';
      case ListType.defaultList:
        return '';
      case ListType.status:
        return 'status';
      case ListType.vendor:
        return 'vendor';
      case ListType.sourceState:
        return 'sourceState';
      case ListType.occasion:
        return 'occasion';
      case ListType.employeeType:
        return 'employeeType';
    }
  }
}
