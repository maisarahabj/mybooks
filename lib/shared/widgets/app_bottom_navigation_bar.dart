import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_assets.dart';

class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const Color _activeColor = Color(0xFF666C62);
  static const Color _inactiveColor = Color(0xFF916F65);

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.paddingOf(context).bottom;

    return SizedBox(
      height: 82 + bottomInset,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 66 + bottomInset,
              padding: EdgeInsets.fromLTRB(22, 8, 22, bottomInset + 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(29),
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 14,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _NavigationIconButton(
                    inactiveIconPath: AppAssets.navExplore,
                    activeIconPath: AppAssets.navExploreFull,
                    isActive: currentIndex == 0,
                    semanticLabel: 'Explore',
                    onTap: () => onTap(0),
                  ),
                  _NavigationIconButton(
                    inactiveIconPath: AppAssets.navSaved,
                    activeIconPath: AppAssets.navSavedFull,
                    isActive: currentIndex == 1,
                    semanticLabel: 'Saved Books',
                    onTap: () => onTap(1),
                  ),
                  const SizedBox(width: 86),
                  _NavigationIconButton(
                    inactiveIconPath: AppAssets.navMyLibrary,
                    activeIconPath: AppAssets.navMyLibraryFull,
                    isActive: currentIndex == 3,
                    semanticLabel: 'My Library',
                    onTap: () => onTap(3),
                  ),
                  _FallbackNavigationIconButton(
                    iconPath: AppAssets.navProfile,
                    isActive: currentIndex == 4,
                    semanticLabel: 'Profile',
                    onTap: () => onTap(4),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Semantics(
                button: true,
                selected: currentIndex == 2,
                label: 'Scan book QR code',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => onTap(2),
                    borderRadius: BorderRadius.circular(23),
                    child: Ink(
                      width: 88,
                      height: 66,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFA500),
                        borderRadius: BorderRadius.circular(23),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.16),
                            blurRadius: 9,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Image.asset(
                          AppAssets.navQr,
                          width: 40,
                          height: 40,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationIconButton extends StatelessWidget {
  const _NavigationIconButton({
    required this.inactiveIconPath,
    required this.activeIconPath,
    required this.isActive,
    required this.semanticLabel,
    required this.onTap,
  });

  final String inactiveIconPath;
  final String activeIconPath;
  final bool isActive;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isActive,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            width: 46,
            height: 46,
            child: Center(
              child: SvgPicture.asset(
                isActive ? activeIconPath : inactiveIconPath,
                width: 27,
                height: 27,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Temporary fallback until filled My Library and Profile SVGs are exported.
class _FallbackNavigationIconButton extends StatelessWidget {
  const _FallbackNavigationIconButton({
    required this.iconPath,
    required this.isActive,
    required this.semanticLabel,
    required this.onTap,
  });

  final String iconPath;
  final bool isActive;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = isActive
        ? AppBottomNavigationBar._activeColor
        : AppBottomNavigationBar._inactiveColor;

    return Semantics(
      button: true,
      selected: isActive,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            width: 46,
            height: 46,
            child: Center(
              child: SvgPicture.asset(
                iconPath,
                width: 27,
                height: 27,
                colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
