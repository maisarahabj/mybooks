import 'dart:ui';

import 'package:flutter/material.dart';

class AuthGlassPanel extends StatelessWidget {
  const AuthGlassPanel({
    required this.child,
    required this.height,
    this.borderRadius = 57,
    super.key,
  });

  final Widget child;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(borderRadius),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 13, sigmaY: 13),
        child: Container(
          width: double.infinity,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(borderRadius),
            ),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Color(0xE0FFFFFF), // #FFFFFF at approximately 88% opacity.
                Color(0xFFD8C6C1), // #D8C6C1 at 100% opacity.
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.58),
              width: 1,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.13),
                blurRadius: 24,
                offset: const Offset(0, -7),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
