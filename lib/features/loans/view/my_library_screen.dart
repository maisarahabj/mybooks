import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/session/user_session.dart';
import '../../../shared/widgets/app_bottom_navigation_bar.dart';
import '../../authentication/model/app_user_model.dart';
import '../controller/my_library_controller.dart';
import '../model/my_library_data_model.dart';
import '../widgets/my_library_filter.dart';
import '../widgets/my_library_fine_card.dart';
import '../widgets/my_library_header.dart';
import '../widgets/my_library_loan_card.dart';
import '../widgets/my_library_section.dart';
import '../widgets/my_library_summary_card.dart';
import '../../../core/constants/app_assets.dart';

class MyLibraryScreen extends StatefulWidget {
  const MyLibraryScreen({super.key});

  @override
  State<MyLibraryScreen> createState() => _MyLibraryScreenState();
}

class _MyLibraryScreenState extends State<MyLibraryScreen> {
  MyLibraryController? _controller;

  @override
  void initState() {
    super.initState();

    final AppUserModel? user = UserSession.instance.currentUser;
    if (user != null) {
      _controller = MyLibraryController(userId: user.userId)..loadMyLibrary();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MyLibraryController? controller = _controller;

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
          currentIndex: 3,
          onTap: _handleBottomNavigation,
        ),
        body: AnimatedBuilder(
          animation: controller,
          builder: (BuildContext context, Widget? child) {
            return RefreshIndicator(
              onRefresh: controller.loadMyLibrary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: <Widget>[
                    _TopArea(controller: controller),
                    _LibraryBody(controller: controller),
                    const SizedBox(height: 105),
                  ],
                ),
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

    if (index == 3) return;

    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(routes[index], (Route<dynamic> route) => false);
  }
}

class _TopArea extends StatelessWidget {
  const _TopArea({required this.controller});

  final MyLibraryController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 267,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          // Patterned My Library header.
          const Positioned.fill(bottom: 43, child: MyLibraryHeader()),

          // The top portion of the large white body.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 58,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(42)),
              ),
            ),
          ),

          // Summary card stays above the white body background.
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            child: MyLibrarySummaryCard(summary: controller.summary),
          ),
        ],
      ),
    );
  }
}

class _LibraryBody extends StatelessWidget {
  const _LibraryBody({required this.controller});

  final MyLibraryController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.isLoading && controller.data == null) {
      return Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 420),
        color: Colors.white,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (controller.errorMessage != null && controller.data == null) {
      return Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 420),
        padding: const EdgeInsets.all(28),
        color: Colors.white,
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
            const SizedBox(height: 16),
            FilledButton(
              onPressed: controller.loadMyLibrary,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    final int fineCount = controller.pendingFines.length;
    final String fineDescription = fineCount == 0
        ? 'No unpaid fines'
        : '$fineCount unpaid fine${fineCount == 1 ? '' : 's'}. '
              'RM${controller.summary.unpaidFine.toStringAsFixed(2)}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 18, bottom: 20),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: <Widget>[
          MyLibrarySection(
            iconPath: AppAssets.activeFine,
            title: 'ACTIVE FINES',
            description: fineDescription,
            warningIconPath: fineCount > 0 ? AppAssets.activeFineWarning : null,
            isExpanded: controller.activeFinesExpanded,
            onToggle: controller.toggleActiveFines,
            child: _FineList(fines: controller.pendingFines),
          ),
          const SizedBox(height: 8),
          MyLibrarySection(
            iconPath: AppAssets.currentlyBorrowing,
            title: 'CURRENTLY BORROWING',
            trailingText: 'View all',
            isExpanded: controller.currentlyBorrowingExpanded,
            onToggle: controller.toggleCurrentlyBorrowing,
            child: Column(
              children: <Widget>[
                MyLibraryFilter(
                  selected: controller.filter,
                  onChanged: controller.setFilter,
                ),
                _LoanList(loans: controller.currentLoans),
              ],
            ),
          ),
          const SizedBox(height: 14),
          MyLibrarySection(
            iconPath: AppAssets.borrowingHistory,
            title: 'BORROWING HISTORY',
            isExpanded: controller.historyExpanded,
            onToggle: controller.toggleHistory,
            child: _LoanList(loans: controller.loanHistory),
          ),
        ],
      ),
    );
  }
}

class _FineList extends StatelessWidget {
  const _FineList({required this.fines});

  final List<MyLibraryFineItem> fines;

  @override
  Widget build(BuildContext context) {
    if (fines.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          'You have no unpaid fines.',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 14,
            color: Color(0xFF777777),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: fines
            .map((MyLibraryFineItem fine) => MyLibraryFineCard(fine: fine))
            .toList(growable: false),
      ),
    );
  }
}

class _LoanList extends StatelessWidget {
  const _LoanList({required this.loans});

  final List<MyLibraryLoanItem> loans;

  @override
  Widget build(BuildContext context) {
    if (loans.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Text(
          'No books are available in this section.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 14,
            color: Color(0xFF777777),
          ),
        ),
      );
    }

    return Column(
      children: loans
          .map((MyLibraryLoanItem loan) => MyLibraryLoanCard(loan: loan))
          .toList(growable: false),
    );
  }
}
