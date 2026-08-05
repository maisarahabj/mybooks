import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../model/book_model.dart';
import 'book_card.dart';

class ExploreCategorySection extends StatelessWidget {
  const ExploreCategorySection({
    required this.category,
    required this.books,
    super.key,
  });

  final String category;
  final List<BookModel> books;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  category,
                  style: const TextStyle(
                    fontFamily: 'Raleway',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF575B54),
                  ),
                ),
              ),
              SvgPicture.asset(AppAssets.arrowRightMore, width: 17, height: 17),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 226,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            scrollDirection: Axis.horizontal,
            itemCount: books.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final BookModel book = books[index];

              return BookCard(
                book: book,
                onTap: () {
                  Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.bookDetails, arguments: book);
                },
              );
            },
          ),
        ),
        const SizedBox(height: 27),
      ],
    );
  }
}
