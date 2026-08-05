import 'package:flutter/material.dart';

import '../../features/authentication/view/login_screen.dart';
import '../../features/authentication/view/sign_up_screen.dart';
import '../../features/catalogue/model/book_details_model.dart';
import '../../features/catalogue/model/book_model.dart';
import '../../features/catalogue/view/book_details_screen.dart';
import '../../features/catalogue/view/explore_screen.dart';
import '../../features/loans/view/my_library_screen.dart';
import '../../features/loans/view/qr_scanner_screen.dart';
import '../../features/notifications/view/notifications_screen.dart';
import '../../features/profile/view/profile_screen.dart';
import '../../features/saved_books/view/saved_books_screen.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return _buildRoute(screen: const LoginScreen(), settings: settings);

      case AppRoutes.signUp:
        return _buildRoute(screen: const SignUpScreen(), settings: settings);

      case AppRoutes.explore:
        return _buildRoute(screen: const ExploreScreen(), settings: settings);

      case AppRoutes.bookDetails:
        return _buildBookDetailsRoute(settings);

      case AppRoutes.savedBooks:
        return _buildRoute(
          screen: const SavedBooksScreen(),
          settings: settings,
        );

      case AppRoutes.qrScanner:
        return _buildQrScannerRoute(settings);

      case AppRoutes.myLibrary:
        return _buildRoute(screen: const MyLibraryScreen(), settings: settings);

      case AppRoutes.notifications:
        return _buildRoute(
          screen: const NotificationsScreen(),
          settings: settings,
        );

      case AppRoutes.profile:
        return _buildRoute(screen: const ProfileScreen(), settings: settings);

      default:
        return _buildRoute(screen: const ExploreScreen(), settings: settings);
    }
  }

  static Route<dynamic> _buildBookDetailsRoute(RouteSettings settings) {
    final Object? arguments = settings.arguments;

    if (arguments is! BookModel) {
      return _buildRoute(
        screen: const _RouteErrorScreen(
          message: 'No book was provided for the Book Details screen.',
        ),
        settings: settings,
      );
    }

    return _buildRoute(
      screen: BookDetailsScreen(book: arguments),
      settings: settings,
    );
  }

  static Route<dynamic> _buildQrScannerRoute(RouteSettings settings) {
    final Object? arguments = settings.arguments;

    if (arguments == null) {
      return _buildRoute(
        screen: const QrScannerScreen(),
        settings: settings,
      );
    }

    if (arguments is! BookDetailsModel) {
      return _buildRoute(
        screen: const _RouteErrorScreen(
          message: 'The QR scanner received invalid book information.',
        ),
        settings: settings,
      );
    }

    return _buildRoute(
      screen: QrScannerScreen(details: arguments),
      settings: settings,
    );
  }

  static Route<dynamic> _buildRoute({
    required Widget screen,
    required RouteSettings settings,
  }) {
    return MaterialPageRoute<dynamic>(
      builder: (_) => screen,
      settings: settings,
    );
  }
}

class _RouteErrorScreen extends StatelessWidget {
  const _RouteErrorScreen({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Navigation Error')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
