import 'package:core_flutter/core/utility/enum/device_type.dart';

extension DeviceTypeExtension on DeviceType {
  String get value => ["android_app", "ios_app", "web_app"][index];
}
