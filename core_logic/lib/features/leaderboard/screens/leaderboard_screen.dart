import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_logic/features/leaderboard/bloc/leaderboard_bloc.dart';
import 'package:core_logic/features/leaderboard/bloc/leaderboard_event.dart';
import 'package:core_logic/features/leaderboard/bloc/leaderboard_state.dart';
import 'package:core_logic/features/leaderboard/model/leaderboard_model.dart';
import 'package:core_logic/features/leaderboard/repo/leaderboard_repository.dart';
import 'package:core_logic/features/leaderboard/widget/leaderboard_mobile_display_card_widget.dart';
import 'package:core_logic/features/leaderboard/widget/leaderboard_rank.dart';
import 'package:core_logic/features/leaderboard/widget/leaderboard_web_display_card_widget.dart';
import 'package:core_logic/features/utils/app_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  static final List<Rows> _dummyRows = [
    Rows(
      rank: 1,
      userId: 'DEMO001',
      name: 'Site Manager 1',
      totalRosters: 50,
      grade: 'A+',
      movement: 'up',
    ),
    Rows(
      rank: 2,
      userId: 'DEMO002',
      name: 'Site Manager 2',
      totalRosters: 46,
      grade: 'A',
      movement: 'same',
    ),
    Rows(
      rank: 3,
      userId: 'DEMO003',
      name: 'Site Manager 3',
      totalRosters: 42,
      grade: 'B+',
      movement: 'down',
    ),
  ];

  Widget get body => BlocProvider(
        create: (_) => LeaderboardBloc(repository: LeaderboardRepository())
          ..add(FetchLeaderboard()),
        child: BlocBuilder<LeaderboardBloc, LeaderboardState>(
          builder: (context, state) {
            return switch (state) {
              LeaderboardInitial() ||
              LeaderboardLoading() =>
                Center(child: ProgressLoader.getFullScreenLoader()),
              LeaderboardError() => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.failure.toString()),
                      TextButton(
                        onPressed: () => context
                            .read<LeaderboardBloc>()
                            .add(FetchLeaderboard()),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              LeaderboardLoaded() => _buildLeaderboard(context, state),
            };
          },
        ),
      );

  @override
  Widget build(BuildContext context) => body;

  Widget _buildLeaderboard(BuildContext context, LeaderboardLoaded state) {
    final rows = state.leaderboardData.isEmpty ? _dummyRows : state.leaderboardData;
    final labels = state.labels;
    final isWeb = AppUtils.isWebView(context);
    final cards = rows
        .map<Widget>(
          (row) => isWeb
              ? LeaderboardWebDisplayCardWidget(
                  leaderboardData: row,
                  labels: labels,
                )
              : LeaderboardMobileDisplayCardWidget(
                  leaderboardData: row,
                  labels: labels,
                ),
        )
        .toList(growable: false);

    if (isWeb) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: LeaderboardRank(cards: cards, leaderboardData: rows)),
          Expanded(child: Container()),
        ],
      );
    }

    return LeaderboardRank(cards: cards, leaderboardData: rows);
  }
}
