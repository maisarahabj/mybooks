import 'package:flutter/material.dart';

import '../../../shared/widgets/book_cover_widget.dart';
import '../model/book_model.dart';

class BookCard extends StatelessWidget {
  const BookCard({
    required this.book,
    required this.onTap,
    this.coverWidth = 116,
    this.coverHeight = 174,
    super.key,
  });

  final BookModel book;
  final VoidCallback onTap;
  final double coverWidth;
  final double coverHeight;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        width: coverWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            BookCoverWidget(
              title: book.title,
              author: book.author,
              coverImagePath: book.coverImagePath,
              width: coverWidth,
              height: coverHeight,
            ),
            const SizedBox(height: 7),
            Text(
              book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Raleway',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF5B493D),
                decoration: TextDecoration.underline,
                decorationColor: Color(0xFF5B493D),
                height: 1.12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
