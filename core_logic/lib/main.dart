import 'package:core_flutter/core/localization/hb_locales.dart';
import 'package:core_flutter/core/localization/hb_localization_delegate.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart' as dimen;
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import 'features/utils/platform_specific_import/platform_url_strategy.dart';
import 'url_constants/url_constants.dart';
import 'utility/hb_router.dart';
import 'utility/injection.dart';

void main() => entry();

Future<void> entry() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureUrl();
  await setupSharedPreferenceInjection(setEmptyPrefix: true);
  await setupLibraryInjection();
  await setupLocalInjection();
  await setupNetworkInjection(
    baseUrl: ApiConfig.baseUrl,
    headers: ApiConfig.headers,
  );
  runApp(const CoreLogicApp());
}

class CoreLogicApp extends StatelessWidget {
  const CoreLogicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Wings Dashboard',
      localizationsDelegates: [
        HBLocalizationDelegate(throughCustomModule: true),
      ],
      supportedLocales: HBLocales.locales,
      builder: (context, child) {
        dimen.Dimens.initDimens(context);
        return child!;
      },
      routerConfig: inject<HBRouter>().router,
    );
  }
}
