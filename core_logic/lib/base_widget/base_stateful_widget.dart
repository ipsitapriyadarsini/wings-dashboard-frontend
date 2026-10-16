import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../features/utils/app_utils.dart';

abstract class BaseStatefulWidget extends StatefulWidget {
  final bool handleBack;
  final String? location;
  final bool showTransparentLoader;
  final bool resizeToAvoidBottomInset;
  final bool showFullScreenLoader;
  final bool shouldAddResponsiveWrapper;
  final bool shouldCallConfig;
  final bool backgroundColor;
  final bool showFoodPartnerDropdown;
  final bool useAppShell;

  const BaseStatefulWidget({
    super.key,
    this.handleBack = false,
    this.showTransparentLoader = false,
    this.resizeToAvoidBottomInset = true,
    this.showFullScreenLoader = false,
    this.location,
    this.shouldAddResponsiveWrapper = true,
    this.shouldCallConfig = false,
    this.backgroundColor = false,
    this.showFoodPartnerDropdown = false,
    this.useAppShell = false,
  });
}

abstract class BaseState<T extends BaseStatefulWidget> extends State<T> {
  bool showTransparentLoader = false;
  bool resizeToAvoidBottomInset = true;
  bool showFullScreenLoader = false;

  @override
  void initState() {
    super.initState();
    showTransparentLoader = widget.showTransparentLoader;
    resizeToAvoidBottomInset = widget.resizeToAvoidBottomInset;
    showFullScreenLoader = widget.showFullScreenLoader;
  }

  void toggleTransparentLoader(bool show) {
    setState(() {
      showTransparentLoader = show;
    });
  }

  @protected
  PreferredSizeWidget? getAppBarMobile() => null;

  @protected
  Widget? getFloatingActionButton() => null;

  @protected
  Widget? getBottomNavigationBar(BuildContext context) => null;

  @protected
  Widget getBody(BuildContext context);

  Future<bool> onWillPop() async => true;

  @override
  Widget build(BuildContext context) => mainUI();

  Widget mainUI() {
    if (widget.handleBack) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          await onWillPop();
        },
        child: buildScaffold(context),
      );
    }
    return buildScaffold(context);
  }

  Widget layoutBuilderWrapper(Widget childWidget) {
    return LayoutBuilder(
      builder: (context, child) => ResponsiveScaledBox(
        width: ResponsiveValue<double>(context, conditionalValues: [
          const Condition.between(start: 750, end: 1062, value: 1062),
          Condition.between(
              start: 1062, end: double.maxFinite.toInt(), value: 1500),
        ]).value,
        child: childWidget,
      ),
    );
  }

  Widget buildScaffold(BuildContext context) {
    if (AppUtils.isWebView(context)) {
      final body = Stack(
        children: [
          Column(children: [Expanded(child: getBody(context))]),
          Visibility(
            visible: showTransparentLoader || showFullScreenLoader,
            child: ProgressLoader.getFullScreenLoader(
              roundedTop: widget.location != null,
              backgroundColor: HBColors.primaryBackground.withOpacity(0.5),
            ),
          ),
        ],
      );
      final safe = SafeArea(child: body);
      return widget.shouldAddResponsiveWrapper
          ? layoutBuilderWrapper(safe)
          : getBody(context);
    }

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        backgroundColor: widget.backgroundColor
            ? HBColors.primaryBackground
            : HBColors.secondaryBackground,
        appBar: showFullScreenLoader ? null : getAppBarMobile(),
        bottomNavigationBar: getBottomNavigationBar(context),
        floatingActionButton: getFloatingActionButton(),
        body: SafeArea(
          top: false,
          child: Stack(
            children: [
              Column(children: [Expanded(child: getBody(context))]),
              Visibility(
                visible: showTransparentLoader || showFullScreenLoader,
                child: ProgressLoader.getFullScreenLoader(
                  backgroundColor: HBColors.primaryBackground.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
