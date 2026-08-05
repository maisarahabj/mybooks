import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../shared/widgets/book_cover_widget.dart';
import '../model/book_details_model.dart';
import 'book_information_table.dart';
import 'book_rating_stars.dart';
import 'ebook_availability_badge.dart';

/// The single elevated white container used by the Book Details page.
class BookDetailsContentCard extends StatelessWidget {
  const BookDetailsContentCard({
    required this.details,
    required this.onBorrow,
    required this.onSave,
    required this.isUpdatingSaved,
    super.key,
  });

  final BookDetailsModel details;
  final VoidCallback onBorrow;
  final VoidCallback onSave;
  final bool isUpdatingSaved;

  @override
  Widget build(BuildContext context) {
    final book = details.book;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 34),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(48)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            book.title,
            style: const TextStyle(
              fontFamily: 'Raleway',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF65583B),
              decoration: TextDecoration.underline,
              decorationColor: Color(0xFF65583B),
              height: 1.15,
            ),
          ),
          const SizedBox(height: 5),
          Wrap(
            spacing: 10,
            runSpacing: 7,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                'by ${book.author}',
                style: const TextStyle(
                  fontFamily: 'Raleway',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFB1B1B1),
                  height: 1.1,
                ),
              ),
              if (details.hasEbook) const EbookAvailabilityBadge(),
            ],
          ),
          const SizedBox(height: 8),
          BookRatingStars(rating: book.averageRating, starSize: 19),
          const SizedBox(height: 28),
          Center(
            child: BookCoverWidget(
              title: book.title,
              author: book.author,
              coverImagePath: book.coverImagePath,
              width: 176,
              height: 264,
            ),
          ),
          const SizedBox(height: 31),
          BookInformationTable(details: details),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  SizedBox(
                    width: 152,
                    height: 40,
                    child: ElevatedButton(
                      onPressed: details.availableCopies > 0 ? onBorrow : null,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: const Color(0xFFFFAD2F),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0xFFD5D5D5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                      child: const Text(
                        'Borrow',
                        style: TextStyle(
                          fontFamily: 'Raleway',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'How do I borrow a book?',
                    style: TextStyle(
                      fontFamily: 'RobotoCondensed',
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF65583B),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: details.isSaved
                    ? 'Remove from saved books'
                    : 'Save book',
                onPressed: isUpdatingSaved ? null : onSave,
                icon: isUpdatingSaved
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : SvgPicture.asset(
                        details.isSaved
                            ? AppAssets.savedBookFull
                            : AppAssets.savedBook,
                        width: 27,
                        height: 27,
                        colorFilter: details.isSaved
                            ? null
                            : const ColorFilter.mode(
                                Color(0xFF916F65),
                                BlendMode.srcIn,
                              ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 27),
          const Text(
            'DESCRIPTION',
            style: TextStyle(
              fontFamily: 'Raleway',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF92471A),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            book.description,
            style: const TextStyle(
              fontFamily: 'RobotoCondensed',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF777777),
              height: 1.32,
            ),
          ),
        ],
      ),
    );
  }
}
