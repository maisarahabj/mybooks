import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';

class ExploreHeader extends StatelessWidget {
  const ExploreHeader({
    required this.fullName,
    required this.studentId,
    required this.booksBorrowed,
    required this.booksSaved,
    required this.onNotificationTap,
    this.profileImagePath,
    super.key,
  });

  final String fullName;
  final String studentId;
  final String? profileImagePath;
  final int booksBorrowed;
  final int booksSaved;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFF3E3DE), Color(0xFFFFFFFF)],
        ),
        borderRadius: BorderRadius.only(bottomRight: Radius.circular(73)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 18, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Image.asset(
                profileImagePath ?? AppAssets.rayamMalikProfile,
                width: 58,
                height: 61,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Image.asset(
                  AppAssets.rayamMalikProfile,
                  width: 58,
                  height: 61,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    RichText(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        children: <InlineSpan>[
                          const TextSpan(
                            text: 'Hello, ',
                            style: TextStyle(
                              fontFamily: 'Raleway',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF666C62),
                            ),
                          ),
                          TextSpan(
                            text: '$fullName!',
                            style: const TextStyle(
                              fontFamily: 'Raleway',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFC97C00),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    RichText(
                      text: TextSpan(
                        children: <InlineSpan>[
                          const TextSpan(
                            text: 'ID: ',
                            style: TextStyle(
                              fontFamily: 'RobotoCondensed',
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF733712),
                            ),
                          ),
                          TextSpan(
                            text: studentId,
                            style: const TextStyle(
                              fontFamily: 'RobotoCondensed',
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              fontStyle: FontStyle.normal,
                              color: Color(0xFFCDA68F),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 7),
                    _HeaderStat(
                      iconPath: AppAssets.booksBorrowed,
                      label: '$booksBorrowed Books borrowed',
                    ),
                    const SizedBox(height: 5),
                    _HeaderStat(
                      iconPath: AppAssets.booksSaved,
                      label: '$booksSaved Books saved',
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 2),
              IconButton(
                onPressed: onNotificationTap,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 38,
                  height: 38,
                ),
                splashRadius: 21,
                icon: SvgPicture.asset(
                  AppAssets.notification,
                  width: 25,
                  height: 25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({required this.iconPath, required this.label});

  final String iconPath;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SvgPicture.asset(iconPath, width: 16, height: 16),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Raleway',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF95A1A8),
              height: 1,
            ),
          ),
        ),
      ],
    );
  }
}
