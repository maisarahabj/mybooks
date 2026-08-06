import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';

class MyLibrarySection extends StatelessWidget {
  const MyLibrarySection({
    required this.iconPath,
    required this.title,
    required this.isExpanded,
    required this.onToggle,
    required this.child,
    this.description,
    this.warningIconPath,
    this.trailingText,
    super.key,
  });

  final String iconPath;
  final String title;
  final bool isExpanded;
  final VoidCallback onToggle;
  final Widget child;
  final String? description;
  final String? warningIconPath;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onToggle,
            child: Container(
              constraints: const BoxConstraints(minHeight: 58),
              padding: const EdgeInsets.symmetric(
                horizontal: 17,
                vertical: 11,
              ),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFFE2D8CF)),
                  bottom: BorderSide(color: Color(0xFFE2D8CF)),
                ),
              ),
              child: Row(
                children: <Widget>[
                  SvgPicture.asset(
                    iconPath,
                    width: 24,
                    height: 24,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Raleway',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFF6000),
                    ),
                  ),
                  if (warningIconPath != null) ...<Widget>[
                    const SizedBox(width: 9),
                    SvgPicture.asset(
                      warningIconPath!,
                      width: 20,
                      height: 20,
                    ),
                  ],
                  if (description != null) ...<Widget>[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        description!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'RobotoCondensed',
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFFB1B1B1),
                        ),
                      ),
                    ),
                  ] else
                    const Spacer(),
                  if (trailingText != null) ...<Widget>[
                    Text(
                      trailingText!,
                      style: const TextStyle(
                        fontFamily: 'Raleway',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF6D644C),
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    const SizedBox(width: 14),
                  ],
                  AnimatedRotation(
                    turns: isExpanded ? 0.25 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: SvgPicture.asset(
                      AppAssets.arrowRightMore,
                      width: 9,
                      height: 12,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFFD99B78),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: child,
          crossFadeState: isExpanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 220),
          sizeCurve: Curves.easeOut,
        ),
      ],
    );
  }
}
