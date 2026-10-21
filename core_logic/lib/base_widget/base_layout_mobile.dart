import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/utils/feature_images.dart';
import '../utility/hb_router.dart';
import 'wings_menu.dart';

/// Phone layout: a white header with a menu button, the app name and a
/// notifications bell, and the navigation menu in a drawer.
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
      appBar: _buildAppBar(),
      drawer: _MenuDrawer(selectedRoute: selectedRoute),
      body: child,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: HBColors.whitePrimary,
      surfaceTintColor: HBColors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      titleSpacing: 0,
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu, color: HBColors.purplePrimary),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      title: HBTextView(
        data: inject<StringManager>().getText(key: 'wings_app_name'),
        style: TextStyles.getHeadingH2Style(),
        textColor: HBColors.blackHigh,
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: Dimens.dimen_16),
          child: const _NotificationBell(),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: const Separator(separatorType: SeparatorType.single),
      ),
    );
  }
}

/// A bell with an orange dot marking unread notifications.
class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(
          Icons.notifications,
          size: Dimens.dimen_28,
          color: HBColors.purplePrimary,
        ),
        Positioned(
          top: 0,
          right: 0,
          child: Container(
            width: Dimens.dimen_8,
            height: Dimens.dimen_8,
            decoration: const BoxDecoration(
              color: HBColors.orangePrimary,
              shape: BoxShape.circle,
            ),
          ),
        ),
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
