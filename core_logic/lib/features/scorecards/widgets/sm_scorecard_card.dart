import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../dashboard/utils/score_format.dart';
import '../model/scorecard.dart';
import '../model/sm_details.dart';
import 'scorecard_trend_chart.dart';

/// A site manager's scorecard: the SM score with its attendance and checklist
/// breakdown, next to the score trend. [compact] is the phone layout: sections
/// stacked and collapsed, without the trend.
class SmScorecardCard extends StatelessWidget {
  final Scorecard card;
  final bool compact;

  const SmScorecardCard({super.key, required this.card, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final manager = card.areaManager.isEmpty ? '-' : card.areaManager;

    final header = Row(
      children: [
        Icon(Icons.person,
            size: Dimens.dimen_28, color: HBColors.purplePrimary),
        SizedBox(width: Dimens.dimen_8),
        Expanded(
          child: HBTextView(
            data: card.name.isEmpty ? '-' : card.name,
            style: compact
                ? TextStyles.getHeadingH4Style()
                : TextStyles.getHeadingH2Style(),
            textColor: HBColors.blackHigh,
          ),
        ),
        if (!compact)
          HBTextView(
            data: '${strings.getText(key: 'area_manager')}: $manager',
            style: TextStyles.getSubHeadingS1Style(),
            textColor: HBColors.blackMedium,
          ),
      ],
    );

    final scorePanel = Container(
      padding: EdgeInsets.all(compact ? Dimens.dimen_12 : Dimens.dimen_16),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _ScoreHeader(card: card),
          _divider(),
          if (card.noScoreMessage.isNotEmpty)
            HBTextView(
              data: card.noScoreMessage,
              style: TextStyles.getSubHeadingS3Style(),
              textColor: HBColors.blackMedium,
              textAlignment: TextAlign.center,
            )
          else
            _sections(strings),
          if (compact) ...[
            SizedBox(height: Dimens.dimen_12),
            Container(
              padding: EdgeInsets.all(Dimens.dimen_12),
              decoration: BoxDecoration(
                color: HBColors.purpleSecondary.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(Dimens.dimen_8),
              ),
              child: HBTextView(
                data: '${strings.getText(key: 'area_manager_title')}  :  '
                    '$manager',
                style: TextStyles.getBodyB2Style(),
                textColor: HBColors.purplePrimary,
              ),
            ),
          ],
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Dimens.dimen_8),
          child: header,
        ),
        SizedBox(height: Dimens.dimen_12),
        if (compact)
          scorePanel
        else
          Container(
            padding: EdgeInsets.all(Dimens.dimen_16),
            decoration: BoxDecoration(
              color: HBColors.secondaryBackground,
              border: Border.all(color: HBColors.grayHigh),
              borderRadius: BorderRadius.circular(Dimens.dimen_24),
            ),
            child: Row(
              children: [
                Expanded(flex: 3, child: scorePanel),
                if (card.trend.length > 1) ...[
                  SizedBox(width: Dimens.dimen_24),
                  Expanded(
                    flex: 2,
                    child: ScorecardTrendChart(
                      trend: card.trend,
                      height: Dimens.dimen_200,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _sections(StringManager strings) {
    String text(String key) => strings.getText(key: key);
    final d = card.details;

    final attendance = _Section(
      title: text('attendance'),
      subtitle: '${text('total_rosters')}: ${card.totalRosters}',
      score: d.attendance,
      color: HBColors.greenPrimary,
      collapsible: compact,
      rows: [
        _CountRow(text('present_rosters'), card.presentRosters),
        _PartRow(text('attendance_score'), d.attendanceScore),
        _PartRow(text('punctuality_score'), d.punctuality),
        _SubRows([
          _PartRow(text('marked_in'), d.markedIn, small: true),
          _PartRow(text('marked_out'), d.markedOut, small: true),
          _PartRow(text('at_site_marking_in'), d.atSiteIn, small: true),
          _PartRow(text('at_site_marking_out'), d.atSiteOut, small: true),
        ]),
      ],
    );
    final checklist = _Section(
      title: text('checklist'),
      subtitle: '${text('total_questions_asked')}: ${card.totalQuestions}',
      score: d.checklist,
      color: HBColors.yellowPrimary,
      valueColor: HBColors.orangePrimary,
      collapsible: compact,
      dividerAfterRows: compact,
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
        children: [attendance, _divider(), checklist],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: attendance),
          VerticalDivider(width: Dimens.dimen_32, color: HBColors.grayHigh),
          Expanded(child: checklist),
        ],
      ),
    );
  }
}

Widget _divider() => Divider(height: Dimens.dimen_24, color: HBColors.grayHigh);

/// "SM Score ▬▬▬ 90/100 [A+]".
class _ScoreHeader extends StatelessWidget {
  final Scorecard card;

  const _ScoreHeader({required this.card});

  @override
  Widget build(BuildContext context) {
    final scored = card.noScoreMessage.isEmpty;
    return Row(
      children: [
        HBTextView(
          data: inject<StringManager>().getText(key: 'sm_score'),
          style: TextStyles.getSubHeadingS2Style(),
          textColor: HBColors.blackHigh,
        ),
        SizedBox(width: Dimens.dimen_16),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Dimens.dimen_12),
            child: LinearProgressIndicator(
              value: ScorePart(scored ? card.earned : null, card.max).fraction,
              minHeight: Dimens.dimen_6,
              color: HBColors.purplePrimary,
              backgroundColor: HBColors.grayHigh,
            ),
          ),
        ),
        SizedBox(width: Dimens.dimen_16),
        Text.rich(TextSpan(children: [
          TextSpan(
            text: scored ? ScoreFormat.score(card.earned) : '-',
            style: TextStyles.getSubHeadingS2Style()
                .copyWith(color: HBColors.purplePrimary),
          ),
          TextSpan(
            text: '/${ScoreFormat.score(card.max)}',
            style:
                TextStyles.getBodyB5Style().copyWith(color: HBColors.blackLow),
          ),
        ])),
        if (card.grade.isNotEmpty) ...[
          SizedBox(width: Dimens.dimen_16),
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: Dimens.dimen_8, vertical: Dimens.dimen_4),
            decoration: BoxDecoration(
              color: HBColors.purplePrimary,
              borderRadius: BorderRadius.circular(Dimens.dimen_4),
            ),
            child: HBTextView(
              data: card.grade,
              style: TextStyles.getBodyB1Style(),
              textColor: HBColors.whitePrimary,
            ),
          ),
        ],
      ],
    );
  }
}

/// A titled block with a score ring and its rows. When [collapsible], the rows
/// sit behind a "View Details" link.
class _Section extends StatefulWidget {
  final String title;
  final String subtitle;
  final ScorePart score;
  final Color color;

  /// Colour of the value inside the ring; [color] when null.
  final Color? valueColor;
  final bool collapsible;
  final List<Widget> rows;

  /// Draws a divider below the rows while they show.
  final bool dividerAfterRows;

  const _Section({
    required this.title,
    required this.subtitle,
    required this.score,
    required this.color,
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
    final showRows = !widget.collapsible || _open;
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
                  if (widget.collapsible) _toggle(),
                ],
              ),
            ),
            _ring(),
          ],
        ),
        if (showRows) ...[
          if (widget.collapsible) ...[
            SizedBox(height: Dimens.dimen_12),
            Container(
              padding: EdgeInsets.fromLTRB(Dimens.dimen_8, Dimens.dimen_12,
                  Dimens.dimen_8, Dimens.dimen_6),
              decoration: BoxDecoration(
                color: HBColors.secondaryBackground,
                borderRadius: BorderRadius.circular(Dimens.dimen_8),
              ),
              child: _rows(),
            ),
          ] else ...[
            _divider(),
            _rows(),
          ],
          if (widget.dividerAfterRows) ...[
            SizedBox(height: Dimens.dimen_12),
            Divider(height: 1, color: HBColors.grayHigh),
          ],
        ],
      ],
    );
  }

  Widget _rows() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final row in widget.rows)
            Padding(
              padding: EdgeInsets.only(bottom: Dimens.dimen_6),
              child: row,
            ),
        ],
      );

  Widget _toggle() => HbGestureDetector(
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
              Icon(
                _open ? Icons.keyboard_arrow_up : Icons.chevron_right,
                size: Dimens.dimen_16,
                color: HBColors.purplePrimary,
              ),
            ],
          ),
        ),
      );

  Widget _ring() {
    final value = widget.score.value;
    // Larger on a phone, where the ring has the row's width to itself.
    final large = widget.collapsible;
    return SizedBox.square(
      dimension: large ? Dimens.dimen_72 : Dimens.dimen_56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CircularProgressIndicator(
              value: widget.score.fraction,
              strokeWidth: large ? Dimens.dimen_8 : Dimens.dimen_6,
              strokeAlign: BorderSide.strokeAlignInside,
              color: widget.color,
              backgroundColor: widget.color.withValues(alpha: 0.15),
            ),
          ),
          Text.rich(TextSpan(children: [
            TextSpan(
              text: value == null ? '-' : ScoreFormat.score(value),
              style: (large
                      ? TextStyles.getSubHeadingS2Style()
                      : TextStyles.getBodyB5Style())
                  .copyWith(color: widget.valueColor ?? widget.color),
            ),
            TextSpan(
              text: '/${ScoreFormat.score(widget.score.max)}',
              style: (large
                      ? TextStyles.getBodyB2Style()
                      : TextStyles.getBodyB6Style())
                  .copyWith(color: HBColors.blackHigh),
            ),
          ])),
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
    final value = part.value;
    final valueStyle =
        small ? TextStyles.getBodyB2Style() : TextStyles.getSubHeadingS2Style();
    final maxStyle =
        small ? TextStyles.getBodyB6Style() : TextStyles.getBodyB3Style();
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
        Text.rich(TextSpan(children: [
          TextSpan(
            text: value == null ? '-' : ScoreFormat.score(value),
            style: valueStyle.copyWith(
                color: small ? HBColors.blackHigh : HBColors.purplePrimary),
          ),
          TextSpan(
            text: '/${ScoreFormat.score(part.max)}',
            style: maxStyle.copyWith(color: HBColors.blackMedium),
          ),
        ])),
      ],
    );
  }
}

/// Rows indented behind a purple rule.
class _SubRows extends StatelessWidget {
  final List<Widget> rows;

  const _SubRows(this.rows);

  @override
  Widget build(BuildContext context) => Container(
        margin: EdgeInsets.only(left: Dimens.dimen_4),
        padding: EdgeInsets.only(left: Dimens.dimen_6),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
                color: HBColors.purplePrimary.withValues(alpha: 0.5)),
          ),
        ),
        child: Column(children: rows),
      );
}
