import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../base_widget/base_layout_mobile.dart';
import '../../../embedded/wings_embedding.dart';
import '../../dashboard/widgets/dashboard_error_tile.dart';
import '../bloc/access_cubit.dart';
import '../bloc/access_state.dart';
import 'no_access_screen.dart';

/// Stands in front of the whole app until the signed-in user's access is
/// known, and lets only a user with a dashboard role through to [child].
///
/// Pages are built only once access is granted, so none of them has to deal
/// with a user who may not be there.
class AccessGate extends StatefulWidget {
  final Widget child;

  const AccessGate({super.key, required this.child});

  @override
  State<AccessGate> createState() => _AccessGateState();
}

class _AccessGateState extends State<AccessGate> {
  final AccessCubit _cubit = AccessCubit();

  @override
  void initState() {
    super.initState();
    _cubit.check();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AccessCubit, AccessState>(
      bloc: _cubit,
      builder: (context, state) => switch (state) {
        AccessGranted() => widget.child,
        AccessChecking() => _page(ProgressLoader.getFullScreenLoader()),
        AccessDenied(:final reason) => _page(NoAccessScreen(reason: reason)),
        AccessCheckFailed() => _page(
            // The tile fills the room it is given, so it is given a tile's.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Dimens.dimen_400,
                maxHeight: Dimens.dimen_220,
              ),
              child: DashboardErrorTile(onRetry: _cubit.check),
            ),
          ),
      },
    );
  }

  /// A blank page with [content] in its middle, for the states that show
  /// instead of the app. Inside a host app it keeps a close button, so a
  /// user without access can still leave.
  Widget _page(Widget content) {
    return Material(
      color: HBColors.whitePrimary,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.all(Dimens.dimen_24),
            child: Center(child: content),
          ),
          if (WingsEmbedding.isEmbedded)
            const SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: WingsCloseButton(),
              ),
            ),
        ],
      ),
    );
  }
}
