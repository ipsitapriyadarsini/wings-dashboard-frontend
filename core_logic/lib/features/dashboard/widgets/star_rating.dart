import 'package:core_flutter/core/ds_widgets/images/hb_images.dart';
import 'package:flutter/material.dart';

/// A row of five stars, filled up to the rounded [rating].
class StarRating extends StatelessWidget {
  final double rating;
  final double size;

  /// Space between two stars.
  final double spacing;

  const StarRating({
    super.key,
    required this.rating,
    required this.size,
    required this.spacing,
  });

  static const int _starCount = 5;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < _starCount; i++) ...[
          if (i > 0) SizedBox(width: spacing),
          HBImages.getLocalSVGImage(
            i < rating.round()
                ? HBImages.ratingStarFilled
                : HBImages.ratingStarEmpty,
            context,
            width: size,
            height: size,
          ),
        ],
      ],
    );
  }
}
