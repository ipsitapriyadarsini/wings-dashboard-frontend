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
import '../../utils/feature_images.dart';
import '../model/scorecard_summary.dart';
import '../utils/score_date_format.dart';
import 'ranked_cafeterias_card.dart';
import 'score_trend_card.dart';

class ScorecardSummarySection extends StatelessWidget {
  final ScorecardSummary summary;

  const ScorecardSummarySection({super.key, required this.summary});

  static const double _wideLayoutMinWidth = 900;

  static const double _viewAllHeight = 44;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(context),
        SizedBox(height: Dimens.dimen_16),
        Container(
          padding: EdgeInsets.all(Dimens.dimen_16),
          decoration: BoxDecoration(
            color: HBColors.secondaryBackground,
            border: Border.all(color: HBColors.greyLight),
            borderRadius: BorderRadius.circular(Dimens.dimen_24),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) =>
                constraints.maxWidth >= _wideLayoutMinWidth
                    ? _buildWideLayout(context)
                    : _buildNarrowLayout(context),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final strings = inject<StringManager>();

    return Row(
      children: [
        HBImages.getLocalSVGImage(
          FeatureImages.bar,
          context,
          width: Dimens.dimen_28,
          height: Dimens.dimen_28,
        ),
        SizedBox(width: Dimens.dimen_12),
        Flexible(
          child: HBTextView(
            data: strings.getText(key: 'scorecard_section_title'),
            style: TextStyles.getDisplayD4Style(),
            textColor: HBColors.blackHigh,
          ),
        ),
        if (summary.lastUpdatedOn != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_8),
            child: HBTextView(
              data: '•',
              style: TextStyles.getSubHeadingS3Style(),
              textColor: HBColors.blackLow,
            ),
          ),
        if (summary.lastUpdatedOn != null)
          Flexible(
            child: HBTextView(
              data: '${strings.getText(key: 'last_updated_on')} '
                  '${ScoreDateFormat.dayMonthYear(summary.lastUpdatedOn!)}',
              style: TextStyles.getSubHeadingS1Style(),
              textColor: HBColors.blackLow,
            ),
          ),
      ],
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _buildScoreCard()),
          SizedBox(width: Dimens.dimen_16),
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
                      SizedBox(width: Dimens.dimen_16),
                      Expanded(child: _buildBottomCard()),
                    ],
                  ),
                ),
                SizedBox(height: Dimens.dimen_16),
                _buildViewAll(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNarrowLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildScoreCard(),
        SizedBox(height: Dimens.dimen_16),
        _buildTopCard(),
        SizedBox(height: Dimens.dimen_16),
        _buildBottomCard(),
        SizedBox(height: Dimens.dimen_16),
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

  Widget _buildViewAll(BuildContext context) {
    return HbGestureDetector(
      onTap: () => context.go(AppRoutes.scorecards.fullPath),
      child: Container(
        height: Dimens.getAdjustedDimen(_viewAllHeight),
        padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_16),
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
            Icon(
              Icons.chevron_right,
              color: HBColors.blackLow,
              size: Dimens.dimen_24,
            ),
          ],
        ),
      ),
    );
  }
}
