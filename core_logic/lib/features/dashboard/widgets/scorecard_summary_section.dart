import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../utility/hb_router.dart';
import '../model/scorecard_summary.dart';
import 'mobile/ranked_cafeterias_tabs_card.dart';
import 'ranked_cafeterias_card.dart';
import 'score_not_available.dart';
import 'score_trend_card.dart';
import 'scorecard_section_header.dart';

/// The scorecards section: the cafeteria score with its trend, and the best
/// and worst cafeterias. [compact] is the phone layout.
///
/// With no scored cafeteria in the selection, one card saying the score is
/// not available stands in for all of it (PRD 6.1: no score is not a zero).
class ScorecardSummarySection extends StatelessWidget {
  final ScorecardSummary summary;
  final bool compact;

  const ScorecardSummarySection({
    super.key,
    required this.summary,
    this.compact = false,
  });

  static const double _wideLayoutMinWidth = 900;

  @override
  Widget build(BuildContext context) {
    if (!summary.hasScore) return _buildNotAvailable();
    if (compact) return _buildCompactLayout(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ScorecardSectionHeader(lastUpdatedOn: summary.lastUpdatedOn),
        SizedBox(height: Dimens.dimen_8),
        Container(
          padding: EdgeInsets.all(Dimens.dimen_12),
          decoration: BoxDecoration(
            color: HBColors.secondaryBackground,
            border: Border.all(color: HBColors.grayHigh),
            borderRadius: BorderRadius.circular(Dimens.dimen_24),
          ),
          child: !summary.showRankings
              ? _buildScoreOnly(context)
              : LayoutBuilder(
                  builder: (context, constraints) =>
                      constraints.maxWidth >= _wideLayoutMinWidth
                          ? _buildWideLayout(context)
                          : _buildNarrowLayout(context),
                ),
        ),
      ],
    );
  }

  Widget _buildNotAvailable() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ScorecardSectionHeader(
          lastUpdatedOn: summary.lastUpdatedOn,
          compact: compact,
        ),
        SizedBox(height: Dimens.dimen_8),
        Container(
          padding: EdgeInsets.all(Dimens.dimen_12),
          decoration: BoxDecoration(
            color:
                compact ? HBColors.whitePrimary : HBColors.secondaryBackground,
            border: Border.all(color: HBColors.grayHigh),
            borderRadius: BorderRadius.circular(
              compact ? Dimens.dimen_16 : Dimens.dimen_24,
            ),
          ),
          child: ScoreNotAvailable(compact: compact),
        ),
      ],
    );
  }

  /// The score card above the two rankings, which share a card with tabs.
  Widget _buildCompactLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ScorecardSectionHeader(
          lastUpdatedOn: summary.lastUpdatedOn,
          compact: true,
        ),
        SizedBox(height: Dimens.dimen_8),
        ScoreTrendCard(
          title: inject<StringManager>().getText(key: 'cafeteria_score'),
          trend: summary.trend,
          compact: true,
        ),
        SizedBox(height: Dimens.dimen_8),
        RankedCafeteriasTabsCard(
          topCafeterias: summary.topCafeterias,
          bottomCafeterias: summary.bottomCafeterias,
          showRankings: summary.showRankings,
          onViewAll: () => _viewAll(context),
        ),
      ],
    );
  }

  /// The score card takes a third of the width; the two rankings share the
  /// rest, above the "view all" row.
  Widget _buildWideLayout(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _buildScoreCard()),
          SizedBox(width: Dimens.dimen_12),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _buildTopCard()),
                      SizedBox(width: Dimens.dimen_12),
                      Expanded(child: _buildBottomCard()),
                    ],
                  ),
                ),
                SizedBox(height: Dimens.dimen_12),
                _buildViewAll(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// One scored cafeteria: the score card across the width, then the
  /// "view all" row, with no rankings beside it.
  Widget _buildScoreOnly(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildScoreCard(),
        SizedBox(height: Dimens.dimen_12),
        _buildViewAll(context),
      ],
    );
  }

  Widget _buildNarrowLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildScoreCard(),
        SizedBox(height: Dimens.dimen_12),
        _buildTopCard(),
        SizedBox(height: Dimens.dimen_12),
        _buildBottomCard(),
        SizedBox(height: Dimens.dimen_12),
        _buildViewAll(context),
      ],
    );
  }

  Widget _buildScoreCard() {
    return ScoreTrendCard(
      title: inject<StringManager>().getText(key: 'cafeteria_score'),
      trend: summary.trend,
    );
  }

  Widget _buildTopCard() {
    return RankedCafeteriasCard(
      title: inject<StringManager>().getText(key: 'top_3_cafeterias'),
      cafeterias: summary.topCafeterias,
      dotColor: HBColors.greenPrimary,
    );
  }

  Widget _buildBottomCard() {
    return RankedCafeteriasCard(
      title: inject<StringManager>().getText(key: 'bottom_3_cafeterias'),
      cafeterias: summary.bottomCafeterias,
      dotColor: HBColors.redPrimary,
    );
  }

  void _viewAll(BuildContext context) =>
      context.go(AppRoutes.scorecards.fullPath);

  Widget _buildViewAll(BuildContext context) {
    return HbGestureDetector(
      onTap: () => _viewAll(context),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimens.dimen_12,
          vertical: Dimens.dimen_10,
        ),
        decoration: BoxDecoration(
          color: HBColors.whitePrimary,
          border: Border.all(color: HBColors.grayHigh),
          borderRadius: BorderRadius.circular(Dimens.dimen_12),
        ),
        child: Row(
          children: [
            Expanded(
              child: HBTextView(
                data:
                    inject<StringManager>().getText(key: 'view_all_scorecards'),
                style: TextStyles.getSubHeadingS2Style(),
                textColor: HBColors.purplePrimary,
              ),
            ),
            SizedBox(width: Dimens.dimen_8),
            HBImages.getLocalSVGImage(
              HBImages.rightArrow,
              context,
              width: Dimens.dimen_24,
              height: Dimens.dimen_24,
            ),
          ],
        ),
      ),
    );
  }
}
