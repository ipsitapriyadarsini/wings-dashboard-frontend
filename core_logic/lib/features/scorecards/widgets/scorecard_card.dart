import 'package:core_flutter/core/ds_widgets/separator/enum/separator_type.dart';
import 'package:core_flutter/core/ds_widgets/separator/widget/separator.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../utils/feature_images.dart';
import '../model/scorecard.dart';
import '../model/sm_details.dart';
import 'scorecard_parts.dart';
import 'scorecard_trend_chart.dart';

/// One cafeteria's scorecard: who runs it, its score per parameter and the
/// score trend. On web these sit side by side in a grey frame; [compact] is
/// the phone layout, one white card with the area manager in a pill.
class ScorecardCard extends StatelessWidget {
  final Scorecard card;
  final ScorecardPage page;
  final bool compact;

  const ScorecardCard({
    super.key,
    required this.card,
    required this.page,
    this.compact = false,
  });

  static const double _webPlotHeight = 102;

  bool get _hasTrend => card.trend.length > 1;

  @override
  Widget build(BuildContext context) {
    return compact ? _buildCompact() : _buildWide();
  }

  Widget _buildWide() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ScorecardTitle(iconPath: FeatureImages.cafeteria, title: card.name),
        SizedBox(height: Dimens.dimen_12),
        Container(
          padding: EdgeInsets.all(Dimens.dimen_12),
          decoration: BoxDecoration(
            color: HBColors.secondaryBackground,
            border: Border.all(color: HBColors.grayHigh),
            borderRadius: BorderRadius.circular(Dimens.dimen_24),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _Panel(child: _buildInfo())),
                SizedBox(width: Dimens.dimen_12),
                _Panel(child: _WideScoreRows(card: card)),
                SizedBox(width: Dimens.dimen_12),
                Expanded(
                  child: _hasTrend
                      ? Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: Dimens.dimen_16,
                            vertical: Dimens.dimen_12,
                          ),
                          child: ScorecardTrendChart(
                            trend: card.trend,
                            plotHeight: Dimens.getAdjustedDimen(_webPlotHeight),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// "General Info": company, city and area manager.
  Widget _buildInfo() {
    final strings = inject<StringManager>();
    final rows = {
      page.label('company', strings.getText(key: 'company')): card.company,
      page.label('city', strings.getText(key: 'city')): card.city,
      page.label('area_manager', strings.getText(key: 'area_manager')):
          card.areaManager,
    }.entries.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        HBTextView(
          data: strings.getText(key: 'general_info'),
          style: TextStyles.getSubHeadingS2Style(),
          textColor: HBColors.blackHigh,
        ),
        SizedBox(height: Dimens.dimen_12),
        const Separator(separatorType: SeparatorType.single),
        SizedBox(height: Dimens.dimen_12),
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) SizedBox(height: Dimens.dimen_8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: Dimens.dimen_80,
                child: HBTextView(
                  data: rows[i].key,
                  style: TextStyles.getBodyB2Style(),
                  textColor: HBColors.blackHigh,
                  maxLines: 1,
                  textOverflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: Dimens.dimen_6),
              HBTextView(
                data: ':',
                style: TextStyles.getBodyB3Style(),
                textColor: HBColors.blackHigh,
              ),
              SizedBox(width: Dimens.dimen_6),
              Expanded(
                child: HBTextView(
                  data: rows[i].value.isEmpty ? '-' : rows[i].value,
                  style: TextStyles.getBodyB3Style(),
                  textColor: HBColors.blackMedium,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCompact() {
    final place =
        [card.company, card.city].where((part) => part.isNotEmpty).join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ScorecardTitle(
          iconPath: FeatureImages.cafeteria,
          title: card.name,
          subtitle: place,
          compact: true,
        ),
        SizedBox(height: Dimens.dimen_8),
        Container(
          padding: EdgeInsets.all(Dimens.dimen_12),
          decoration: BoxDecoration(
            color: HBColors.whitePrimary,
            border: Border.all(color: HBColors.grayHigh),
            borderRadius: BorderRadius.circular(Dimens.dimen_8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _CompactScoreRows(card: card),
              if (_hasTrend) ...[
                SizedBox(height: Dimens.dimen_8),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Dimens.dimen_4,
                    vertical: Dimens.dimen_12,
                  ),
                  child: ScorecardTrendChart(
                    trend: card.trend,
                    plotHeight: Dimens.dimen_84,
                    compact: true,
                  ),
                ),
              ],
              SizedBox(height: Dimens.dimen_12),
              AreaManagerPill(name: card.areaManager),
            ],
          ),
        ),
      ],
    );
  }
}

/// A white bordered card inside the web frame.
class _Panel extends StatelessWidget {
  final Widget child;

  const _Panel({required this.child});

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.all(Dimens.dimen_16),
        decoration: BoxDecoration(
          color: HBColors.whitePrimary,
          border: Border.all(color: HBColors.grayHigh),
          borderRadius: BorderRadius.circular(Dimens.dimen_16),
        ),
        child: child,
      );
}

/// Web: "Cafeteria Score ▬▬▬ 90/100" above one bar row per scored parameter,
/// in fixed-width label, bar and value columns.
class _WideScoreRows extends StatelessWidget {
  final Scorecard card;

  const _WideScoreRows({required this.card});

  static const double _labelWidth = 140;
  static const double _barWidth = 120;
  static const double _valueWidth = 50;

  @override
  Widget build(BuildContext context) {
    final gap = Dimens.dimen_16;
    final labelWidth = Dimens.getAdjustedDimen(_labelWidth);
    final barWidth = Dimens.getAdjustedDimen(_barWidth);
    final valueWidth = Dimens.getAdjustedDimen(_valueWidth);

    Widget row({
      required String label,
      required ScorePart part,
      required bool header,
    }) =>
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: labelWidth,
              child: HBTextView(
                data: label,
                style: header
                    ? TextStyles.getSubHeadingS2Style()
                    : TextStyles.getBodyB3Style(),
                textColor: HBColors.blackHigh,
                maxLines: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: gap),
            SizedBox(
              width: barWidth,
              child: ScoreBar(
                fraction: part.fraction,
                color: header ? HBColors.purplePrimary : HBColors.yellowPrimary,
                height: header ? Dimens.dimen_6 : Dimens.dimen_4,
              ),
            ),
            SizedBox(width: gap),
            SizedBox(
              width: valueWidth,
              // Shrinks a long value such as "0.01/100" instead of cutting it.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: ScoreFraction(
                  part: part,
                  // Bold 14 on an 18 line; the token's own line height is 1.
                  valueStyle: header
                      ? TextStyles.getButtonTextMediumStyle()
                          .copyWith(height: 18 / 14)
                      : TextStyles.getBodyB2Style(),
                  valueColor:
                      header ? HBColors.purplePrimary : HBColors.blackHigh,
                  maxStyle: header
                      ? TextStyles.getBodyB5Style()
                      : TextStyles.getBodyB6Style(),
                ),
              ),
            ),
          ],
        );

    return SizedBox(
      width: labelWidth + barWidth + valueWidth + gap * 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          row(
            label: inject<StringManager>().getText(key: 'cafeteria_score'),
            part: card.total,
            header: true,
          ),
          SizedBox(height: Dimens.dimen_12),
          const Separator(separatorType: SeparatorType.single),
          SizedBox(height: Dimens.dimen_12),
          for (var i = 0; i < card.breakdown.length; i++) ...[
            if (i > 0) SizedBox(height: Dimens.dimen_4),
            row(
              label: card.breakdown[i].label,
              part: card.breakdown[i].part,
              header: false,
            ),
          ],
        ],
      ),
    );
  }
}

/// Phone: the same rows, with the bar taking the width left between a fixed
/// label and value.
class _CompactScoreRows extends StatelessWidget {
  final Scorecard card;

  const _CompactScoreRows({required this.card});

  Widget _row({
    required String label,
    required ScorePart part,
    required bool header,
  }) {
    return SizedBox(
      height: Dimens.dimen_18,
      child: Row(
        children: [
          SizedBox(
            width: Dimens.dimen_120,
            child: HBTextView(
              data: label,
              style: header
                  ? TextStyles.getBodyB2Style()
                  : TextStyles.getBodyB6Style(),
              textColor: HBColors.blackHigh,
              maxLines: 1,
              textOverflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: Dimens.dimen_8),
          Expanded(
            child: ScoreBar(
              fraction: part.fraction,
              color: header ? HBColors.purplePrimary : HBColors.yellowPrimary,
              height: Dimens.dimen_4,
            ),
          ),
          SizedBox(width: Dimens.dimen_8),
          SizedBox(
            width: Dimens.dimen_40,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: ScoreFraction(
                part: part,
                valueStyle: header
                    ? TextStyles.getBodyB1Style()
                    : TextStyles.getBodyB5Style(),
                valueColor:
                    header ? HBColors.purplePrimary : HBColors.blackHigh,
                maxStyle: header
                    ? TextStyles.getBodyB3Style()
                    : TextStyles.getBodyB6Style(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _row(
          label: inject<StringManager>().getText(key: 'cafeteria_score'),
          part: card.total,
          header: true,
        ),
        SizedBox(height: Dimens.dimen_2),
        for (final item in card.breakdown)
          _row(label: item.label, part: item.part, header: false),
      ],
    );
  }
}
