import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/utils/feature_images.dart';
import '../features/utils/platform_specific_import/platform_admin_session.dart';
import '../utility/hb_router.dart';
import 'wings_menu.dart';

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
        titleSpacing: Dimens.dimen_28,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            HBImages.getLocalSVGImage(
              FeatureImages.wingsLogo,
              context,
              height: Dimens.dimen_28,
            ),
            _buildUserInfo(context),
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
              child: Padding(
                padding: EdgeInsets.only(
                  left: Dimens.dimen_64,
                  right: Dimens.dimen_64,
                  top: Dimens.dimen_28,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HBTextView(
                      data: selectedRoute.pageTitle,
                      style: TextStyles.getDisplayD3Style(),
                      textColor: HBColors.blackHigh,
                    ),
                    Expanded(
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(
                          context,
                        ).copyWith(scrollbars: false),
                        child: child,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The logged-in user's name (when known) and avatar, at the right of the
  /// top bar.
  Widget _buildUserInfo(BuildContext context) {
    final userName = inject<AdminSession>().userName ?? '';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (userName.isNotEmpty) ...[
          HBTextView(
            data: userName,
            style: TextStyles.getHeadingH2Style(),
            textColor: HBColors.whitePrimary,
            maxLines: 1,
            textOverflow: TextOverflow.ellipsis,
          ),
          SizedBox(width: Dimens.dimen_8),
        ],
        HBImages.getLocalSVGImage(
          FeatureImages.userIcon,
          context,
          width: Dimens.dimen_36,
          height: Dimens.dimen_36,
        ),
      ],
    );
  }
}

class _LeftMenu extends StatelessWidget {
  const _LeftMenu({required this.selectedRoute});

  final AppRoutes selectedRoute;

  static const double _width = 260;

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.only(top: Dimens.dimen_8),
          width: Dimens.getAdjustedDimen(_width),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_16),
                child: Container(
                  height: 1,
                  color: HBColors.purpleAccentPrimary.withValues(alpha: 0.5),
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
    final items = menuEntries;

    final widgets = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final e = items[i];
      final isSelected = e.route == selectedRoute;
      widgets.add(
        WingsMenuItem(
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
