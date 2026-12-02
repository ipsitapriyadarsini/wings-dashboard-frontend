import 'package:core_flutter/core/ds_widgets/button/buttonTypeEnum/hb_button_type.dart';
import 'package:core_flutter/core/ds_widgets/button/widget/hb_button.dart';
import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../filters/model/filter_date_range.dart';
import '../../filters/screen/filter_home_screen/model/enums.dart'
    as filter_enums;
import '../../filters/screen/filter_home_screen/model/models.dart';
import '../../filters/screen/multi_selection_filter/model/mutli_selection_list_type.dart';
import '../../filters/utils/filter_launcher.dart';
import '../../filters/utils/filter_presets.dart';
import '../../filters/widgets/filter_header.dart';
import '../../utils/app_utils.dart';
import '../bloc/rating_bloc.dart';
import '../bloc/rating_event.dart';
import '../bloc/rating_rankings_bloc.dart';
import '../bloc/rating_rankings_event.dart';
import '../bloc/rating_rankings_state.dart';
import '../bloc/rating_state.dart';
import '../widgets/avg_rating_trend_card.dart';
import '../widgets/cafe_vendor_breakdown_card.dart';
import '../widgets/feedback_breakdown_card.dart';
import '../widgets/negative_rating_breakdown.dart';
import '../widgets/rating_summary_section.dart';

class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  static const String _defaultDateFilter = 'last_month';

  SelectedFilter _selectedFilter = SelectedFilter(
    dateRangeSelected: [],
    optionsSelected: {},
    filterUpdatedByUser: false,
    responseObject: null,
  );

  final FilterDateRange _dateRange = FilterDateRange.yesterday();

  final RatingBloc _ratingBloc = RatingBloc();
  final RatingRankingsBloc _rankingsBloc = RatingRankingsBloc();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ratingBloc.close();
    _rankingsBloc.close();
    super.dispose();
  }

  String get _dateFilterKey =>
      _selectedFilter.selectedDateFilterKey ?? _defaultDateFilter;

  void _load() {
    final dateFilter = _dateFilterKey;
    _ratingBloc.add(RefreshRating(dateFilter));
    _rankingsBloc.add(LoadRankings(dateFilter: dateFilter));
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = AppUtils.isWebView(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding:
              EdgeInsets.symmetric(horizontal: isWeb ? 0 : Dimens.dimen_16),
          child: FilterHeader(
            scrollable: !isWeb,
            dateLabel: FilterLauncher.dateRangeLabel(_selectedFilter),
            onOpenFilter: _openFilter,
          ),
        ),
        const Separator(separatorType: SeparatorType.single),
        Expanded(child: _buildBody(isWeb)),
      ],
    );
  }

  Widget _buildBody(bool isWeb) {
    return BlocBuilder<RatingBloc, RatingState>(
      bloc: _ratingBloc,
      builder: (context, state) {
        switch (state) {
          case RatingInitial():
          case RatingLoading():
            return Center(child: ProgressLoader.getFullScreenLoader());
          case RatingError():
            return _buildError();
          case RatingLoaded():
            return _buildLoaded(state, isWeb);
        }
      },
    );
  }

  Widget _buildLoaded(RatingLoaded data, bool isWeb) {
    final donut =
        FeedbackBreakdownCard(data: data.distribution, compact: !isWeb);
    final trend =
        AvgRatingTrendCard(trend: data.distribution.trend, compact: !isWeb);
    final breakdown = BlocBuilder<RatingRankingsBloc, RatingRankingsState>(
      bloc: _rankingsBloc,
      builder: (context, state) => CafeVendorBreakdownCard(
        rows: state is RankingsLoaded ? state.rows : const [],
        loading: state is RankingsLoading,
        byCafeteria: state.byCafeteria,
        showTop: state.showTop,
        compact: !isWeb,
        onGroupChanged: (cafe) {
          if (cafe != state.byCafeteria) {
            _rankingsBloc.add(LoadRankings(byCafeteria: cafe));
          }
        },
        onTopChanged: (top) {
          if (top != state.showTop) {
            _rankingsBloc.add(LoadRankings(showTop: top));
          }
        },
      ),
    );
    final negatives =
        NegativeRatingBreakdown(issues: data.issues, compact: !isWeb);
    final gap = isWeb ? Dimens.dimen_24 : Dimens.dimen_12;
    final padding = isWeb ? Dimens.dimen_28 : Dimens.dimen_16;
    final hPadding = isWeb ? 0.0 : Dimens.dimen_8;
    final scroll = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        hPadding,
        padding,
        hPadding,
        isWeb ? Dimens.dimen_200 : padding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RatingSummarySection(summary: data.summary, compact: !isWeb),
          SizedBox(height: gap),
          if (isWeb)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 2, child: donut),
                  SizedBox(width: gap),
                  Expanded(flex: 3, child: trend),
                ],
              ),
            )
          else ...[
            donut,
            SizedBox(height: gap),
            trend,
          ],
          SizedBox(height: gap),
          breakdown,
          SizedBox(height: gap),
          negatives,
        ],
      ),
    );
    return isWeb
        ? scroll
        : ColoredBox(color: HBColors.secondaryBackground, child: scroll);
  }

  Future<void> _openFilter([ListType? initialType]) async {
    final updated = await FilterLauncher.open(
      context,
      filters: FilterPresets.dateAndLocation(),
      selectedFilter: _selectedFilter,
      screen: filter_enums.Screen.rating,
      dateRange: _dateRange,
      initialType: initialType,
    );
    if (updated != null && mounted) {
      setState(() => _selectedFilter = updated);
      _load();
    }
  }

  Widget _buildError() {
    final strings = inject<StringManager>();
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Dimens.dimen_24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HBTextView(
              data: strings.getText(key: 'something_went_wrong'),
              style: TextStyles.getHeadingH4Style(),
              textColor: HBColors.blackHigh,
              textAlignment: TextAlign.center,
            ),
            SizedBox(height: Dimens.dimen_16),
            HBButton(
              buttonType: ButtonType.primary,
              buttonState: ButtonState.defaultState,
              buttonSize: ButtonSize.half,
              onPressed: _load,
              label: strings.getText(key: 'retry'),
            ),
          ],
        ),
      ),
    );
  }
}
