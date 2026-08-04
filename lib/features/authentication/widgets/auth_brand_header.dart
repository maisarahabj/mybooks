import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({
    this.compact = false,
    super.key,
  });

  final bool compact;

  static const List<Shadow> _whiteTextShadow = <Shadow>[
    Shadow(
      color: Color(0x4DFFFFFF), // White at 30% opacity.
      blurRadius: 5,
      offset: Offset(0, 2),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final titleSize = compact ? 38.0 : 50.0;
    final subtitleSize = compact ? 17.0 : 23.0;
    final logoSize = compact ? 72.0 : 96.0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        SizedBox(
          width: logoSize,
          height: logoSize,
          child: Image.asset(
            AppAssets.myBooksBookLogo,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: 2),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontFamily: 'Raleway',
                      fontSize: titleSize,
                      fontWeight: FontWeight.w800,
                      height: 0.95,
                      shadows: _whiteTextShadow,
                    ),
                    children: const <InlineSpan>[
                      TextSpan(
                        text: 'My',
                        style: TextStyle(color: Color(0xFF575B54)),
                      ),
                      TextSpan(
                        text: 'Books',
                        style: TextStyle(color: Color(0xFFFF6600)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 5),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: subtitleSize,
                      fontStyle: FontStyle.italic,
                      height: 1,
                      shadows: _whiteTextShadow,
                    ),
                    children: const <InlineSpan>[
                      TextSpan(
                        text: 'A ',
                        style: TextStyle(
                          color: Color(0xFF575B54),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: 'UNIMY',
                        style: TextStyle(
                          color: Color(0xFFFF6600),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: ' Library App',
                        style: TextStyle(
                          color: Color(0xFF575B54),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
