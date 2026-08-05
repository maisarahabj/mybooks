import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';

class SavedBooksHeader extends StatelessWidget {
  const SavedBooksHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 205,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(AppAssets.exploreHeaderBackground),
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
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

          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(27, 24, 22, 18),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Saved Books',
                    style: TextStyle(
                      fontFamily: 'Raleway',
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFF6600),
                      height: 1,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'View all your bookmarked physical\n'
                    'books and e-books.',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF7A0002),
                      height: 1.08,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
