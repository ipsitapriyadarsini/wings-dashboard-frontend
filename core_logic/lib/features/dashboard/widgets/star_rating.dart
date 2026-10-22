import 'package:core_flutter/core/res/colors/hb_colors.dart';
import 'package:flutter/material.dart';

/// A row of five stars, filled up to the rounded [rating].
class StarRating extends StatelessWidget {
  final double rating;
  final double size;

  const StarRating({super.key, required this.rating, required this.size});

  static const int _starCount = 5;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < _starCount; i++)
          Icon(
            Icons.star_rounded,
            size: size,
            color:
                i < rating.round() ? HBColors.yellowPrimary : HBColors.grayHigh,
          ),
      ],
    );
  }
}
