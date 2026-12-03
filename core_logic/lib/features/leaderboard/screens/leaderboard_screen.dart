
import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:core_logic/features/leaderboard/bloc/leaderboard_bloc.dart';
import 'package:core_logic/features/leaderboard/bloc/leaderboard_event.dart';
import 'package:core_logic/features/leaderboard/bloc/leaderboard_state.dart';
// import 'package:core_logic/features/leaderboard/model/leaderboard_model.dart';
import 'package:core_logic/features/leaderboard/repo/leaderboard_repository.dart';
import 'package:core_logic/features/leaderboard/widget/leaderboard_mobile_display_card_widget.dart';
import 'package:core_logic/features/leaderboard/widget/leaderboard_rank.dart';
import 'package:core_logic/features/leaderboard/widget/leaderboard_web_display_card_widget.dart';
import 'package:core_logic/features/utils/app_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LeaderboardBloc(
          repository: LeaderboardRepository(),
        )..add(FetchLeaderboard());
      },
      child: const _LeaderboardScreenContent(),
    );
  }
}

class _LeaderboardScreenContent extends StatelessWidget {
  const _LeaderboardScreenContent();

  @override
  Widget build(BuildContext context) {
    final isWeb = AppUtils.isWebView(context);
    final strings = inject<StringManager>();

    return BlocBuilder<LeaderboardBloc, LeaderboardState>(
      builder: (context, state) {
        if (state is LeaderboardInitial ||
            state is LeaderboardLoading) {
          return Center(
            child: ProgressLoader.getFullScreenLoader(),
          );
        }

        if (state is LeaderboardError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                HBTextView(
                  data: state.failure.toString(),
                  style: TextStyles.getSubHeadingS1Style(),
                  textColor: HBColors.blackMedium,
                  textAlignment: TextAlign.center,
                ),
                TextButton(
                  onPressed: () {
                    context
                        .read<LeaderboardBloc>()
                        .add(FetchLeaderboard());
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        if (state is LeaderboardLoaded) {
          if (state.leaderboardData.isEmpty) {
            return Center(
              child: HBTextView(
                data: strings.getText(key: 'no_leaderboard_data'),
                style: TextStyles.getSubHeadingS1Style(),
                textColor: HBColors.blackMedium,
                textAlignment: TextAlign.center,
              ),
            );
          }

          return SingleChildScrollView(
            child: _buildLeaderboard(
              state,
              isWeb: isWeb,
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildLeaderboard(
    LeaderboardLoaded state, {
    required bool isWeb,
  }) {
    final rows = state.leaderboardData;
    final labels = state.labels;

    final cards = rows.map<Widget>((row) {
      if (isWeb) {
        return LeaderboardWebDisplayCardWidget(
          leaderboardData: row,
          labels: labels,
        );
      }

      return LeaderboardMobileDisplayCardWidget(
        leaderboardData: row,
        labels: labels,
      );
    }).toList(growable: false);

    if (isWeb) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: LeaderboardRank(
              cards: cards,
              leaderboardData: rows,
            ),
          ),
          const Expanded(
            child: SizedBox.shrink(),
          ),
        ],
      );
    }

    return LeaderboardRank(
      cards: cards,
      leaderboardData: rows,
    );
  }
}
