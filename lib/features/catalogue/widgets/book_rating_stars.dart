import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';

/// Converts BOOK.average_rating into five SVG stars.
///
/// Example: 4.0 displays star_full.svg four times, followed by star.svg once.
class BookRatingStars extends StatelessWidget {
  const BookRatingStars({required this.rating, this.starSize = 18, super.key});

  final double rating;
  final double starSize;

  @override
  Widget build(BuildContext context) {
    final double safeRating = rating.clamp(0, 5).toDouble();
    final int fullStarCount = safeRating.round();

    return Semantics(
      label: '${safeRating.toStringAsFixed(1)} out of 5 stars',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int index = 0; index < 5; index++)
            Padding(
              padding: EdgeInsets.only(right: index == 4 ? 0 : 3),
              child: SvgPicture.asset(
                index < fullStarCount ? AppAssets.starFull : AppAssets.star,
                width: starSize,
                height: starSize,
              ),
            ),
        ],
      ),
    );
  }
}
