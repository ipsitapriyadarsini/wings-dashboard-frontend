import 'package:core_flutter/core/ds_widgets/gesture_detector/hb_gesture_detector.dart';
import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:core_flutter/core/ds_widgets/loader/full_screen_loader.dart';
import 'package:core_flutter/core/ds_widgets/textView/widget/hb_text_view.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:core_flutter/core/res/dimens/dimens.dart';
import 'package:core_flutter/core/res/styles/styles.dart';
import 'package:core_flutter/core/singleton/singleton.dart';
import 'package:flutter/material.dart';

import '../../../base_widget/pill_tabs.dart';
import '../../checklist/widgets/cafeteria_fill_rate_table.dart'
    show TopBottomToggle;
import '../../dashboard/widgets/dashboard_error_tile.dart';
import '../model/rating_insights.dart';
import '../utils/rating_format.dart';

/// A card that opens to rank cafeterias or vendors by average rating: the
/// ten best or the ten worst, one bar each. It starts open on web and closed
/// on a phone ([compact]).
class CafeVendorBreakdownCard extends StatefulWidget {
  final List<RatingRankRow> rows;
  final bool loading;

  /// Whether the ranking's request failed. The error then takes the place of
  /// the bars, under the switches, with a button that calls [onRetry].
  final bool failed;
  final VoidCallback onRetry;
  final bool byCafeteria;
  final bool showTop;

  /// Whether to offer the Top 10 / Bottom 10 switch. With ten rows or fewer
  /// there is no bottom ten to switch to.
  final bool showTopBottom;
  final ValueChanged<bool> onGroupChanged;
  final ValueChanged<bool> onTopChanged;
  final bool compact;

  const CafeVendorBreakdownCard({
    super.key,
    required this.rows,
    required this.loading,
    required this.failed,
    required this.onRetry,
    required this.byCafeteria,
    required this.showTop,
    required this.showTopBottom,
    required this.onGroupChanged,
    required this.onTopChanged,
    this.compact = false,
  });

  @override
  State<CafeVendorBreakdownCard> createState() =>
      _CafeVendorBreakdownCardState();
}

class _CafeVendorBreakdownCardState extends State<CafeVendorBreakdownCard> {
  late bool _expanded = !widget.compact;

  /// Height kept for the loader and the "no data" note, so the card does not
  /// jump when a switch reloads the list.
  static const double _placeholderHeight = 120;

  @override
  Widget build(BuildContext context) {
    final strings = inject<StringManager>();
    final compact = widget.compact;

    return Container(
      decoration: BoxDecoration(
        color: HBColors.whitePrimary,
        border: Border.all(color: HBColors.grayHigh),
        borderRadius:
            BorderRadius.circular(compact ? Dimens.dimen_8 : Dimens.dimen_12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context, strings),
          if (_expanded)
            Padding(
              padding: compact
                  ? EdgeInsets.all(Dimens.dimen_12)
                  : EdgeInsets.fromLTRB(
                      Dimens.dimen_16,
                      Dimens.dimen_28,
                      Dimens.dimen_16,
                      Dimens.dimen_16,
                    ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildSwitches(strings),
                  SizedBox(height: compact ? Dimens.dimen_16 : Dimens.dimen_28),
                  _buildBody(strings),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// The title and the arrow; a tap anywhere on it opens or closes the card.
  Widget _buildHeader(BuildContext context, StringManager strings) {
    final compact = widget.compact;
    final arrowSize = compact ? Dimens.dimen_24 : Dimens.dimen_32;

    return HbGestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? Dimens.dimen_12 : Dimens.dimen_16,
          vertical: compact ? Dimens.dimen_10 : Dimens.dimen_12,
        ),
        decoration: BoxDecoration(
          color: HBColors.whitePrimary,
          border: _expanded
              ? const Border(bottom: BorderSide(color: HBColors.grayHigh))
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: HBTextView(
                data: strings.getText(key: 'cafe_vendor_breakdown'),
                style: compact
                    ? TextStyles.getSubHeadingS2Style()
                    : TextStyles.getHeadingH4Style(),
                textColor: HBColors.blackHigh,
                maxLines: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: Dimens.dimen_8),
            HBImages.getLocalSVGImage(
              _expanded ? HBImages.upArrowGray : HBImages.downArrowGray,
              context,
              width: arrowSize,
              height: arrowSize,
            ),
          ],
        ),
      ),
    );
  }

  /// Cafeteria or vendor, and top or bottom ten. Side by side on web; one
  /// under the other on a phone.
  Widget _buildSwitches(StringManager strings) {
    final group = PillTabs<bool>(
      tabs: {
        true: strings.getText(key: 'cafe_wise_avg_rating'),
        false: strings.getText(key: 'vendor_wise_avg_rating'),
      },
      selected: widget.byCafeteria,
      onSelected: widget.onGroupChanged,
    );
    final topBottom = widget.showTopBottom
        ? TopBottomToggle(
            showTop: widget.showTop,
            onChanged: widget.onTopChanged,
          )
        : null;

    if (widget.compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Its two long names shrink rather than be cut on a narrow phone.
          FittedBox(fit: BoxFit.scaleDown, child: group),
          if (topBottom != null) ...[
            SizedBox(height: Dimens.dimen_8),
            topBottom,
          ],
        ],
      );
    }
    return Wrap(
      spacing: Dimens.dimen_28,
      runSpacing: Dimens.dimen_12,
      children: [group, if (topBottom != null) topBottom],
    );
  }

  Widget _buildBody(StringManager strings) {
    if (widget.loading) {
      return SizedBox(
        height: Dimens.getAdjustedDimen(_placeholderHeight),
        child: Center(child: ProgressLoader.getFullScreenLoader()),
      );
    }
    if (widget.failed) {
      return DashboardErrorTile(
        onRetry: widget.onRetry,
        minHeight: Dimens.getAdjustedDimen(_placeholderHeight),
      );
    }
    if (widget.rows.isEmpty) {
      return SizedBox(
        height: Dimens.getAdjustedDimen(_placeholderHeight),
        child: Center(
          child: HBTextView(
            data: strings.getText(key: 'no_data'),
            style: TextStyles.getBodyB3Style(),
            textColor: HBColors.blackMedium,
          ),
        ),
      );
    }
    return Padding(
      padding: widget.compact
          ? EdgeInsets.zero
          : EdgeInsets.fromLTRB(
              Dimens.dimen_8,
              0,
              Dimens.dimen_8,
              Dimens.dimen_16,
            ),
      child: _RankBars(rows: widget.rows, compact: widget.compact),
    );
  }
}

/// One bar per row on a 0 to 5 scale, with the names down the left and the
/// scale along the top.
class _RankBars extends StatelessWidget {
  final List<RatingRankRow> rows;
  final bool compact;

  const _RankBars({required this.rows, required this.compact});

  static const String _noName = '--';

  @override
  Widget build(BuildContext context) {
    final nameStyle =
        compact ? TextStyles.getBodyB6Style() : TextStyles.getBodyB3Style();
    final scaleStyle = nameStyle.copyWith(color: HBColors.blackMedium);
    final rowHeight = Dimens.getAdjustedDimen(compact ? 24 : 28);
    // The scale's row is as tall as a line of its text.
    final scaleHeight = Dimens.getAdjustedDimen(compact ? 12 : 16);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: Dimens.getAdjustedDimen(compact ? 96 : 160),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: scaleHeight),
              for (final row in rows)
                Container(
                  height: rowHeight,
                  alignment: Alignment.centerRight,
                  child: HBTextView(
                    data: row.name.isEmpty ? _noName : row.name,
                    style: nameStyle,
                    textColor: HBColors.blackMedium,
                    textAlignment: TextAlign.right,
                    maxLines: 1,
                    textOverflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(width: Dimens.dimen_4),
        Expanded(
          child: SizedBox(
            height: scaleHeight + rowHeight * rows.length,
            child: CustomPaint(
              painter: _RankBarsPainter(
                ratings: [for (final row in rows) row.average],
                rowHeight: rowHeight,
                scaleHeight: scaleHeight,
                barHeight: Dimens.getAdjustedDimen(compact ? 10 : 12),
                valueGap: Dimens.getAdjustedDimen(compact ? 6 : 12),
                scaleStyle: scaleStyle,
                valueStyle: TextStyles.getBodyB6Style()
                    .copyWith(color: HBColors.blackMedium),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Draws the scale, the dashed grid and one bar per rating. A bar is a pale
/// track across the whole scale, filled up to the rating, with a solid cap at
/// the end and the rating written after it.
class _RankBarsPainter extends CustomPainter {
  final List<num> ratings;
  final double rowHeight;
  final double scaleHeight;
  final double barHeight;

  /// Space between a bar's cap and the rating written after it.
  final double valueGap;
  final TextStyle scaleStyle;
  final TextStyle valueStyle;

  static const int _maxRating = 5;

  /// Room at both ends for half of a scale number, so "0" and "5" fit.
  static const double _sideInset = 8;
  static const double _capWidth = 3;
  static const double _dash = 3;

  static const Color _fill = HBColors.orangePrimary;
  static const Color _track = Color(0x52D6DBED);
  static const Color _grid = Color(0x2600001A);
  static const Color _axis = Color(0x4D00001A);

  const _RankBarsPainter({
    required this.ratings,
    required this.rowHeight,
    required this.scaleHeight,
    required this.barHeight,
    required this.valueGap,
    required this.scaleStyle,
    required this.valueStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final left = _sideInset;
    final width = size.width - _sideInset * 2;
    if (width <= 0) return;
    final top = scaleHeight;
    final bottom = top + rowHeight * ratings.length;
    double xOf(num rating) =>
        left + width * (rating / _maxRating).clamp(0, 1).toDouble();

    for (var i = 0; i < ratings.length; i++) {
      final barTop = top + rowHeight * i + (rowHeight - barHeight) / 2;
      final end = xOf(ratings[i]);

      canvas.drawRect(
        Rect.fromLTWH(left, barTop, width, barHeight),
        Paint()..color = _track,
      );
      canvas.drawRect(
        Rect.fromLTRB(left, barTop, end, barTop + barHeight),
        Paint()..color = _fill.withValues(alpha: 0.3),
      );
      final capLeft = (end - _capWidth).clamp(left, end).toDouble();
      canvas.drawRect(
        Rect.fromLTRB(capLeft, barTop, end, barTop + barHeight),
        Paint()..color = _fill,
      );

      // After the cap, or inside the bar when there is no room after it.
      final value = _layout(RatingFormat.rating(ratings[i]), valueStyle);
      var valueLeft = end + valueGap;
      if (valueLeft + value.width > left + width) {
        valueLeft = capLeft - valueGap - value.width;
      }
      value.paint(
        canvas,
        Offset(valueLeft, barTop + (barHeight - value.height) / 2),
      );
    }

    final gridPaint = Paint()
      ..color = _grid
      ..strokeWidth = 1;
    for (var i = 0; i <= ratings.length; i++) {
      final y = top + rowHeight * i;
      _drawDashed(canvas, Offset(left, y), Offset(left + width, y), gridPaint);
    }
    for (var mark = 0; mark <= _maxRating; mark++) {
      final x = xOf(mark);
      final label = _layout('$mark', scaleStyle);
      label.paint(canvas, Offset(x - label.width / 2, 0));
      if (mark > 0) {
        _drawDashed(canvas, Offset(x, top), Offset(x, bottom), gridPaint);
      }
    }
    // The zero line is solid.
    canvas.drawLine(
      Offset(left, top),
      Offset(left, bottom),
      Paint()
        ..color = _axis
        ..strokeWidth = 1,
    );
  }

  /// A dashed horizontal or vertical line from [from] to [to].
  void _drawDashed(Canvas canvas, Offset from, Offset to, Paint paint) {
    final length = (to - from).distance;
    if (length == 0) return;
    final step = (to - from) / length;
    for (var start = 0.0; start < length; start += _dash * 2) {
      final end = (start + _dash).clamp(0, length).toDouble();
      canvas.drawLine(from + step * start, from + step * end, paint);
    }
  }

  TextPainter _layout(String text, TextStyle style) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

  @override
  bool shouldRepaint(_RankBarsPainter oldDelegate) =>
      oldDelegate.ratings != ratings ||
      oldDelegate.rowHeight != rowHeight ||
      oldDelegate.scaleHeight != scaleHeight ||
      oldDelegate.barHeight != barHeight ||
      oldDelegate.valueGap != valueGap ||
      oldDelegate.scaleStyle != scaleStyle ||
      oldDelegate.valueStyle != valueStyle;
}
