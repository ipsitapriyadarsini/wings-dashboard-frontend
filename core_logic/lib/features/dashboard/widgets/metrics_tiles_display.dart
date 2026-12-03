import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/metrics_tiles_bloc.dart';
import '../bloc/metrics_tiles_state.dart';
import 'dashboard_error_tile.dart';
import 'dashboard_shimmer.dart';
import 'operations_summary_section.dart';

class MetricsTilesDisplay extends StatelessWidget {
  final MetricsTilesBloc? bloc;
  final bool compact;
  final VoidCallback onRetry;
  final double? errorMinHeight;
  final VoidCallback? onTileTap;

  const MetricsTilesDisplay({
    super.key,
    this.bloc,
    required this.compact,
    required this.onRetry,
    this.errorMinHeight,
    this.onTileTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MetricsTilesBloc, MetricsTilesState>(
      bloc: bloc,
      builder: (context, state) => switch (state) {
        MetricsTilesLoading() => OperationsSummaryShimmer(compact: compact),
        MetricsTilesError() => DashboardErrorTile(
            onRetry: onRetry,
            minHeight: errorMinHeight ?? (compact ? 200 : 172),
          ),
        MetricsTilesLoaded(:final summary) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTileTap,
            child: OperationsSummarySection(
              summary: summary,
              compact: compact,
            ),
          ),
      },
    );
  }
}
