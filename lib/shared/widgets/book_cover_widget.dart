import 'package:flutter/material.dart';

class BookCoverWidget extends StatelessWidget {
  const BookCoverWidget({
    required this.title,
    required this.author,
    this.coverImagePath,
    this.width = 120,
    this.height = 180,
    super.key,
  });

  final String title;
  final String author;
  final String? coverImagePath;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final String? path = _normalisePath(coverImagePath);

    if (path == null) {
      return _buildDynamicPlaceholder(context);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,

        // This runs when MySQL contains a path,
        // but the actual asset file does not exist.
        errorBuilder:
            (BuildContext context, Object error, StackTrace? stackTrace) {
              return _buildDynamicPlaceholder(context);
            },
      ),
    );
  }

  String? _normalisePath(String? path) {
    if (path == null) {
      return null;
    }

    final String trimmedPath = path.trim();

    if (trimmedPath.isEmpty) {
      return null;
    }

    return trimmedPath;
  }

  Widget _buildDynamicPlaceholder(BuildContext context) {
    final double titleFontSize = (width * 0.105).clamp(11.0, 20.0);

    final double authorFontSize = (width * 0.075).clamp(9.0, 15.0);

    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(width * 0.10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFC89A60)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF8EC), Color(0xFFE9D2B1)],
        ),
      ),
      child: Column(
        children: [
          Text(
            'MyBooks',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: authorFontSize,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFE86716),
            ),
          ),
          const Spacer(),
          Icon(
            Icons.auto_stories_rounded,
            size: width * 0.25,
            color: const Color(0xFF7A5435),
          ),
          SizedBox(height: height * 0.05),
          Text(
            title,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: titleFontSize,
              height: 1.15,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF3E2A1C),
            ),
          ),
          SizedBox(height: height * 0.035),
          Text(
            author,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: authorFontSize,
              height: 1.15,
              color: const Color(0xFF6C5544),
            ),
          ),
          const Spacer(),
          Container(
            width: width * 0.45,
            height: 2,
            decoration: BoxDecoration(
              color: const Color(0xFFC18445),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ],
      ),
    );
  }
}
