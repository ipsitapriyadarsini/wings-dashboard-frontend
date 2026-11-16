import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/utils/feature_images.dart';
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
