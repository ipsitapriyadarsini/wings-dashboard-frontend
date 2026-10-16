import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:core_flutter/core/utility/current_platform.dart';

import 'hb_router.dart';
import 'safe_string_manager.dart';

Future<void> setupLocalInjection() async {
  if (!inject.isRegistered<StringManager>()) {
    inject.registerLazySingleton<StringManager>(() => SafeStringManager());
  }
  if (!inject.isRegistered<CurrentPlatform>()) {
    inject.registerFactory<CurrentPlatform>(() => CurrentPlatform());
  }
  if (!inject.isRegistered<HBRouter>()) {
    inject.registerLazySingleton(() => HBRouter());
  }
}
