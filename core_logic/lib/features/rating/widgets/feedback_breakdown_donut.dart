import 'dart:math' as math;

import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../model/feedback_distribution.dart';
import '../utils/rating_format.dart';

/// One colour per star, best to worst.
const Map<int, Color> _starColor = {
  5: HBColors.purplePrimary,
  4: HBColors.greenPrimary,
  3: HBColors.orangePrimary,
  2: HBColors.yellowPrimary,
  1: HBColors.redPrimary,
};

Color feedbackBucketColor(int stars) => _starColor[stars] ?? HBColors.blackLow;

/// Hairline slices (e.g. 0.7%) are drawn at this share of the ring at least,
/// so they stay visible. Display only: the labels show the real values.
const double _minSweepFraction = 0.02;

/// A slice smaller than this share has no label at the edge: several small
/// slices sit too close together for their labels to stay apart. Its numbers
/// show in a badge while the pointer is on it instead.
const double _labelMinFraction = 0.03;

bool _hasEdgeLabel(FeedbackBucket bucket, int total) =>
    total > 0 && bucket.count / total >= _labelMinFraction;

String _countAndShare(FeedbackBucket bucket) =>
    '${RatingFormat.compactNumber(bucket.count)} | '
    '${RatingFormat.percent(bucket.pct)}';

List<double> _displaySweepValues(List<FeedbackBucket> buckets) {
  final total = buckets.fold<int>(0, (sum, b) => sum + b.count);
  return [
    for (final b in buckets)
      b.count == 0
          ? 0.0
          : math.max(b.count.toDouble(), total * _minSweepFraction),
  ];
}

/// The star split as a donut around the average. Each star gets a label at
/// the left or right edge, joined to its slice by a line; a star with a very
/// small share shows its numbers only while the pointer is on its slice.
///
/// The lines and labels are drawn by one CustomPainter that reads the width
/// at paint time. There is no LayoutBuilder, because the web page evens out
/// the card heights with IntrinsicHeight, which a LayoutBuilder cannot sit
/// under.
class FeedbackBreakdownDonut extends StatefulWidget {
  final FeedbackDistribution data;

  /// Height of the donut together with its labels; the ring is sized from it.
  final double height;

  /// The phone size: smaller label text.
  final bool compact;

  const FeedbackBreakdownDonut({
    super.key,
    required this.data,
    required this.height,
    this.compact = false,
  });

  @override
  State<FeedbackBreakdownDonut> createState() => _FeedbackBreakdownDonutState();
}

class _FeedbackBreakdownDonutState extends State<FeedbackBreakdownDonut> {
  int _touchedIndex = -1;

  // The ring is about two thirds of the height across, which leaves the
  // labels their room at the sides.
  double get _centerSpaceRadius => widget.height * 0.135;
  double get _segmentRadius => widget.height * 0.21;
  double get _hoveredSegmentRadius => _segmentRadius * 1.08;

  @override
  Widget build(BuildContext context) {
    // Drawn clockwise from the top, one star first.
    final buckets = widget.data.buckets.reversed.toList();
    final hasRatings = buckets.any((b) => b.count > 0);

    return SizedBox(
      width: double.infinity,
      height: widget.height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (hasRatings)
            Positioned.fill(
              child: CustomPaint(
                painter: _CalloutPainter(
                  buckets: buckets,
                  outerRadius: _centerSpaceRadius + _segmentRadius,
                  starStyle: (widget.compact
                          ? TextStyles.getBodyB6Style()
                          : TextStyles.getBodyB3Style())
                      .copyWith(color: HBColors.blackMedium),
                  countStyle: widget.compact
                      ? TextStyles.getBodyB5Style()
                      : TextStyles.getBodyB2Style(),
                ),
              ),
            ),
          SizedBox(
            width: widget.height,
            height: widget.height,
            child: PieChart(
              PieChartData(
                sectionsSpace: 0,
                centerSpaceRadius: _centerSpaceRadius,
                startDegreeOffset: -90,
                pieTouchData: PieTouchData(
                  enabled: hasRatings,
                  touchCallback: (event, response) {
                    final touched = event.isInterestedForInteractions
                        ? response?.touchedSection?.touchedSectionIndex ?? -1
                        : -1;
                    if (touched != _touchedIndex) {
                      setState(() => _touchedIndex = touched);
                    }
                  },
                ),
                sections: hasRatings
                    ? _buildSections(buckets)
                    : [
                        // No ratings: a plain grey ring.
                        PieChartSectionData(
                          value: 1,
                          color: HBColors.grayHigh,
                          radius: _segmentRadius,
                          showTitle: false,
                        ),
                      ],
              ),
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
            ),
          ),
          _buildAverage(),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildSections(List<FeedbackBucket> buckets) {
    final sweepValues = _displaySweepValues(buckets);
    final total = buckets.fold<int>(0, (sum, b) => sum + b.count);

    return [
      for (var i = 0; i < buckets.length; i++)
        PieChartSectionData(
          value: sweepValues[i],
          color: feedbackBucketColor(buckets[i].stars),
          showTitle: false,
          // The slice under the pointer stands out a little.
          radius:
              i == _touchedIndex ? _hoveredSegmentRadius : _segmentRadius,
          badgeWidget:
              i == _touchedIndex && !_hasEdgeLabel(buckets[i], total)
                  ? _HoverBadge(bucket: buckets[i])
                  : null,
          badgePositionPercentageOffset: 1.5,
        ),
    ];
  }

  /// "Avg" over the average rating, in the middle of the ring.
  Widget _buildAverage() {
    final compact = widget.compact;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HBTextView(
          data: inject<StringManager>().getText(key: 'avg'),
          style: compact
              ? TextStyles.getBodyB5Style()
              : TextStyles.getBodyB2Style(),
          textColor: HBColors.blackHigh,
        ),
        HBTextView(
          data: RatingFormat.rating(widget.data.avgRating),
          style: compact
              ? TextStyles.getSubHeadingS2Style()
              : TextStyles.getHeadingH4Style(),
          textColor: HBColors.blackHigh,
        ),
      ],
    );
  }
}

/// The numbers of a slice too small for a label at the edge, shown beside it
/// while the pointer is on it.
class _HoverBadge extends StatelessWidget {
  final FeedbackBucket bucket;

  const _HoverBadge({required this.bucket});

  @override
  Widget build(BuildContext context) {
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
        children: [
          HBTextView(
            data: '${bucket.stars}',
            style: TextStyles.getBodyB6Style(),
            textColor: HBColors.blackMedium,
          ),
          HBTextView(
            data: _countAndShare(bucket),
            style: TextStyles.getBodyB5Style(),
            textColor: feedbackBucketColor(bucket.stars),
          ),
        ],
      ),
    );
  }
}

/// One star's label: where its line leaves the ring and where the label sits.
class _Callout {
  final Color color;

  /// On the ring's outer edge, in the middle of the slice.
  final Offset anchor;

  /// End of the short stub that leaves the ring straight outwards.
  final Offset knee;

  /// Whether the label is at the right edge.
  final bool isRight;
  final TextPainter star;
  final TextPainter count;

  /// The height of the label's line; the star number is above it and the
  /// count below.
  double lineY;

  double get width => math.max(star.width, count.width);

  _Callout({
    required this.color,
    required this.anchor,
    required this.knee,
    required this.isRight,
    required this.star,
    required this.count,
  }) : lineY = knee.dy;
}

/// Draws the labels of the donut. A label is the star number over a line and
/// "count | share" under it, at the left or right edge, whichever side its
/// slice faces. The line runs from the slice to the edge. Labels on one side
/// are moved apart when they would overlap. Slices under [_labelMinFraction]
/// get none.
class _CalloutPainter extends CustomPainter {
  /// In the order the slices are drawn: one star first.
  final List<FeedbackBucket> buckets;
  final double outerRadius;
  final TextStyle starStyle;
  final TextStyle countStyle;

  /// How far the line leaves the ring before it turns towards the edge.
  static const double _stub = 10;

  /// Space between the labels and the edge.
  static const double _edgeMargin = 4;

  /// Space between the line and the text above and below it.
  static const double _textLineGap = 2;

  /// Least space between two labels on the same side.
  static const double _labelGap = 4;

  /// Space between a side's labels and the slant of a line.
  static const double _columnGap = 4;

  const _CalloutPainter({
    required this.buckets,
    required this.outerRadius,
    required this.starStyle,
    required this.countStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final callouts = _buildCallouts(size);

    for (final isRight in const [true, false]) {
      final side = callouts.where((c) => c.isRight == isRight).toList()
        ..sort((a, b) => a.lineY.compareTo(b.lineY));
      if (side.isEmpty) continue;
      _moveApart(side, size.height);

      final edgeX = isRight ? size.width - _edgeMargin : _edgeMargin;
      final towardsEdge = isRight ? 1.0 : -1.0;
      // Where this side's labels end, on the donut's side of them.
      final widest = side.map((c) => c.width).reduce(math.max);
      final columnX = edgeX - towardsEdge * (widest + _columnGap);
      for (final callout in side) {
        _paintCallout(canvas, callout, edgeX, towardsEdge, columnX);
      }
    }
  }

  List<_Callout> _buildCallouts(Size size) {
    final center = size.center(Offset.zero);
    // The same shares the ring is drawn with, so lines start on the slices.
    final sweepValues = _displaySweepValues(buckets);
    final sweepTotal = sweepValues.fold<double>(0, (sum, v) => sum + v);
    if (sweepTotal == 0) return const [];

    final total = buckets.fold<int>(0, (sum, b) => sum + b.count);
    final callouts = <_Callout>[];
    var drawn = 0.0;
    for (var i = 0; i < buckets.length; i++) {
      final bucket = buckets[i];
      final share = sweepValues[i] / sweepTotal;
      final middle = (-90 + (drawn + share / 2) * 360) * math.pi / 180;
      drawn += share;
      if (!_hasEdgeLabel(bucket, total)) continue;

      final direction = Offset(math.cos(middle), math.sin(middle));
      final color = feedbackBucketColor(bucket.stars);
      callouts.add(_Callout(
        color: color,
        anchor: center + direction * outerRadius,
        knee: center + direction * (outerRadius + _stub),
        isRight: direction.dx >= 0,
        star: _layout('${bucket.stars}', starStyle),
        count: _layout(
          _countAndShare(bucket),
          countStyle.copyWith(color: color),
        ),
      ));
    }
    return callouts;
  }

  /// Shifts the labels of one side, sorted top to bottom, so none overlap
  /// and all stay inside [height].
  void _moveApart(List<_Callout> side, double height) {
    var top = 0.0;
    for (final callout in side) {
      final minLineY = top + callout.star.height + _textLineGap;
      if (callout.lineY < minLineY) callout.lineY = minLineY;
      top = callout.lineY + _textLineGap + callout.count.height + _labelGap;
    }

    var bottom = height;
    for (final callout in side.reversed) {
      final maxLineY = bottom - callout.count.height - _textLineGap;
      if (callout.lineY > maxLineY) callout.lineY = maxLineY;
      bottom = callout.lineY - _textLineGap - callout.star.height - _labelGap;
    }
  }

  /// [edgeX] is where the label is pinned, [towardsEdge] is 1 on the right
  /// and -1 on the left, and [columnX] is where the side's labels end.
  void _paintCallout(
    Canvas canvas,
    _Callout callout,
    double edgeX,
    double towardsEdge,
    double columnX,
  ) {
    // A label that was moved has a slant in its line. The slant ends just
    // before the labels, so it does not run through another label.
    final rise = (callout.lineY - callout.knee.dy).abs();
    final room = (columnX - callout.knee.dx) * towardsEdge;
    final double slantStartX;
    final double slantEndX;
    if (room > 0) {
      slantEndX = columnX;
      slantStartX = columnX - towardsEdge * math.min(rise, room);
    } else {
      // The knee is already beside the labels: slant straight from it.
      final toEdge = math.max((edgeX - callout.knee.dx) * towardsEdge, 0.0);
      slantStartX = callout.knee.dx;
      slantEndX = callout.knee.dx + towardsEdge * math.min(rise, toEdge);
    }

    canvas.drawPath(
      Path()
        ..moveTo(callout.anchor.dx, callout.anchor.dy)
        ..lineTo(callout.knee.dx, callout.knee.dy)
        ..lineTo(slantStartX, callout.knee.dy)
        ..lineTo(slantEndX, callout.lineY)
        ..lineTo(edgeX, callout.lineY),
      Paint()
        ..color = callout.color
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );

    double textX(TextPainter text) =>
        towardsEdge > 0 ? edgeX - text.width : edgeX;
    callout.star.paint(
      canvas,
      Offset(
        textX(callout.star),
        callout.lineY - _textLineGap - callout.star.height,
      ),
    );
    callout.count.paint(
      canvas,
      Offset(textX(callout.count), callout.lineY + _textLineGap),
    );
  }

  TextPainter _layout(String text, TextStyle style) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  bool shouldRepaint(_CalloutPainter oldDelegate) =>
      oldDelegate.buckets != buckets ||
      oldDelegate.outerRadius != outerRadius ||
      oldDelegate.starStyle != starStyle ||
      oldDelegate.countStyle != countStyle;
}

/// The colour key of the donut: one chip per star, five first. [vertical]
/// stacks the chips, for the phone, where the key is beside the donut.
class FeedbackBreakdownLegend extends StatelessWidget {
  final bool vertical;

  const FeedbackBreakdownLegend({super.key, this.vertical = false});

  static const List<int> _stars = [5, 4, 3, 2, 1];

  @override
  Widget build(BuildContext context) {
    if (vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final stars in _stars) ...[
            if (stars != _stars.first) SizedBox(height: Dimens.dimen_12),
            _LegendChip(stars: stars),
          ],
        ],
      );
    }

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: Dimens.dimen_16,
      runSpacing: Dimens.dimen_8,
      children: [for (final stars in _stars) _LegendChip(stars: stars)],
    );
  }
}

class _LegendChip extends StatelessWidget {
  final int stars;

  const _LegendChip({required this.stars});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: Dimens.dimen_12,
          height: Dimens.dimen_12,
          decoration: BoxDecoration(
            color: feedbackBucketColor(stars),
            borderRadius: BorderRadius.circular(Dimens.dimen_2),
          ),
        ),
        SizedBox(width: Dimens.dimen_2),
        SizedBox(
          width: Dimens.dimen_10,
          child: HBTextView(
            data: '$stars',
            style: TextStyles.getBodyB2Style(),
            textColor: HBColors.blackHigh,
            textAlignment: TextAlign.right,
          ),
        ),
        SizedBox(width: Dimens.dimen_2),
        HBImages.getLocalSVGImage(
          HBImages.ratingStarFilled,
          context,
          width: Dimens.dimen_12,
          height: Dimens.dimen_12,
        ),
      ],
    );
  }
}
