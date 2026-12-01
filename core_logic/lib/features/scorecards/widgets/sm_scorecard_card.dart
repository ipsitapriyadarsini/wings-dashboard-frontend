import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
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

/// A site manager's scorecard: the SM score with its attendance and checklist
/// breakdown. On web the two groups sit side by side next to the score trend;
/// [compact] is the phone layout, where each group's rows open behind a
/// "View Details" link and there is no trend.
class SmScorecardCard extends StatelessWidget {
  final Scorecard card;
  final bool compact;

  const SmScorecardCard({super.key, required this.card, this.compact = false});

  /// Web: width of the attendance and of the checklist column.
  static const double _columnWidth = 260;
  static const double _webPlotHeight = 267;

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final manager = card.areaManager.isEmpty ? '-' : card.areaManager;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ScorecardTitle(
          iconPath: FeatureImages.siteManager,
          title: card.name,
          trailing: compact
              ? null
              : '${strings.getText(key: 'area_manager')}: $manager',
          compact: compact,
        ),
        SizedBox(height: compact ? Dimens.dimen_8 : Dimens.dimen_12),
        compact ? _buildScorePanel(strings) : _buildWide(strings),
      ],
    );
  }

  Widget _buildWide(StringManager strings) {
    return Container(
      padding: EdgeInsets.all(Dimens.dimen_16),
      decoration: BoxDecoration(
        color: HBColors.secondaryBackground,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_24),
      ),
      child: Row(
        children: [
          _buildScorePanel(strings),
          if (card.trend.length > 1) ...[
            SizedBox(width: Dimens.dimen_12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimens.dimen_16,
                  vertical: Dimens.dimen_12,
                ),
                child: ScorecardTrendChart(
                  trend: card.trend,
                  plotHeight: Dimens.getAdjustedDimen(_webPlotHeight),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The white card: score row, then the two groups or the no-score reason.
  Widget _buildScorePanel(StringManager strings) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _ScoreHeader(card: card, compact: compact),
        SizedBox(height: Dimens.dimen_12),
        const Separator(separatorType: SeparatorType.single),
        SizedBox(height: Dimens.dimen_12),
        if (card.noScoreMessage.isNotEmpty)
          HBTextView(
            data: card.noScoreMessage,
            style: TextStyles.getSubHeadingS3Style(),
            textColor: HBColors.blackMedium,
            textAlignment: TextAlign.center,
          )
        else
          _buildSections(strings),
        if (compact) ...[
          SizedBox(height: Dimens.dimen_12),
          AreaManagerPill(name: card.areaManager),
        ],
      ],
    );

    return Container(
      padding: EdgeInsets.all(compact ? Dimens.dimen_12 : Dimens.dimen_16),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius:
            BorderRadius.circular(compact ? Dimens.dimen_8 : Dimens.dimen_16),
      ),
      // On web the card is as wide as its two columns and their divider.
      child: compact
          ? content
          : SizedBox(
              width: Dimens.getAdjustedDimen(_columnWidth) * 2 +
                  _columnDividerWidth,
              child: content,
            ),
    );
  }

  /// 16 either side of a 1px rule.
  static double get _columnDividerWidth => Dimens.dimen_32 + 1;

  Widget _buildSections(StringManager strings) {
    String text(String key) => strings.getText(key: key);
    final d = card.details;

    final attendance = _Section(
      title: text('attendance'),
      subtitle: '${text('total_rosters')}: ${card.totalRosters}',
      score: d.attendance,
      color: HBColors.greenPrimary,
      trackColor: HBColors.greenSecondary,
      collapsible: compact,
      rows: [
        // The phone design shows present out of total; web shows the count.
        if (compact)
          _PartRow(
            text('present_rosters'),
            ScorePart(
              value: card.presentRosters.toDouble(),
              max: card.totalRosters.toDouble(),
            ),
          )
        else
          _CountRow(text('present_rosters'), card.presentRosters),
        _PartRow(text('attendance_score'), d.attendanceScore),
        _PartRow(text('punctuality_score'), d.punctuality),
        _SubRows(
          rows: [
            _PartRow(text('marked_in'), d.markedIn, small: true),
            _PartRow(text('marked_out'), d.markedOut, small: true),
            _PartRow(text('at_site_marking_in'), d.atSiteIn, small: true),
            _PartRow(text('at_site_marking_out'), d.atSiteOut, small: true),
          ],
          padded: !compact,
        ),
      ],
    );
    final checklist = _Section(
      title: text('checklist'),
      subtitle: '${text('total_questions_asked')}: ${card.totalQuestions}',
      score: d.checklist,
      color: HBColors.yellowPrimary,
      trackColor: HBColors.yellowSecondary,
      valueColor: HBColors.orangePrimary,
      collapsible: compact,
      dividerAfterRows: true,
      rows: [
        _CountRow(text('total_checklist_mapped'), card.checklistsMapped),
        _CountRow(text('total_checklist_filled'), card.checklistsFilled),
        _PartRow(text('fill_rate'), d.fillRate),
        _PartRow(text('sm_quality_score'), d.quality),
      ],
    );

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          attendance,
          SizedBox(height: Dimens.dimen_12),
          const Separator(separatorType: SeparatorType.single),
          SizedBox(height: Dimens.dimen_12),
          checklist,
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: attendance),
          VerticalDivider(
            width: _columnDividerWidth,
            thickness: 1,
            color: HBColors.grayHigh,
          ),
          Expanded(child: checklist),
        ],
      ),
    );
  }
}

/// "SM Score ▬▬▬ 90/100 [A+]".
class _ScoreHeader extends StatelessWidget {
  final Scorecard card;
  final bool compact;

  const _ScoreHeader({required this.card, required this.compact});

  static const double _webLabelWidth = 140;

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(width: compact ? Dimens.dimen_8 : Dimens.dimen_16);
    final value = ScoreFraction(
      part: card.total,
      // Web: Bold 14 on an 18 line; the token's own line height is 1.
      valueStyle: compact
          ? TextStyles.getBodyB1Style()
          : TextStyles.getButtonTextMediumStyle().copyWith(height: 18 / 14),
      valueColor: HBColors.purplePrimary,
      maxStyle:
          compact ? TextStyles.getBodyB3Style() : TextStyles.getBodyB5Style(),
    );

    return Row(
      children: [
        SizedBox(
          width: compact
              ? Dimens.dimen_80
              : Dimens.getAdjustedDimen(_webLabelWidth),
          child: HBTextView(
            data: inject<StringManager>().getText(key: 'sm_score'),
            style: TextStyles.getSubHeadingS2Style(),
            textColor: HBColors.blackHigh,
          ),
        ),
        gap,
        Expanded(
          child: ScoreBar(
            fraction: card.total.fraction,
            color: HBColors.purplePrimary,
            height: compact ? Dimens.dimen_4 : Dimens.dimen_6,
          ),
        ),
        gap,
        if (compact)
          value
        else
          SizedBox(
            width: Dimens.dimen_50,
            // Shrinks a long value such as "0.01/100" instead of cutting it.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: value,
            ),
          ),
        if (card.grade.isNotEmpty) ...[
          gap,
          Container(
            width: compact ? Dimens.dimen_36 : null,
            alignment: compact ? Alignment.center : null,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 0 : Dimens.dimen_8,
              vertical: Dimens.dimen_4,
            ),
            decoration: BoxDecoration(
              color: HBColors.purplePrimary,
              borderRadius: BorderRadius.circular(Dimens.dimen_4),
            ),
            child: HBTextView(
              data: card.grade,
              // Web: the same bold 12 on a line of its own height.
              style: compact
                  ? TextStyles.getBodyB1Style()
                  : TextStyles.getBodyB1Style().copyWith(height: 1),
              textColor: HBColors.whitePrimary,
            ),
          ),
        ],
      ],
    );
  }
}

/// A titled block with a score ring and its rows. When [collapsible] (phone),
/// the rows sit in a grey panel behind a "View Details" link.
class _Section extends StatefulWidget {
  final String title;
  final String subtitle;
  final ScorePart score;
  final Color color;
  final Color trackColor;

  /// Colour of the value inside the ring; [color] when null.
  final Color? valueColor;
  final bool collapsible;
  final List<Widget> rows;

  /// Phone: draws a rule under the rows while they show, to part them from
  /// what follows the section.
  final bool dividerAfterRows;

  const _Section({
    required this.title,
    required this.subtitle,
    required this.score,
    required this.color,
    required this.trackColor,
    this.valueColor,
    required this.collapsible,
    required this.rows,
    this.dividerAfterRows = false,
  });

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HBTextView(
                    data: widget.title,
                    style: TextStyles.getSubHeadingS2Style(),
                    textColor: HBColors.blackHigh,
                  ),
                  HBTextView(
                    data: widget.subtitle,
                    style: TextStyles.getBodyB5Style(),
                    textColor: HBColors.blackLow,
                  ),
                  if (widget.collapsible) _toggle(context),
                ],
              ),
            ),
            _ring(),
          ],
        ),
        if (!widget.collapsible) ...[
          SizedBox(height: Dimens.dimen_8),
          const Separator(separatorType: SeparatorType.single),
          SizedBox(height: Dimens.dimen_8),
          Padding(
            padding: EdgeInsets.symmetric(vertical: Dimens.dimen_4),
            child: _rows(gap: Dimens.dimen_6),
          ),
        ] else if (_open) ...[
          SizedBox(height: Dimens.dimen_12),
          Container(
            padding: EdgeInsets.all(Dimens.dimen_8),
            decoration: BoxDecoration(
              color: HBColors.secondaryBackground,
              borderRadius: BorderRadius.circular(Dimens.dimen_8),
            ),
            child: _rows(gap: Dimens.dimen_4),
          ),
          if (widget.dividerAfterRows) ...[
            SizedBox(height: Dimens.dimen_12),
            const Separator(separatorType: SeparatorType.single),
          ],
        ],
      ],
    );
  }

  Widget _rows({required double gap}) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < widget.rows.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            widget.rows[i],
          ],
        ],
      );

  Widget _toggle(BuildContext context) {
    // The shared arrow is grey and points right; tint it, and turn it up
    // while the details show.
    final arrow = ColorFiltered(
      colorFilter: const ColorFilter.mode(
        HBColors.purplePrimary,
        BlendMode.srcIn,
      ),
      child: HBImages.getLocalSVGImage(
        HBImages.rightArrow,
        context,
        width: Dimens.dimen_18,
        height: Dimens.dimen_18,
      ),
    );

    return HbGestureDetector(
      onTap: () => setState(() => _open = !_open),
      child: Padding(
        padding: EdgeInsets.only(top: Dimens.dimen_4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HBTextView(
              data: inject<StringManager>()
                  .getText(key: _open ? 'hide_details' : 'view_details'),
              style: TextStyles.getBodyB2Style()
                  .copyWith(fontStyle: FontStyle.italic),
              textColor: HBColors.purplePrimary,
            ),
            _open ? RotatedBox(quarterTurns: 3, child: arrow) : arrow,
          ],
        ),
      ),
    );
  }

  /// Web ring thickness; there is no token for it.
  static const double _webRingStroke = 6.75;

  Widget _ring() {
    // Larger on a phone, where the ring has the row's width to itself.
    final large = widget.collapsible;
    final maxStyle = large
        ? TextStyles.getBodyB5Style()
        // Web: the same style at 7.5, to fit inside the small ring.
        : TextStyles.getBodyB5Style()
            .copyWith(fontSize: Dimens.getAdjustedDimen(7.5));

    return SizedBox.square(
      dimension: large ? Dimens.dimen_72 : Dimens.dimen_54,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CircularProgressIndicator(
              value: widget.score.fraction,
              strokeWidth: large
                  ? Dimens.dimen_9
                  : Dimens.getAdjustedDimen(_webRingStroke),
              strokeAlign: BorderSide.strokeAlignInside,
              strokeCap: StrokeCap.round,
              color: widget.color,
              backgroundColor: widget.trackColor,
            ),
          ),
          ScoreFraction(
            part: widget.score,
            valueStyle: large
                ? TextStyles.getSubHeadingS2Style()
                : TextStyles.getBodyB5Style(),
            valueColor: widget.valueColor ?? widget.color,
            maxStyle: maxStyle,
            maxColor: HBColors.blackHigh,
          ),
        ],
      ),
    );
  }
}

class _CountRow extends StatelessWidget {
  final String label;
  final int count;

  const _CountRow(this.label, this.count);

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: HBTextView(
              data: label,
              style: TextStyles.getBodyB2Style(),
              textColor: HBColors.blackHigh,
            ),
          ),
          HBTextView(
            data: '$count',
            style: TextStyles.getSubHeadingS2Style(),
            textColor: HBColors.purplePrimary,
          ),
        ],
      );
}

/// "Fill Rate   20/25". [small] is the indented punctuality break-up style.
class _PartRow extends StatelessWidget {
  final String label;
  final ScorePart part;
  final bool small;

  const _PartRow(this.label, this.part, {this.small = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: HBTextView(
            data: label,
            style: small
                ? TextStyles.getBodyB6Style()
                : TextStyles.getBodyB2Style(),
            textColor: HBColors.blackHigh,
          ),
        ),
        ScoreFraction(
          part: part,
          valueStyle: small
              ? TextStyles.getBodyB2Style()
              : TextStyles.getSubHeadingS2Style(),
          valueColor: small ? HBColors.blackHigh : HBColors.purplePrimary,
          maxStyle:
              small ? TextStyles.getBodyB6Style() : TextStyles.getBodyB3Style(),
          maxColor: HBColors.blackMedium,
        ),
      ],
    );
  }
}

/// Rows indented behind a purple rule. [padded] adds the web's space above
/// and below the block.
class _SubRows extends StatelessWidget {
  final List<Widget> rows;
  final bool padded;

  const _SubRows({required this.rows, required this.padded});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(vertical: padded ? Dimens.dimen_4 : 0),
        child: Container(
          margin: EdgeInsets.only(left: Dimens.dimen_4),
          padding: EdgeInsets.only(left: Dimens.dimen_6),
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: HBColors.purplePrimary)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) SizedBox(height: Dimens.dimen_3),
                rows[i],
              ],
            ],
          ),
        ),
      );
}
