import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../dashboard/widgets/dashboard_error_tile.dart';
import 'section_bloc.dart';

/// One section of a page for the state of its request: [placeholder] while it
/// loads, the error tile when it fails, and [builder] once the data is in.
/// [onRetry] sends only this section's request again.
class SectionView<T> extends StatelessWidget {
  final SectionBloc<T> bloc;
  final Widget placeholder;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  /// Height of the error tile, close to the section's own so the page does
  /// not jump.
  final double errorMinHeight;

  const SectionView({
    super.key,
    required this.bloc,
    required this.placeholder,
    required this.onRetry,
    required this.builder,
    this.errorMinHeight = 220,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SectionBloc<T>, SectionState<T>>(
      bloc: bloc,
      builder: (context, state) => switch (state) {
        SectionLoading<T>() => placeholder,
        SectionFailed<T>() => DashboardErrorTile(
            onRetry: onRetry,
            minHeight: errorMinHeight,
          ),
        SectionLoaded<T>(:final data) => builder(data),
      },
    );
  }
}
