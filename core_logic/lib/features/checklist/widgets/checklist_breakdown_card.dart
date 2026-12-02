import 'dart:math' as math;

import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../model/checklist_breakdown.dart';
import 'chart_card.dart';

/// Hairline slices (e.g. 0.2%) are drawn at a minimum sweep so they stay
/// visible. Display only: the counts and shares shown are the real values.
const double _minSweepFraction = 0.02;

class ChecklistBreakdownCard extends StatefulWidget {
  final ChecklistBreakdown breakdown;
  final bool compact;

  const ChecklistBreakdownCard({
    super.key,
    required this.breakdown,
    this.compact = false,
  });

  @override
  State<ChecklistBreakdownCard> createState() => _ChecklistBreakdownCardState();
}

class _ChecklistBreakdownCardState extends State<ChecklistBreakdownCard> {
  static const Color _partialColor = HBColors.yellowPrimary;

  /// Vertical room above and below the donut for the labels.
  static const double _verticalPad = 32;

  int _touchedIndex = -1;

  ChecklistBreakdown get breakdown => widget.breakdown;

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final slices = [
      _Slice(strings.getText(key: 'filled'), breakdown.filled,
          HBColors.purplePrimary),
      _Slice(strings.getText(key: 'partially_filled'),
          breakdown.partiallyFilled, _partialColor),
      _Slice(strings.getText(key: 'not_filled'), breakdown.notFilled,
          HBColors.redPrimary),
    ];
    final size = Dimens.getAdjustedDimen(widget.compact ? 200 : 218);
    final centerSpace = size * 0.13;
    final segment = size * 0.21;

    final shown = [
      for (final slice in slices)
        if (slice.count > 0) slice,
    ];
    final sweeps = _displaySweeps(shown, breakdown.total);

    return ChartCard(
      title: strings.getText(key: 'checklist_breakdown'),
      compact: widget.compact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: double.infinity,
            height: size + _verticalPad * 2,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _LabelPainter(
                      slices: shown,
                      sweeps: sweeps,
                      total: breakdown.total,
                      outerRadius: centerSpace + segment,
                      countStyle: TextStyles.getBodyB6Style(),
                      shareStyle: TextStyles.getBodyB6Style(),
                    ),
                  ),
                ),
                Center(
                  child: SizedBox(
                    width: size,
                    height: size,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 0,
                        centerSpaceRadius: centerSpace,
                        startDegreeOffset: -90,
                        pieTouchData: PieTouchData(
                          touchCallback: (event, response) {
                            setState(() {
                              _touchedIndex = !event.isInterestedForInteractions ||
                                      response?.touchedSection == null
                                  ? -1
                                  : response!
                                      .touchedSection!.touchedSectionIndex;
                            });
                          },
                          mouseCursorResolver: (event, response) =>
                              response?.touchedSection == null
                                  ? MouseCursor.defer
                                  : SystemMouseCursors.click,
                        ),
                        sections: [
                          for (var i = 0; i < shown.length; i++)
                            PieChartSectionData(
                              value: sweeps[i],
                              color: shown[i].color,
                              showTitle: false,
                              radius: i == _touchedIndex
                                  ? segment * 1.1
                                  : segment,
                            ),
                        ],
                      ),
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        HBTextView(
                          data: strings.getText(key: 'total'),
                          style: TextStyles.getBodyB6Style(),
                          textColor: HBColors.blackHigh,
                        ),
                        HBTextView(
                          data: '${breakdown.total}',
                          style: widget.compact
                              ? TextStyles.getHeadingH3Style()
                              : TextStyles.getHeadingH4Style(),
                          textColor: HBColors.blackHigh,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: Dimens.dimen_16),
          for (var i = 0; i < slices.length; i++) ...[
            if (i > 0) SizedBox(height: Dimens.dimen_12),
            _legendRow(slices[i]),
          ],
        ],
      ),
    );
  }

  static List<double> _displaySweeps(List<_Slice> slices, int total) => [
        for (final slice in slices)
          math.max(slice.count.toDouble(), total * _minSweepFraction),
      ];

  Widget _legendRow(_Slice slice) {
    return Row(
      children: [
        Container(
          width: Dimens.dimen_8,
          height: Dimens.dimen_8,
          decoration: BoxDecoration(color: slice.color, shape: BoxShape.circle),
        ),
        SizedBox(width: Dimens.dimen_8),
        Expanded(
          child: HBTextView(
            data: slice.label,
            style: TextStyles.getBodyB3Style(),
            textColor: HBColors.blackHigh,
          ),
        ),
        HBTextView(
          data: _pct(breakdown.percentOf(slice.count)),
          style: TextStyles.getBodyB3Style(),
          textColor: HBColors.blackHigh,
        ),
        SizedBox(width: Dimens.dimen_4),
        HBTextView(
          data: '(${slice.count})',
          style: TextStyles.getBodyB6Style(),
          textColor: HBColors.blackLow,
        ),
      ],
    );
  }

  static String _pct(double v) => '${v.toStringAsFixed(1)}%';
}


class _Slice {
  final String label;
  final int count;
  final Color color;

  const _Slice(this.label, this.count, this.color);
}

class _LabelPainter extends CustomPainter {
  final List<_Slice> slices;
  final List<double> sweeps;
  final int total;
  final double outerRadius;
  final TextStyle countStyle;
  final TextStyle shareStyle;

  static const double _stubLong = 40;
  static const double _stubShort = 14;
  static const double _tick = 14;
  static const double _textLineGap = 2;
  static const double _edgeMargin = 6;

  /// Labels of slices closer than this (in degrees) on one side would crowd.
  static const double _crowdDegrees = 20;

  const _LabelPainter({
    required this.slices,
    required this.sweeps,
    required this.total,
    required this.outerRadius,
    required this.countStyle,
    required this.shareStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final sweepTotal = sweeps.fold<double>(0, (sum, v) => sum + v);
    if (sweepTotal == 0) return;

    final placed = <({bool isRight, double midDeg})>[];
    var cumulative = 0.0;
    for (var i = 0; i < slices.length; i++) {
      final slice = slices[i];
      final fraction = sweeps[i] / sweepTotal;
      final midDeg = -90 + (cumulative + fraction / 2) * 360;
      cumulative += fraction;

      final rad = midDeg * math.pi / 180;
      final dir = Offset(math.cos(rad), math.sin(rad));

      // A slice whose label would land next to an earlier one on the same
      // side (tiny neighbours at the top) puts its label on the other side.
      var isRight = dir.dx >= 0;
      if (placed.any((p) => p.isRight == isRight &&
          (p.midDeg - midDeg).abs() < _crowdDegrees)) {
        isRight = !isRight;
      }
      placed.add((isRight: isRight, midDeg: midDeg));
      final anchor = center + dir * outerRadius;
      final knee = center + dir * (outerRadius + (i.isEven ? _stubLong : _stubShort));

      final countTp = _tp(
          '${slice.count}', countStyle.copyWith(color: HBColors.blackHigh));
      final shareTp = _tp(
          _ChecklistBreakdownCardState._pct(
              slice.count * 100 / total),
          shareStyle.copyWith(color: slice.color));
      final blockW = math.max(countTp.width, shareTp.width);

      double textLeft;
      if (isRight) {
        textLeft = knee.dx + _tick;
      } else {
        textLeft = knee.dx - _tick - blockW;
      }
      textLeft = textLeft
          .clamp(_edgeMargin, math.max(_edgeMargin, size.width - _edgeMargin - blockW))
          .toDouble();
      final textRight = textLeft + blockW;
      final lineEndX = isRight ? textRight : textLeft;

      var lineY = knee.dy;
      final top = lineY - _textLineGap - countTp.height;
      if (top < 0) lineY -= top;
      final bottom = lineY + _textLineGap + shareTp.height;
      if (bottom > size.height) lineY -= bottom - size.height;

      canvas.drawPath(
        Path()
          ..moveTo(anchor.dx, anchor.dy)
          ..lineTo(knee.dx, knee.dy)
          ..lineTo(lineEndX, lineY),
        Paint()
          ..color = slice.color
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke,
      );

      final countX = isRight ? textRight - countTp.width : textLeft;
      countTp.paint(
          canvas, Offset(countX, lineY - _textLineGap - countTp.height));
      final shareX = isRight ? textRight - shareTp.width : textLeft;
      shareTp.paint(canvas, Offset(shareX, lineY + _textLineGap));
    }
  }

  TextPainter _tp(String text, TextStyle style) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  bool shouldRepaint(_LabelPainter old) =>
      old.slices != slices ||
      old.sweeps != sweeps ||
      old.outerRadius != outerRadius;
}
