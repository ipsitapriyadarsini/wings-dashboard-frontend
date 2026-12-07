import 'package:core_flutter/core/localization/hb_locales.dart';
import 'package:core_flutter/core/localization/hb_localization_delegate.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart' as dimen;
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'features/access/widgets/access_gate.dart';
import 'features/utils/platform_specific_import/platform_admin_session.dart';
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

  final session = readAdminSession();
  // Read by the app shell for the user's name in the top bar.
  if (!inject.isRegistered<AdminSession>()) {
    inject.registerSingleton<AdminSession>(session);
  }
  ApiConfig.init(
    session: session,
    hostBaseUrl: currentHostBaseUrl(),
  );
  // Not logged in to the admin app on this domain.
  if (ApiConfig.accessToken == null && redirectToAdminLogin()) return;

  await setupNetworkInjection(
    baseUrl: ApiConfig.baseUrl,
    headers: ApiConfig.headers,
    // The admin login expired or was revoked (401).
    onLogout: redirectToAdminLogin,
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
        // Flutter's own texts and date formats; without them the date range
        // calendar cannot name its months.
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        HBLocalizationDelegate(throughCustomModule: true),
      ],
      supportedLocales: HBLocales.locales,
      builder: (context, child) {
        dimen.Dimens.initDimens(context);
        // No page is built until the user's access is known.
        return AccessGate(child: child!);
      },
      routerConfig: inject<HBRouter>().router,
    );
  }
}
