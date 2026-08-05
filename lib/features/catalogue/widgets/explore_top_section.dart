import 'package:flutter/material.dart';

import 'explore_header.dart';
import 'explore_hero_section.dart';

class ExploreTopSection extends StatelessWidget {
  const ExploreTopSection({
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
    final double statusBarHeight = MediaQuery.paddingOf(context).top;
    final double headerHeight = statusBarHeight + 122;

    // Previously 44.
    //
    // A smaller overlap moves the entire hero downward while still
    // allowing its background to appear behind the header's curved corner.
    const double overlap = 12;

    const double heroHeight = 176;

    return SizedBox(
      height: headerHeight + heroHeight - overlap,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: headerHeight - overlap,
            left: 0,
            right: 0,
            height: heroHeight,
            child: const ExploreHeroSection(),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ExploreHeader(
              fullName: fullName,
              studentId: studentId,
              profileImagePath: profileImagePath,
              booksBorrowed: booksBorrowed,
              booksSaved: booksSaved,
              onNotificationTap: onNotificationTap,
            ),
          ),
        ],
      ),
    );
  }
}
