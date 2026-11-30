import 'dart:math' as math;

import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../model/feedback_distribution.dart';
import '../utils/rating_format.dart';

/// Orange `#FFAA00` has no token in core_flutter — kept inline.
final Map<int, Color> _starColor = {
  5: HBColors.purplePrimary,
  4: HBColors.greenPrimary,
  3: HBColors.yellowPrimary,
  2: const Color(0xFFFFAA00),
  1: HBColors.redPrimary,
};

Color feedbackBucketColor(int stars) => _starColor[stars] ?? HBColors.blackLow;

/// Hairline slices (e.g. 0.7%) render at a minimum sweep so they stay visible
/// and their callout anchors fan apart. Display-only — counts/pcts shown are
/// the real values.
const double _minSweepFraction = 0.02;

/// Only slices at least this large get an on-chart callout — they have enough
/// angular room to place cleanly. Smaller slices' values live in the legend
/// (and pop on hover), which keeps adjacent tiny slices from crowding.
const double _calloutMinFraction = 0.03;

bool _hasEdgeCallout(FeedbackBucket bucket, int total) =>
    total > 0 && bucket.count / total >= _calloutMinFraction;

List<double> _displaySweepValues(List<FeedbackBucket> buckets) {
  final total = buckets.fold<int>(0, (sum, b) => sum + b.count);
  return [
    for (final b in buckets)
      b.count == 0
          ? 0.0
          : math.max(b.count.toDouble(), total * _minSweepFraction),
  ];
}

/// Slices below [_calloutMinFraction] are hover-only so the labelled callouts never
/// collide. Lines and labels are drawn in one CustomPainter that reads the width at
/// paint time — no LayoutBuilder, because the host equalizes card heights with
/// IntrinsicHeight and LayoutBuilder throws on intrinsics.
class FeedbackBreakdownDonut extends StatefulWidget {
  final FeedbackDistribution data;
  final double size;

  const FeedbackBreakdownDonut({
    super.key,
    required this.data,
    this.size = 218,
  });

  @override
  State<FeedbackBreakdownDonut> createState() => _FeedbackBreakdownDonutState();
}

class _FeedbackBreakdownDonutState extends State<FeedbackBreakdownDonut> {
  int _touchedIndex = -1;

  double get _centerSpaceRadius => widget.size * 0.13;
  double get _segmentRadius => widget.size * 0.21;
  double get _hoveredSegmentRadius => _segmentRadius * 1.10;

  /// Vertical room above/below the donut so edge labels can spread.
  static const double _verticalPad = 32;

  @override
  Widget build(BuildContext context) {
    final buckets = widget.data.buckets.reversed.toList();
    if (buckets.isEmpty || widget.data.totalRatingCount == 0) {
      return _EmptyDonutRing(
        size: widget.size,
        centerSpaceRadius: _centerSpaceRadius,
        ringRadius: _segmentRadius,
        center: _avgCenter('--'),
      );
    }

    final sweepValues = _displaySweepValues(buckets);
    final total = buckets.fold<int>(0, (sum, b) => sum + b.count);
    return SizedBox(
      width: double.infinity,
      height: widget.size + _verticalPad * 2,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _CalloutPainter(
                buckets: buckets,
                outerRadius: _centerSpaceRadius + _segmentRadius,
                starStyle: TextStyles.getBodyB6Style(),
                countStyle: TextStyles.getBodyB5Style(),
              ),
            ),
          ),
          Center(
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: _centerSpaceRadius,
                  startDegreeOffset: -90,
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) {
                      setState(() {
                        if (!event.isInterestedForInteractions ||
                            response == null ||
                            response.touchedSection == null) {
                          _touchedIndex = -1;
                          return;
                        }
                        _touchedIndex =
                            response.touchedSection!.touchedSectionIndex;
                      });
                    },
                    mouseCursorResolver: (event, response) {
                      return response == null || response.touchedSection == null
                          ? MouseCursor.defer
                          : SystemMouseCursors.click;
                    },
                  ),
                  sections: [
                    for (int i = 0; i < buckets.length; i++)
                      PieChartSectionData(
                        value: sweepValues[i],
                        color: feedbackBucketColor(buckets[i].stars),
                        showTitle: false,
                        radius: i == _touchedIndex
                            ? _hoveredSegmentRadius
                            : _segmentRadius,
                        // Slices too small for a static edge label reveal
                        // their values as a floating badge while hovered —
                        // one badge at a time, so it can never overlap.
                        badgeWidget: i == _touchedIndex &&
                                !_hasEdgeCallout(buckets[i], total)
                            ? _HoverBadge(
                                bucket: buckets[i],
                                color: feedbackBucketColor(buckets[i].stars),
                              )
                            : null,
                        badgePositionPercentageOffset: 1.5,
                      ),
                  ],
                ),
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
              ),
            ),
          ),
          Positioned.fill(
            child: Center(child: _avgCenter(widget.data.avgRating.toString())),
          ),
        ],
      ),
    );
  }

  Widget _avgCenter(String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HBTextView(
          data: 'Avg',
          style: TextStyles.getBodyB3Style(),
          textColor: HBColors.blackHigh,
        ),
        HBTextView(
          data: value,
          style: TextStyles.getHeadingH4Style(),
          textColor: HBColors.blackHigh,
        ),
      ],
    );
  }
}

/// Floating label revealed while a sub-threshold slice is hovered/touched.
class _HoverBadge extends StatelessWidget {
  final FeedbackBucket bucket;
  final Color color;
  const _HoverBadge({required this.bucket, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = RatingFormat.percent(bucket.pct);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.dimen_6,
        vertical: Dimens.dimen_2,
      ),
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius: BorderRadius.circular(Dimens.dimen_6),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          HBTextView(
            data: bucket.stars.toString(),
            style: TextStyles.getBodyB6Style(),
            textColor: HBColors.blackHigh,
          ),
          HBTextView(
            data: '${RatingFormat.compactNumber(bucket.count)}|$pct',
            style: TextStyles.getBodyB5Style(),
            textColor: color,
          ),
        ],
      ),
    );
  }
}

class _Callout {
  final FeedbackBucket bucket;
  final Color color;
  final Offset anchor; // on the ring edge
  final Offset knee; // end of the radial stub, just outside the ring
  final bool isRight;

  const _Callout({
    required this.bucket,
    required this.color,
    required this.anchor,
    required this.knee,
    required this.isRight,
  });
}

/// Draws radial callout labels: each label sits just outside the ring at its
/// slice's own angle (top slice → up, right slice → right, …). A short elbow
/// (radial stub + horizontal tick) links slice to label; text is placed
/// outward and only clamped to stay on-canvas — no vertical spreading, so
/// slices in the same narrow arc will crowd (accepted trade-off).
class _CalloutPainter extends CustomPainter {
  final List<FeedbackBucket> buckets;
  final double outerRadius;
  final TextStyle starStyle;
  final TextStyle countStyle;

  static const double _stubOdd = 40; // odd-rating leader (longer)
  static const double _stubEven = 14; // even-rating leader (a little shorter)
  static const double _tick = 14; // horizontal tick before the text
  static const double _textLineGap = 2; // line → star / count
  static const double _edgeMargin = 6; // keep labels off the canvas edge

  const _CalloutPainter({
    required this.buckets,
    required this.outerRadius,
    required this.starStyle,
    required this.countStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final c in _buildCallouts(size)) {
      final pct = RatingFormat.percent(c.bucket.pct);
      final starTp = _tp(c.bucket.stars.toString(),
          starStyle.copyWith(color: HBColors.blackHigh));
      final countTp = _tp('${RatingFormat.compactNumber(c.bucket.count)}|$pct',
          countStyle.copyWith(color: c.color));
      final blockW = math.max(starTp.width, countTp.width);

      double textLeft;
      if (c.isRight) {
        textLeft = c.knee.dx + _tick;
        if (textLeft + blockW > size.width - _edgeMargin) {
          textLeft = size.width - _edgeMargin - blockW;
        }
      } else {
        var textRight = c.knee.dx - _tick;
        if (textRight - blockW < _edgeMargin) textRight = _edgeMargin + blockW;
        textLeft = textRight - blockW;
      }
      // Never let the block start before the margin (narrow card / dominant
      // slice whose knee sits inside the label width).
      if (textLeft < _edgeMargin) textLeft = _edgeMargin;
      if (textLeft + blockW > size.width - _edgeMargin) {
        textLeft = size.width - _edgeMargin - blockW;
      }
      final textRight = textLeft + blockW;
      final lineEndX = c.isRight ? textRight : textLeft;

      // Vertical: keep the two-line block on-canvas.
      var lineY = c.knee.dy;
      final top = lineY - _textLineGap - starTp.height;
      if (top < 0) lineY -= top;
      final bottom = lineY + _textLineGap + countTp.height;
      if (bottom > size.height) lineY -= bottom - size.height;

      canvas.drawPath(
        Path()
          ..moveTo(c.anchor.dx, c.anchor.dy)
          ..lineTo(c.knee.dx, c.knee.dy)
          ..lineTo(lineEndX, lineY),
        Paint()
          ..color = c.color
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke,
      );

      // Star above the line's outer end; count spans the width just below it.
      final starX = c.isRight ? textRight - starTp.width : textLeft;
      starTp.paint(canvas, Offset(starX, lineY - _textLineGap - starTp.height));
      countTp.paint(canvas, Offset(textLeft, lineY + _textLineGap));
    }
  }

  TextPainter _tp(String text, TextStyle style) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
      )..layout();

  List<_Callout> _buildCallouts(Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    // Same display-sweep basis as the chart sections, so anchors sit on the
    // rendered slices (fl_chart normalizes by the sum of section values).
    final sweepValues = _displaySweepValues(buckets);
    final sweepTotal = sweepValues.fold<double>(0, (sum, v) => sum + v);
    final realTotal = buckets.fold<int>(0, (sum, b) => sum + b.count);
    if (sweepTotal == 0) return const [];

    final callouts = <_Callout>[];
    double cumulative = 0;
    for (int i = 0; i < buckets.length; i++) {
      final bucket = buckets[i];
      final fraction = sweepValues[i] / sweepTotal;
      final midDeg = -90 + (cumulative + fraction / 2) * 360;
      cumulative += fraction;
      if (bucket.count == 0) continue;
      if (!_hasEdgeCallout(bucket, realTotal)) continue;

      final rad = midDeg * math.pi / 180;
      final dir = Offset(math.cos(rad), math.sin(rad));
      // Stagger by star parity so adjacent ratings' labels sit at different
      // radial distances instead of colliding: odd → longer, even → shorter.
      final stub = bucket.stars.isOdd ? _stubOdd : _stubEven;
      callouts.add(_Callout(
        bucket: bucket,
        color: feedbackBucketColor(bucket.stars),
        anchor: center + dir * outerRadius,
        knee: center + dir * (outerRadius + stub),
        isRight: dir.dx >= 0,
      ));
    }
    return callouts;
  }

  @override
  bool shouldRepaint(_CalloutPainter oldDelegate) =>
      oldDelegate.buckets != buckets || oldDelegate.outerRadius != outerRadius;
}

class FeedbackBreakdownLegend extends StatelessWidget {
  final List<FeedbackBucket> buckets;
  final WrapAlignment alignment;

  const FeedbackBreakdownLegend({
    super.key,
    required this.buckets,
    this.alignment = WrapAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final stars = buckets.isEmpty
        ? const [5, 4, 3, 2, 1]
        : ([...buckets]..sort((a, b) => b.stars.compareTo(a.stars)))
            .map((b) => b.stars)
            .toList();
    return Wrap(
      alignment: alignment,
      spacing: Dimens.dimen_16,
      runSpacing: Dimens.dimen_8,
      children: [
        for (final s in stars)
          _LegendChip(stars: s, color: feedbackBucketColor(s)),
      ],
    );
  }
}

class _LegendChip extends StatelessWidget {
  final int stars;
  final Color color;
  const _LegendChip({required this.stars, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: Dimens.dimen_12,
          height: Dimens.dimen_12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(Dimens.dimen_2),
          ),
        ),
        SizedBox(width: Dimens.dimen_2),
        HBTextView(
          data: stars.toString(),
          style: TextStyles.getBodyB2Style(),
          textColor: HBColors.blackHigh,
        ),
        SizedBox(width: Dimens.dimen_2),
        Icon(Icons.star, size: Dimens.dimen_12, color: color),
      ],
    );
  }
}

class _EmptyDonutRing extends StatelessWidget {
  final double size;
  final double centerSpaceRadius;
  final double ringRadius;
  final Widget center;

  const _EmptyDonutRing({
    required this.size,
    required this.centerSpaceRadius,
    required this.ringRadius,
    required this.center,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 0,
              centerSpaceRadius: centerSpaceRadius,
              startDegreeOffset: -90,
              pieTouchData: PieTouchData(enabled: false),
              sections: [
                PieChartSectionData(
                  value: 1,
                  color: const Color(0xFFE0E0E0),
                  radius: ringRadius,
                  showTitle: false,
                ),
              ],
            ),
          ),
          center,
        ],
      ),
    );
  }
}
