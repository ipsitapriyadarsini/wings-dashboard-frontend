import 'dart:convert';

import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/localization/hb_localization_delegate.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart' as dimen;
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:core_flutter/core/utility/current_platform.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../features/access/widgets/access_gate.dart';
import '../utility/hb_router.dart';
import 'wings_embedding.dart';

/// The Wings dashboard inside another Flutter app, such as the ops app for
/// area managers and city ops heads.
///
/// It runs on the host's own setup: the host's network layer, so its calls
/// carry the host's login and go to the host's backend, and the host's
/// shared preferences. What it brings is its own: a router on its own
/// navigator, its strings, and a close button that calls [onExit] (also
/// called by back on the dashboard).
///
/// While it is open its strings are added to the shared string table, which
/// core_flutter keeps in one global map; the host's table is put back when it
/// closes.
class WingsDashboardModule extends StatefulWidget {
  /// Called when the user leaves the dashboard. The host pops its route with
  /// `Navigator.pop`: the module blocks `maybePop` so that Android back goes
  /// through its own pages first.
  final VoidCallback onExit;

  const WingsDashboardModule({super.key, required this.onExit});

  @override
  State<WingsDashboardModule> createState() => _WingsDashboardModuleState();
}

class _WingsDashboardModuleState extends State<WingsDashboardModule> {
  static const String _stringsPath =
      'packages/core_logic/lib/res/strings/en.json';

  /// The host's strings, put back when the dashboard closes.
  Map<String, dynamic>? _hostStrings;
  late final Future<void> _ready = _prepare();
  late final HBRouter _router;

  // Its own navigator key: the host's MaterialApp already uses the shared
  // NavigationService key, and one key cannot serve two navigators.
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WingsEmbedding.onExit = widget.onExit;
    _router = HBRouter(navigatorKey: _navigatorKey);
    if (inject.isRegistered<HBRouter>()) inject.unregister<HBRouter>();
    inject.registerSingleton<HBRouter>(_router);
    if (!inject.isRegistered<CurrentPlatform>()) {
      inject.registerFactory<CurrentPlatform>(() => CurrentPlatform());
    }
  }

  Future<void> _prepare() async {
    final wingsStrings = json.decode(await rootBundle.loadString(_stringsPath))
        as Map<String, dynamic>;
    if (!mounted) return;
    _hostStrings = selectedLanguageFeatures;
    selectedLanguageFeatures = {..._hostStrings!, ...wingsStrings};
  }

  @override
  void dispose() {
    final hostStrings = _hostStrings;
    if (hostStrings != null) selectedLanguageFeatures = hostStrings;
    if (inject.isRegistered<HBRouter>() && inject<HBRouter>() == _router) {
      inject.unregister<HBRouter>();
    }
    if (WingsEmbedding.onExit == widget.onExit) WingsEmbedding.onExit = null;
    _router.router.dispose();
    super.dispose();
  }

  /// Android back while the dashboard is open, in the order the screens
  /// suggest: an open menu, sheet or filters page closes first; a page opened
  /// from the menu goes back to the dashboard, as its back arrow does; on the
  /// dashboard the user leaves.
  Future<void> _onBack() async {
    if (_navigatorKey.currentState == null) {
      // Still loading.
      widget.onExit();
      return;
    }
    final router = _router.router;
    if (await router.routerDelegate.popRoute()) return;
    final dashboard = AppRoutes.dashboard.fullPath;
    if (router.routerDelegate.currentConfiguration.uri.path != dashboard) {
      router.go(dashboard);
      return;
    }
    widget.onExit();
  }

  @override
  Widget build(BuildContext context) {
    // The host's route does not pop on back; [_onBack] decides.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: _buildApp(),
    );
  }

  Widget _buildApp() {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return ProgressLoader.getFullScreenLoader();
        }
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Wings Dashboard',
          // Flutter's own texts and date formats, for the date calendar.
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            dimen.Dimens.initDimens(context);
            return AccessGate(child: child!);
          },
          routerConfig: _router.router,
          // Pass back-button state up to the host's navigator. Kept here, the
          // dashboard would tell Android it has nothing to go back to, and
          // Android would close the host app on back.
          onNavigationNotification: (_) => false,
        );
      },
    );
  }
}
