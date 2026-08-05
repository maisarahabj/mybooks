import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';

class CategorySelector extends StatelessWidget {
  const CategorySelector({
    required this.selectedGenre,
    required this.genres,
    required this.onGenreSelected,
    required this.onMoreTapped,
    super.key,
  });

  final String selectedGenre;
  final List<String> genres;
  final ValueChanged<String> onGenreSelected;
  final VoidCallback onMoreTapped;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 14, 0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: genres.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  final String genre = genres[index];
                  final bool isActive = genre == selectedGenre;

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onGenreSelected(genre),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.only(bottom: 5),
                      decoration: BoxDecoration(
                        border: isActive
                            ? const Border(
                                bottom: BorderSide(
                                  color: Color(0xFFBF934C),
                                  width: 2.2,
                                ),
                              )
                            : null,
                      ),
                      child: Text(
                        genre,
                        style: TextStyle(
                          fontFamily: 'RobotoCondensed',
                          fontSize: 16,
                          fontWeight: isActive
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isActive
                              ? const Color(0xFFBF934C)
                              : const Color(0xFF666C62),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: onMoreTapped,
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: 30,
              height: 34,
              child: Center(
                child: SvgPicture.asset(
                  AppAssets.arrowRightMore,
                  width: 18,
                  height: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
