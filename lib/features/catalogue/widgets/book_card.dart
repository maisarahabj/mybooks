import 'package:flutter/material.dart';

import '../../../shared/widgets/book_cover_widget.dart';
import '../model/book_model.dart';

class BookCard extends StatelessWidget {
  const BookCard({
    required this.book,
    required this.onTap,
    this.onBookmarkPressed,
    this.coverWidth = 120,
    this.coverHeight = 180,
    super.key,
  });

  final BookModel book;
  final VoidCallback onTap;
  final VoidCallback? onBookmarkPressed;
  final double coverWidth;
  final double coverHeight;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: coverWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                BookCoverWidget(
                  title: book.title,
                  author: book.author,
                  coverImagePath: book.coverImagePath,
                  width: coverWidth,
                  height: coverHeight,
                ),
                if (onBookmarkPressed != null)
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.90),
                      shape: const CircleBorder(),
                      child: IconButton(
                        onPressed: onBookmarkPressed,
                        icon: const Icon(Icons.bookmark_border_rounded),
                        iconSize: 20,
                        tooltip: 'Save book',
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 3),
            Text(
              book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
