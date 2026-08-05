import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/session/user_session.dart';
import '../../../shared/widgets/app_bottom_navigation_bar.dart';
import '../../loans/view/already_borrowed_dialog.dart';
import '../../loans/view/borrow_confirmation_dialog.dart';
import '../controller/book_details_controller.dart';
import '../model/book_model.dart';
import '../widgets/book_details_content_card.dart';
import '../widgets/book_details_header.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({required this.book, super.key});

  final BookModel book;

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  late final BookDetailsController _controller;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    _controller = BookDetailsController(
      initialBook: widget.book,
      userId: UserSession.instance.currentUser?.userId,
    );
    _controller.loadDetails();
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        extendBody: true,
        backgroundColor: const Color(0xFFFFFBF7),
        bottomNavigationBar: AppBottomNavigationBar(
          currentIndex: 0,
          onTap: _handleBottomNavigation,
        ),
        body: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final details = _controller.details;

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                children: <Widget>[
                  BookDetailsHeader(
                    searchController: _searchController,
                    searchFocusNode: _searchFocusNode,
                    searchResults: _controller.searchResults,
                    isSearching: _controller.isSearching,
                    onSearchChanged: _controller.search,
                    onSearchDismissed: _controller.dismissSearchResults,
                    onBookSelected: _openSearchResult,
                    onBack: _goBack,
                  ),
                  if (_controller.isLoading)
                    const LinearProgressIndicator(
                      minHeight: 2,
                      color: Color(0xFFFFA500),
                    ),
                  if (_controller.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: Text(
                        _controller.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 13,
                          color: Color(0xFF92471A),
                        ),
                      ),
                    ),
                  Transform.translate(
                    offset: const Offset(0, -20),
                    child: BookDetailsContentCard(
                      details: details,
                      isUpdatingSaved: _controller.isUpdatingSaved,
                      onBorrow: _handleBorrowTap,
                      onSave: _toggleSaved,
                    ),
                  ),
                  const SizedBox(height: 92),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _toggleSaved() async {
    _searchFocusNode.unfocus();

    final bool wasSaved = _controller.details.isSaved;
    final bool succeeded = await _controller.toggleSaved();

    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            succeeded
                ? wasSaved
                      ? 'Removed from Saved Books.'
                      : 'Added to Saved Books.'
                : _controller.saveErrorMessage ??
                      'Could not update Saved Books.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _handleBorrowTap() async {
    _searchFocusNode.unfocus();

    final details = _controller.details;
    final activeLoan = details.activeLoan;

    if (activeLoan != null) {
      final bool? openLibrary = await showDialog<bool>(
        context: context,
        barrierDismissible: true,
        barrierColor: Colors.black.withValues(alpha: 0.58),
        builder: (_) {
          return AlreadyBorrowedDialog(details: details, loan: activeLoan);
        },
      );

      if (openLibrary == true && mounted) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.myLibrary, (route) => false);
      }
      return;
    }

    await _showBorrowConfirmation();
  }

  Future<void> _showBorrowConfirmation() async {
    final details = _controller.details;
    final DateTime borrowedDate = DateTime.now();
    final DateTime dueDate = borrowedDate.add(const Duration(days: 14));

    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.58),
      builder: (_) {
        return BorrowConfirmationDialog(
          details: details,
          borrowedDate: borrowedDate,
          dueDate: dueDate,
        );
      },
    );

    if (confirmed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Borrowing confirmed. The due date is ${_formatDate(dueDate)}.',
          ),
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _goBack() async {
    _searchFocusNode.unfocus();

    final bool didPop = await Navigator.of(context).maybePop();
    if (!didPop && mounted) {
      _openExplore();
    }
  }

  void _openSearchResult(BookModel book) {
    _searchFocusNode.unfocus();
    _controller.dismissSearchResults();

    Navigator.of(
      context,
    ).pushReplacementNamed(AppRoutes.bookDetails, arguments: book);
  }

  void _openExplore() {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.explore, (route) => false);
  }

  void _handleBottomNavigation(int index) {
    const List<String> routes = <String>[
      AppRoutes.explore,
      AppRoutes.savedBooks,
      AppRoutes.qrScanner,
      AppRoutes.myLibrary,
      AppRoutes.profile,
    ];

    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(routes[index], (route) => false);
  }
}
