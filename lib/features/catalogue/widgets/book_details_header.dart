import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../model/book_model.dart';
import 'book_search_field.dart';

/// Top section of the Book Details page.
///
/// The genre selector intentionally does not belong here. Book Details only
/// needs the Explore-pattern background, the back action, and catalogue search.
class BookDetailsHeader extends StatelessWidget {
  const BookDetailsHeader({
    required this.searchController,
    required this.searchFocusNode,
    required this.searchResults,
    required this.isSearching,
    required this.onSearchChanged,
    required this.onSearchDismissed,
    required this.onBookSelected,
    required this.onBack,
    super.key,
  });

  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final List<BookModel> searchResults;
  final bool isSearching;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchDismissed;
  final ValueChanged<BookModel> onBookSelected;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.paddingOf(context).top;

    return SizedBox(
      height: topInset + 110,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(AppAssets.exploreHeaderBackground),
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: <Color>[Color(0xFFFFF3E0), Color(0xB3FFF3E0)],
                ),
              ),
            ),
          ),
          Positioned(
            top: topInset + 9,
            left: 8,
            right: 18,
            child: Row(
              children: <Widget>[
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onBack,
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      width: 38,
                      height: 48,
                      child: Center(
                        child: SvgPicture.asset(
                          AppAssets.arrowBack,
                          width: 29,
                          height: 27,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: BookSearchField(
                    controller: searchController,
                    focusNode: searchFocusNode,
                    results: searchResults,
                    isSearching: isSearching,
                    onChanged: onSearchChanged,
                    onBookSelected: onBookSelected,
                    onDismissed: onSearchDismissed,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
