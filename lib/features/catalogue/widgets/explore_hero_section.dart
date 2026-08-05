import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';

class ExploreHeroSection extends StatelessWidget {
  const ExploreHeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 176,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(AppAssets.exploreHeaderBackground),
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: <Color>[Color(0xFFFFF3E0), Color(0xB3FFF3E0)],
              ),
            ),
          ),
          Positioned(
            top: 17,
            left: 24,
            right: 112,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Explore',
                  style: TextStyle(
                    fontFamily: 'Raleway',
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFF6600),
                    height: 1,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Access millions of physical books,\n'
                  'e-books and audiobooks.',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF7A0002),
                    height: 1.12,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Flexible(
                      child: Text(
                        'Book pick of the month',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Raleway',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFB4603D),
                          decoration: TextDecoration.underline,
                          decorationColor: Color(0xFFB4603D),
                          height: 1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    SvgPicture.asset(
                      AppAssets.exploreHeaderBookMonth,
                      width: 24,
                      height: 24,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            top: 9,
            right: 18,
            bottom: 9,
            child: Image.asset(
              AppAssets.featuredBook,
              width: 87,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
