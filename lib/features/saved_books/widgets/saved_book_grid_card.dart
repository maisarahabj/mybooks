import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../shared/widgets/book_cover_widget.dart';
import '../../catalogue/model/book_model.dart';

class SavedBookGridCard extends StatelessWidget {
  const SavedBookGridCard({
    required this.book,
    required this.isUpdating,
    required this.onOpen,
    required this.onRemove,
    super.key,
  });

  final BookModel book;
  final bool isUpdating;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isUpdating ? 0.55 : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: InkWell(
              onTap: isUpdating ? null : onOpen,
              borderRadius: BorderRadius.circular(8),
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  return BookCoverWidget(
                    title: book.title,
                    author: book.author,
                    coverImagePath: book.coverImagePath,
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 7),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: InkWell(
                  onTap: isUpdating ? null : onOpen,
                  child: Text(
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
                ),
              ),
              const SizedBox(width: 5),
              Semantics(
                button: true,
                label: 'Remove ${book.title} from Saved Books',
                child: InkWell(
                  onTap: isUpdating ? null : onRemove,
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 1, 2, 5),
                    child: isUpdating
                        ? const SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : SvgPicture.asset(
                            AppAssets.savedBookFull,
                            width: 17,
                            height: 21,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
