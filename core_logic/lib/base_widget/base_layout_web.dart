import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/utils/feature_images.dart';
import '../utility/hb_router.dart';

class BaseLayoutWeb extends StatelessWidget {
  const BaseLayoutWeb({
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
      backgroundColor: HBColors.purplePrimary,
      appBar: AppBar(
        backgroundColor: HBColors.purplePrimary,
        automaticallyImplyLeading: false,
        toolbarHeight: Dimens.dimen_64,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: Dimens.dimen_18,
              ),
              child: HBImages.getLocalSVGImage(
                FeatureImages.wingsLogo,
                context,
                width: Dimens.dimen_112,
                height: Dimens.dimen_28,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(right: Dimens.dimen_28),
              child: HBImages.getLocalSVGImage(
                FeatureImages.userIcon,
                context,
                width: Dimens.dimen_36,
                height: Dimens.dimen_36,
              ),
            ),
          ],
        ),
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LeftMenu(selectedRoute: selectedRoute),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: HBColors.whitePrimary,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(Dimens.dimen_28),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      left: Dimens.dimen_28,
                      right: Dimens.dimen_28,
                      top: Dimens.dimen_24,
                    ),
                    child: HBTextView(
                      data: selectedRoute.pageTitle,
                      style: TextStyles.getDisplayD4Style(),
                      textColor: HBColors.blackHigh,
                    ),
                  ),
                  Expanded(child: child),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeftMenu extends StatelessWidget {
  const _LeftMenu({required this.selectedRoute});

  final AppRoutes selectedRoute;

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.only(top: Dimens.dimen_16),
          width: MediaQuery.of(context).size.width * 0.2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_8),
                child: Container(
                  height: 1,
                  color: HBColors.purpleAccentPrimary.withOpacity(0.5),
                ),
              ),
              SizedBox(height: Dimens.dimen_28),
              ..._getMenuListWidgets(context, selectedRoute),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _getMenuListWidgets(
    BuildContext context,
    AppRoutes selectedRoute,
  ) {
    final items = <_MenuEntry>[
      _MenuEntry(
        route: AppRoutes.dashboard,
        label: AppRoutes.dashboard.title,
        iconSelected: FeatureImages.dashboardActive,
        iconUnselected: FeatureImages.dashboard,
      ),
      _MenuEntry(
        route: AppRoutes.scorecards,
        label: AppRoutes.scorecards.title,
        iconSelected: FeatureImages.scorecardActive,
        iconUnselected: FeatureImages.scorecard,
      ),
      _MenuEntry(
        route: AppRoutes.attendance,
        label: AppRoutes.attendance.title,
        iconSelected: FeatureImages.attendanceActive,
        iconUnselected: FeatureImages.attendance,
      ),
      _MenuEntry(
        route: AppRoutes.checklist,
        label: AppRoutes.checklist.title,
        iconSelected: FeatureImages.checklistActive,
        iconUnselected: FeatureImages.checklist,
      ),
      _MenuEntry(
        route: AppRoutes.rating,
        label: AppRoutes.rating.title,
        iconSelected: FeatureImages.ratingActive,
        iconUnselected: FeatureImages.rating,
      ),
      _MenuEntry(
        route: AppRoutes.documents,
        label: AppRoutes.documents.title,
        iconSelected: FeatureImages.documentsActive,
        iconUnselected: FeatureImages.documents,
      ),
      _MenuEntry(
        route: AppRoutes.leaderboard,
        label: AppRoutes.leaderboard.title,
        iconSelected: FeatureImages.leaderboardActive,
        iconUnselected: FeatureImages.leaderboard,
      ),
    ];

    final widgets = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final e = items[i];
      final isSelected = e.route == selectedRoute;
      widgets.add(
        _WingsMenuItem(
          label: e.label,
          iconPath: isSelected ? e.iconSelected : e.iconUnselected,
          isSelected: isSelected,
          onTap: () => context.go(e.route.fullPath),
        ),
      );
      if (i < items.length - 1) {
        widgets.add(SizedBox(height: Dimens.dimen_2));
      }
    }
    return widgets;
  }
}

class _MenuEntry {
  final AppRoutes route;
  final String label;
  final String iconSelected;
  final String iconUnselected;

  const _MenuEntry({
    required this.route,
    required this.label,
    required this.iconSelected,
    required this.iconUnselected,
  });
}

class _WingsMenuItem extends StatelessWidget {
  final String label;
  final String iconPath;
  final bool isSelected;
  final VoidCallback onTap;

  const _WingsMenuItem({
    required this.label,
    required this.iconPath,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HbGestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: Dimens.dimen_16),
        padding: EdgeInsets.all(Dimens.dimen_12),
        decoration: BoxDecoration(
          color: isSelected ? HBColors.yellowPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(Dimens.dimen_8),
        ),
        child: Row(
          children: [
            HBImages.getLocalSVGImage(
              iconPath,
              context,
              width: Dimens.dimen_24,
              height: Dimens.dimen_24,
            ),
            SizedBox(width: Dimens.dimen_8),
            Expanded(
              child: HBTextView(
                data: label,
                style: TextStyles.getHeadingH4Style(),
                textColor:
                    isSelected ? HBColors.blackHigh : HBColors.whitePrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
