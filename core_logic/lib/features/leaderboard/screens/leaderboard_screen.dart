import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:core_logic/features/dashboard/widgets/dashboard_error_tile.dart';
import 'package:core_logic/features/leaderboard/bloc/leaderboard_bloc.dart';
import 'package:core_logic/features/leaderboard/bloc/leaderboard_event.dart';
import 'package:core_logic/features/leaderboard/bloc/leaderboard_state.dart';
import 'package:core_logic/features/leaderboard/repo/leaderboard_repository.dart';
import 'package:core_logic/features/leaderboard/widget/leaderboard_rank.dart';
import 'package:core_logic/features/utils/app_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The leaderboard: the best-ranked site managers of the latest week, with
/// their rostered days and grade. It has no filters.
class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LeaderboardBloc(repository: LeaderboardRepository())
        ..add(FetchLeaderboard()),
      child: const _LeaderboardScreenContent(),
    );
  }
}

class _LeaderboardScreenContent extends StatelessWidget {
  const _LeaderboardScreenContent();

  @override
  Widget build(BuildContext context) {
    final isWeb = AppUtils.isWebView(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The space other pages give their filter row, under the page title.
        if (isWeb) SizedBox(height: Dimens.dimen_28),
        const Separator(separatorType: SeparatorType.single),
        Expanded(
          child: BlocBuilder<LeaderboardBloc, LeaderboardState>(
            builder: (context, state) => switch (state) {
              LeaderboardInitial() ||
              LeaderboardLoading() =>
                Center(child: ProgressLoader.getFullScreenLoader()),
              LeaderboardError() => _scroll(
                  isWeb,
                  DashboardErrorTile(
                    onRetry: () =>
                        context.read<LeaderboardBloc>().add(FetchLeaderboard()),
                  ),
                ),
              LeaderboardLoaded(:final leaderboardData) =>
                leaderboardData.isEmpty
                    ? _buildEmpty()
                    : _scroll(
                        isWeb,
                        LayoutBuilder(
                          builder: (context, constraints) => LeaderboardRank(
                            leaderboardData: leaderboardData,
                            // The phone cards too when the web card would
                            // not fit, as in a narrow browser window.
                            compact: !isWeb ||
                                constraints.maxWidth <
                                    Dimens.getAdjustedDimen(
                                      LeaderboardRank.wideMinWidth,
                                    ),
                          ),
                        ),
                      ),
            },
          ),
        ),
      ],
    );
  }

  /// [child] in the page's scrolling body, with the page's own margins.
  Widget _scroll(bool isWeb, Widget child) {
    return SingleChildScrollView(
      padding: isWeb
          ? EdgeInsets.only(top: Dimens.dimen_28, bottom: Dimens.dimen_200)
          : EdgeInsets.fromLTRB(
              Dimens.dimen_16,
              Dimens.dimen_24,
              Dimens.dimen_16,
              Dimens.dimen_24,
            ),
      child: child,
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: HBTextView(
        data: inject<StringManager>().getText(key: 'no_leaderboard_data'),
        style: TextStyles.getSubHeadingS1Style(),
        textColor: HBColors.blackMedium,
        textAlignment: TextAlign.center,
      ),
    );
  }
}
