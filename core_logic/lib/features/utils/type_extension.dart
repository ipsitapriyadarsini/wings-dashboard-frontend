extension CheckDynamic on Object? {
  String getString({String defaultValue = ""}) {
    if (this == null || this is! String || this == "") {
      return defaultValue;
    }
    return toString();
  }

  int getInt({int defaultValue = 0}) {
    if (this == null || this is! int) {
      return defaultValue;
    }

    return this as int;
  }

  double getDouble({double defaultValue = 0.0}) {
    if (this == null || this is! double) {
      return defaultValue;
    }

    return this as double;
  }

  bool getBool({bool defaultValue = false}) {
    if (this == null || this is! bool) {
      return defaultValue;
    }
    return this as bool;
  }
}
