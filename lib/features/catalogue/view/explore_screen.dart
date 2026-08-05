import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/session/user_session.dart';
import '../../../shared/widgets/app_bottom_navigation_bar.dart';
import '../../authentication/model/app_user_model.dart';
import '../controller/catalogue_controller.dart';
import '../model/book_model.dart';
import '../widgets/catalogue_search_bar.dart';
import '../widgets/category_selector.dart';
import '../widgets/explore_category_section.dart';
import '../widgets/explore_top_section.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final CatalogueController _controller = CatalogueController();
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _genres = <String>[
    'Arts',
    'Biography',
    'History',
    'Literature',
    'Philosophy',
  ];

  AppUserModel? get _currentUser => UserSession.instance.currentUser;

  @override
  void initState() {
    super.initState();

    final AppUserModel? user = _currentUser;
    if (user != null) {
      _controller.loadExploreData(userId: user.userId, genre: 'Literature');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppUserModel? user = _currentUser;

    if (user == null) {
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
          currentIndex: 0,
          onTap: _handleBottomNavigation,
        ),
        body: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            if (_controller.isLoading && _controller.header == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_controller.errorMessage != null &&
                _controller.header == null) {
              return Center(
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _controller.errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            }

            final header = _controller.header;

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ExploreTopSection(
                    fullName: header?.fullName ?? user.fullName,
                    studentId: header?.studentId ?? user.studentId,
                    profileImagePath:
                        header?.profileImagePath ?? user.profileImagePath,
                    booksBorrowed: header?.booksBorrowed ?? 0,
                    booksSaved: header?.booksSaved ?? 0,
                    onNotificationTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.notifications);
                    },
                  ),
                  _CataloguePanel(
                    searchController: _searchController,
                    onSearchChanged: _controller.search,
                    selectedGenre: _controller.selectedGenre,
                    genres: _genres,
                    onGenreSelected: (String genre) {
                      _controller.changeGenre(genre, user.userId);
                    },
                    onMoreTapped: () => _showGenreDrawer(context),
                    groupedBooks: _controller.booksGroupedByCategory,
                  ),
                  const SizedBox(height: 104),
                ],
              ),
            );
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

    if (index == 0) {
      return;
    }

    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(routes[index], (route) => false);
  }

  void _showGenreDrawer(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        const List<String> moreGenres = <String>[
          'Architecture',
          'Fashion Design',
          'Fine Arts',
          'Memoir and Autobiography',
          'Historical Figures',
          'Leaders and Innovators',
          'Malaysian History',
          'Asian History',
          'World History',
          'Western Literature',
          'Southeast Asian Literature',
          'East Asian Literature',
          'Ethics',
          'Eastern Philosophy',
          'Western Philosophy',
        ];

        return SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.95,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD2D2D2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'More genres',
                    style: TextStyle(
                      fontFamily: 'Raleway',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF575B54),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: ListView.separated(
                      itemCount: moreGenres.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            moreGenres[index],
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF575B54),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CataloguePanel extends StatelessWidget {
  const _CataloguePanel({
    required this.searchController,
    required this.onSearchChanged,
    required this.selectedGenre,
    required this.genres,
    required this.onGenreSelected,
    required this.onMoreTapped,
    required this.groupedBooks,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final String selectedGenre;
  final List<String> genres;
  final ValueChanged<String> onGenreSelected;
  final VoidCallback onMoreTapped;
  final Map<String, List<BookModel>> groupedBooks;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.only(top: 49, bottom: 8),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(57)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CategorySelector(
                selectedGenre: selectedGenre,
                genres: genres,
                onGenreSelected: onGenreSelected,
                onMoreTapped: onMoreTapped,
              ),
              const SizedBox(height: 20),
              for (final MapEntry<String, List<BookModel>> entry
                  in groupedBooks.entries)
                ExploreCategorySection(category: entry.key, books: entry.value),
            ],
          ),
        ),
        Positioned(
          top: -24,
          left: 18,
          right: 18,
          child: CatalogueSearchBar(
            controller: searchController,
            onChanged: onSearchChanged,
          ),
        ),
      ],
    );
  }
}
