import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';

import '../features/utils/feature_images.dart';
import '../utility/hb_router.dart';

/// One destination in the navigation menu (web sidebar and mobile drawer).
class MenuEntry {
  final AppRoutes route;
  final String label;
  final String iconSelected;
  final String iconUnselected;

  const MenuEntry({
    required this.route,
    required this.label,
    required this.iconSelected,
    required this.iconUnselected,
  });
}

/// The navigation menu's destinations, in display order.
List<MenuEntry> get menuEntries => [
      MenuEntry(
        route: AppRoutes.dashboard,
        label: AppRoutes.dashboard.title,
        iconSelected: FeatureImages.dashboardActive,
        iconUnselected: FeatureImages.dashboard,
      ),
      MenuEntry(
        route: AppRoutes.scorecards,
        label: AppRoutes.scorecards.title,
        iconSelected: FeatureImages.scorecardActive,
        iconUnselected: FeatureImages.scorecard,
      ),
      MenuEntry(
        route: AppRoutes.attendance,
        label: AppRoutes.attendance.title,
        iconSelected: FeatureImages.attendanceActive,
        iconUnselected: FeatureImages.attendance,
      ),
      MenuEntry(
        route: AppRoutes.checklist,
        label: AppRoutes.checklist.title,
        iconSelected: FeatureImages.checklistActive,
        iconUnselected: FeatureImages.checklist,
      ),
      MenuEntry(
        route: AppRoutes.rating,
        label: AppRoutes.rating.title,
        iconSelected: FeatureImages.ratingActive,
        iconUnselected: FeatureImages.rating,
      ),
      MenuEntry(
        route: AppRoutes.documents,
        label: AppRoutes.documents.title,
        iconSelected: FeatureImages.documentsActive,
        iconUnselected: FeatureImages.documents,
      ),
      MenuEntry(
        route: AppRoutes.leaderboard,
        label: AppRoutes.leaderboard.title,
        iconSelected: FeatureImages.leaderboardActive,
        iconUnselected: FeatureImages.leaderboard,
      ),
    ];

/// A menu row: icon and label on a purple background, yellow when selected.
class WingsMenuItem extends StatelessWidget {
  final String label;
  final String iconPath;
  final bool isSelected;
  final VoidCallback onTap;

  const WingsMenuItem({
    super.key,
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
