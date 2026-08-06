class AppAssets {
  AppAssets._();

  // ------------------------------------------------------------
  // Root directories
  // ------------------------------------------------------------

  static const String _images = 'assets/images';
  static const String _ui = '$_images/ui';
  static const String _icons = '$_ui/icons';

  static const String bookCoverDirectory = '$_images/book_covers/';
  static const String profileDirectory = '$_images/profiles/';
  static const String digitalResourceDirectory = 'assets/digital_resources/';

  // ------------------------------------------------------------
  // Branding
  // ------------------------------------------------------------

  static const String myBooksBookLogo =
      '$_images/branding/mybooks_book_logo.png';

  // ------------------------------------------------------------
  // Profile images
  // ------------------------------------------------------------

  static const String rayamMalikProfile = '$_images/profiles/rayam_malik.png';

  // ------------------------------------------------------------
  // Book covers
  // ------------------------------------------------------------

  static const String featuredBook = '$_images/book_covers/featured_book.png';

  // ------------------------------------------------------------
  // Backgrounds
  // ------------------------------------------------------------

  static const String loginBackground = '$_ui/backgrounds/login_background.png';

  static const String exploreHeaderBackground =
      '$_ui/backgrounds/explore_header_background.png';

  static const String qrScanGardenBackground =
      '$_ui/backgrounds/qrscan_garden.png';

  static const String qrScanKiteRunnerBackground =
      '$_ui/backgrounds/qrscan_kiterunner.png';

  // ------------------------------------------------------------
  // Common icons
  // ------------------------------------------------------------

  static const String arrowBack = '$_icons/common/arrow_back.svg';
  static const String arrowDownMore = '$_icons/common/arrow_down_more.svg';
  static const String arrowRightMore = '$_icons/common/arrow_right_more.svg';
  static const String close = '$_icons/common/close.svg';
  static const String star = '$_icons/common/star.svg';
  static const String starFull = '$_icons/common/star_full.svg';

  // Backward-compatible alias for older widgets.
  static const String starFilled = starFull;

  // ------------------------------------------------------------
  // Catalogue icons
  // ------------------------------------------------------------

  static const String booksBorrowed = '$_icons/catalogue/books_borrowed.svg';
  static const String booksSaved = '$_icons/catalogue/books_saved.svg';
  static const String exploreBookOfMonth =
      '$_icons/catalogue/explore_header_book_month.svg';
  static const String savedBook = '$_icons/catalogue/saved_books.svg';
  static const String savedBookFull = '$_icons/catalogue/saved_books_full.svg';
  static const String sortGrid = '$_icons/catalogue/sort_grid.svg';
  static const String sortList = '$_icons/catalogue/sort_list.svg';
  static const String search = '$_icons/catalogue/search.svg';
  static const String exploreHeaderBookMonth =
      '$_icons/catalogue/explore_header_book_month.svg';

  // ------------------------------------------------------------
  // Borrowing icons
  // ------------------------------------------------------------

  static const String flashlight = '$_icons/borrowing/flashlight.svg';
  static const String qrCrosshair = '$_icons/borrowing/qr_crosshair.svg';

  // ------------------------------------------------------------
  // Notification icons
  // ------------------------------------------------------------

  static const String notification = '$_icons/notifications/notification.svg';

  // ------------------------------------------------------------
  // My Library icons
  // ------------------------------------------------------------

  static const String activeFine = '$_icons/my_library/active_fine.svg';
  static const String activeFineWarning =
      '$_icons/my_library/active_fine_warning.svg';
  static const String borrowingHistory =
      '$_icons/my_library/borrowing_history.svg';
  static const String clockDue = '$_icons/my_library/clock_due.svg';
  static const String currentlyBorrowing =
      '$_icons/my_library/currently_borrowing.svg';

  // ------------------------------------------------------------
  // Bottom navigation
  // ------------------------------------------------------------

  // ------------------------------------------------------------
  // Bottom navigation
  // ------------------------------------------------------------

  static const String navExplore = '$_icons/bottom_navigation/explore_icon.svg';

  static const String navExploreFull =
      '$_icons/bottom_navigation/explore_icon_full.svg';

  static const String navSaved = '$_icons/bottom_navigation/saved_icon.svg';

  static const String navSavedFull =
      '$_icons/bottom_navigation/saved_icon_full.svg';

  static const String navQr = '$_icons/bottom_navigation/qr_icon.png';

  static const String navMyLibrary =
      '$_icons/bottom_navigation/mylibrary_icon.svg';

  static const String navMyLibraryFull =
      '$_icons/bottom_navigation/mylibrary_icon_full.svg';

  static const String navProfile = '$_icons/bottom_navigation/profile_icon.svg';
}
