import 'package:flutter/material.dart';

import '../../features/auth/view/login_screen.dart';
import '../../features/auth/view/sign_up_screen.dart';
import '../../features/borrowing/view/qr_scanner_screen.dart';
import '../../features/catalogue/view/book_details_screen.dart';
import '../../features/catalogue/view/explore_screen.dart';
import '../../features/my_library/view/my_library_screen.dart';
import '../../features/notifications/view/notifications_screen.dart';
import '../../features/profile/view/profile_screen.dart';
import '../../features/saved_books/view/saved_books_screen.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget screen = switch (settings.name) {
      AppRoutes.login => const LoginScreen(),
      AppRoutes.signUp => const SignUpScreen(),
      AppRoutes.explore => const ExploreScreen(),
      AppRoutes.bookDetails => const BookDetailsScreen(),
      AppRoutes.savedBooks => const SavedBooksScreen(),
      AppRoutes.qrScanner => const QrScannerScreen(),
      AppRoutes.myLibrary => const MyLibraryScreen(),
      AppRoutes.notifications => const NotificationsScreen(),
      AppRoutes.profile => const ProfileScreen(),
      _ => const ExploreScreen(),
    };

    return MaterialPageRoute<void>(builder: (_) => screen, settings: settings);
  }
}
