import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../embedded/wings_embedding.dart';
import '../features/utils/feature_images.dart';
import '../utility/hb_router.dart';
import 'wings_menu.dart';

/// Phone layout: a white header with a menu button and the app name, and the
/// navigation menu in a drawer. Inside a host app the header also has a
/// close button that goes back to the host.
class BaseLayoutMobile extends StatelessWidget {
  const BaseLayoutMobile({
    super.key,
    required this.child,
    required this.location,
  });

  final Widget child;
  final String location;

  @override
  Widget build(BuildContext context) {
    final selectedRoute = AppRoutes.values.firstWhere(
      (route) => route.fullPath == location,
      orElse: () => AppRoutes.dashboard,
    );

    return Scaffold(
      backgroundColor: HBColors.whitePrimary,
      appBar: _buildAppBar(selectedRoute),
      drawer: _MenuDrawer(selectedRoute: selectedRoute),
      body: child,
    );
  }

  PreferredSizeWidget _buildAppBar(AppRoutes selectedRoute) {
    final isDashboard = selectedRoute == AppRoutes.dashboard;
    return AppBar(
      backgroundColor: HBColors.whitePrimary,
      surfaceTintColor: HBColors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      // Menu icon at 16 from the edge, title 8 after it.
      leadingWidth: Dimens.dimen_40,
      titleSpacing: Dimens.dimen_8,
      leading: Builder(
        builder: (context) => HbGestureDetector(
          onTap: isDashboard
              ? () => Scaffold.of(context).openDrawer()
              : () => context.go(AppRoutes.dashboard.fullPath),
          child: Padding(
            padding: EdgeInsets.only(left: Dimens.dimen_16),
            child: HBImages.getLocalSVGImage(
              isDashboard ? HBImages.hamburger : HBImages.toolbarBackPurple,
              context,
              width: Dimens.dimen_24,
              height: Dimens.dimen_24,
            ),
          ),
        ),
      ),
      title: HBTextView(
        data: isDashboard
            ? inject<StringManager>().getText(key: 'wings_app_name')
            : selectedRoute.pageTitle,
        style: TextStyles.getHeadingH4Style(),
        textColor: HBColors.blackHigh,
      ),
      actions: [
        if (WingsEmbedding.isEmbedded) const WingsCloseButton(),
      ],
    );
  }
}

/// The same destinations as the web sidebar, in a purple drawer.
class _MenuDrawer extends StatelessWidget {
  const _MenuDrawer({required this.selectedRoute});

  final AppRoutes selectedRoute;

  @override
  Widget build(BuildContext context) {
    final entries = menuEntries;

    return Drawer(
      backgroundColor: HBColors.purplePrimary,
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(vertical: Dimens.dimen_16),
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Dimens.dimen_16,
                vertical: Dimens.dimen_12,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: HBImages.getLocalSVGImage(
                  FeatureImages.wingsLogo,
                  context,
                  width: Dimens.dimen_112,
                  height: Dimens.dimen_28,
                ),
              ),
            ),
            SizedBox(height: Dimens.dimen_16),
            for (final entry in entries) ...[
              WingsMenuItem(
                label: entry.label,
                iconPath: entry.route == selectedRoute
                    ? entry.iconSelected
                    : entry.iconUnselected,
                isSelected: entry.route == selectedRoute,
                onTap: () {
                  Navigator.of(context).pop();
                  context.go(entry.route.fullPath);
                },
              ),
              SizedBox(height: Dimens.dimen_2),
            ],
          ],
        ),
      ),
    );
  }
}

/// Leaves the dashboard and goes back to the app it was opened from. Needed
/// on iOS, which has no back button.
class WingsCloseButton extends StatelessWidget {
  const WingsCloseButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: Dimens.dimen_8),
      child: IconButton(
        onPressed: WingsEmbedding.onExit,
        icon: Icon(
          Icons.close_rounded,
          color: HBColors.purplePrimary,
          size: Dimens.dimen_24,
        ),
      ),
    );
  }
}
