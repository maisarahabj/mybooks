import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/session/user_session.dart';
import '../../../shared/widgets/app_bottom_navigation_bar.dart';
import '../../authentication/model/app_user_model.dart';
import '../../catalogue/widgets/catalogue_search_bar.dart';
import '../controller/saved_books_controller.dart';
import '../model/saved_book_model.dart';
import '../widgets/saved_book_grid_card.dart';
import '../widgets/saved_books_header.dart';

class SavedBooksScreen extends StatefulWidget {
  const SavedBooksScreen({super.key});

  @override
  State<SavedBooksScreen> createState() => _SavedBooksScreenState();
}

class _SavedBooksScreenState extends State<SavedBooksScreen> {
  final TextEditingController _searchController = TextEditingController();

  SavedBooksController? _controller;

  @override
  void initState() {
    super.initState();

    final AppUserModel? user = UserSession.instance.currentUser;
    if (user != null) {
      _controller = SavedBooksController(userId: user.userId)..loadSavedBooks();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SavedBooksController? controller = _controller;

    if (controller == null) {
      return const Scaffold(
        body: SafeArea(child: Center(child: Text('No signed-in user found.'))),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        extendBody: true,
        backgroundColor: const Color(0xFFFFF3E0),
        bottomNavigationBar: AppBottomNavigationBar(
          currentIndex: 1,
          onTap: _handleBottomNavigation,
        ),
        body: AnimatedBuilder(
          animation: controller,
          builder: (BuildContext context, Widget? child) {
            return RefreshIndicator(
              onRefresh: controller.loadSavedBooks,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SavedBooksHeader(),
                    _SavedBooksPanel(
                      controller: controller,
                      searchController: _searchController,
                      onOpenBook: (SavedBookModel item) {
                        Navigator.of(context).pushNamed(
                          AppRoutes.bookDetails,
                          arguments: item.book,
                        );
                      },
                      onRemoveBook: _removeSavedBook,
                    ),
                    const SizedBox(height: 104),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _removeSavedBook(SavedBookModel item) async {
    final SavedBooksController? controller = _controller;
    if (controller == null) {
      return;
    }

    final SavedBookModel? removed = await controller.removeSavedBook(
      item.bookId,
    );

    if (!mounted) {
      return;
    }

    if (removed == null) {
      final String message =
          controller.actionErrorMessage ?? 'The book could not be removed.';

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${removed.book.title} removed from Saved Books.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              controller.restoreSavedBook(removed);
            },
          ),
        ),
      );
  }

  void _handleBottomNavigation(int index) {
    const List<String> routes = <String>[
      AppRoutes.explore,
      AppRoutes.savedBooks,
      AppRoutes.qrScanner,
      AppRoutes.myLibrary,
      AppRoutes.profile,
    ];

    if (index == 1) {
      return;
    }

    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(routes[index], (Route<dynamic> route) => false);
  }
}

class _SavedBooksPanel extends StatelessWidget {
  const _SavedBooksPanel({
    required this.controller,
    required this.searchController,
    required this.onOpenBook,
    required this.onRemoveBook,
  });

  final SavedBooksController controller;
  final TextEditingController searchController;
  final ValueChanged<SavedBookModel> onOpenBook;
  final ValueChanged<SavedBookModel> onRemoveBook;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          width: double.infinity,
          constraints: BoxConstraints(
            minHeight: MediaQuery.sizeOf(context).height * 0.70,
          ),
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 30),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(48)),
          ),
          child: _buildContent(context),
        ),
        Positioned(
          top: -24,
          left: 15,
          right: 15,
          child: CatalogueSearchBar(
            controller: searchController,
            onChanged: controller.search,
            hintText: 'Search saved titles, authors, ISBN...',
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    if (controller.isLoading && controller.savedBooks.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 80),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (controller.errorMessage != null && controller.savedBooks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 58),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              controller.errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Roboto',
                fontSize: 15,
                color: Color(0xFF666C62),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: controller.loadSavedBooks,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    if (controller.savedBooks.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 70),
        child: Center(
          child: Text(
            'No saved books found.',
            style: TextStyle(
              fontFamily: 'Raleway',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFF666C62),
            ),
          ),
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: controller.savedBooks.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 14,
        mainAxisSpacing: 28,
        mainAxisExtent: 235,
      ),
      itemBuilder: (BuildContext context, int index) {
        final SavedBookModel item = controller.savedBooks[index];

        return SavedBookGridCard(
          key: ValueKey<String>(item.bookId),
          book: item.book,
          isUpdating: controller.isUpdating(item.bookId),
          onOpen: () => onOpenBook(item),
          onRemove: () => onRemoveBook(item),
        );
      },
    );
  }
}
