import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';

class MyLibraryHeader extends StatelessWidget {
  const MyLibraryHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 224,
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
                colors: <Color>[
                  Color(0xFFFFF3E0),
                  Color(0xA6FFF3E0),
                ],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 24, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const <Widget>[
                  Text(
                    'My Library',
                    style: TextStyle(
                      fontFamily: 'Raleway',
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFF6600),
                      height: 1,
                    ),
                  ),
                  SizedBox(height: 9),
                  Text(
                    'Track active loans, borrowing\n'
                    'history and account status.',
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
