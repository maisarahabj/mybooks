import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/session/user_session.dart';
import '../../catalogue/model/book_details_model.dart';
import '../controller/self_checkout_controller.dart';
import 'already_borrowed_dialog.dart';
import 'borrow_confirmation_dialog.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({this.details, super.key});

  final BookDetailsModel? details;

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  SelfCheckoutController? _controller;

  @override
  void initState() {
    super.initState();

    final BookDetailsModel? details = widget.details;
    if (details != null) {
      _controller = SelfCheckoutController(
        details: details,
        userId: UserSession.instance.currentUser?.userId,
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF8B8B8B),
        body: _controller == null
            ? _buildNoBookState(context)
            : AnimatedBuilder(
                animation: _controller!,
                builder: (context, _) => _buildScanner(context),
              ),
      ),
    );
  }

  Widget _buildScanner(BuildContext context) {
    final SelfCheckoutController controller = _controller!;
    final BookDetailsModel details = controller.details;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(
          AppAssets.qrScanGardenBackground,
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
        Container(color: Colors.black.withValues(alpha: 0.18)),
        SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Positioned(
                top: 12,
                right: 14,
                child: _ScannerIconButton(
                  semanticLabel: 'Close scanner',
                  onTap: () => Navigator.of(context).pop(false),
                  child: SvgPicture.asset(
                    AppAssets.close,
                    width: 27,
                    height: 27,
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              Center(
                child: Transform.translate(
                  offset: const Offset(0, -55),
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      SvgPicture.asset(
                        AppAssets.qrCrosshair,
                        width: 276,
                        height: 276,
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _ScannerDataLabel(
                            label: 'ISBN',
                            value: details.book.isbn,
                          ),
                          const SizedBox(height: 12),
                          _ScannerDataLabel(
                            label: 'QR',
                            value: controller.displayedQrCode,
                            compact: controller.scannedCopy == null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 28,
                right: 28,
                bottom: 122,
                child: Column(
                  children: <Widget>[
                    const Text(
                      "Align the Book's QR code\nwithin the frame.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Raleway',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.08,
                        shadows: <Shadow>[
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    if (controller.errorMessage != null) ...<Widget>[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          controller.errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF92471A),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: Semantics(
                    button: true,
                    label: 'Simulate scanning the QR code',
                    child: InkWell(
                      onTap: controller.isScanning || controller.isConfirming
                          ? null
                          : _simulateScan,
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: 92,
                        height: 92,
                        child: controller.isScanning
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              )
                            : SvgPicture.asset(
                                AppAssets.flashlight,
                                width: 92,
                                height: 92,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
              if (controller.isConfirming)
                Container(
                  color: Colors.black.withValues(alpha: 0.35),
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(
                    color: Color(0xFFFFA500),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNoBookState(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(
          AppAssets.qrScanGardenBackground,
          fit: BoxFit.cover,
        ),
        Container(color: Colors.black.withValues(alpha: 0.48)),
        SafeArea(
          child: Stack(
            children: <Widget>[
              Positioned(
                top: 12,
                right: 14,
                child: _ScannerIconButton(
                  semanticLabel: 'Close scanner',
                  onTap: () => Navigator.of(context).maybePop(),
                  child: SvgPicture.asset(
                    AppAssets.close,
                    width: 27,
                    height: 27,
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 36),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Text(
                          'Select a book first',
                          style: TextStyle(
                            fontFamily: 'Raleway',
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF65583B),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Open a book from Explore, tap Borrow, then choose Self Checkout.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 15,
                            color: Color(0xFF666C62),
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pushNamedAndRemoveUntil(
                              AppRoutes.explore,
                              (route) => false,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFA500),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Go to Explore'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _simulateScan() async {
    final SelfCheckoutController controller = _controller!;
    final SelfCheckoutScanOutcome outcome = await controller.simulateScan();

    if (!mounted) return;

    switch (outcome) {
      case SelfCheckoutScanOutcome.failed:
        return;

      case SelfCheckoutScanOutcome.alreadyBorrowed:
        final existingLoan = controller.existingLoan;
        if (existingLoan == null) return;

        final bool? openLibrary = await showDialog<bool>(
          context: context,
          barrierDismissible: true,
          barrierColor: Colors.black.withValues(alpha: 0.58),
          builder: (_) => AlreadyBorrowedDialog(
            details: controller.details.copyWith(activeLoan: existingLoan),
            loan: existingLoan,
          ),
        );

        if (openLibrary == true && mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.myLibrary,
            (route) => false,
          );
        }
        return;

      case SelfCheckoutScanOutcome.ready:
        // Briefly reveal the unique PHYSICAL_COPY.qr_code before the popup.
        await Future<void>.delayed(const Duration(milliseconds: 650));
        if (!mounted) return;
        await _showFinalConfirmation();
    }
  }

  Future<void> _showFinalConfirmation() async {
    final SelfCheckoutController controller = _controller!;
    final DateTime borrowedDate = DateTime.now();
    final DateTime dueDate = borrowedDate.add(const Duration(days: 14));

    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.58),
      builder: (_) => BorrowConfirmationDialog(
        details: controller.details,
        borrowedDate: borrowedDate,
        dueDate: dueDate,
        title: 'Confirm self checkout',
        primaryButtonLabel: 'Confirm',
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    final bool succeeded = await controller.confirmBorrowing();
    if (!mounted) return;

    if (!succeeded) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              controller.errorMessage ?? 'The book could not be borrowed.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    Navigator.of(context).pop(true);
  }
}

class _ScannerDataLabel extends StatelessWidget {
  const _ScannerDataLabel({
    required this.label,
    required this.value,
    this.compact = false,
  });

  final String label;
  final String value;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxWidth: compact ? 245 : 280),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(22),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.20),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        '$label: $value',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'RobotoCondensed',
          fontSize: compact ? 13 : 15,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF65583B),
        ),
      ),
    );
  }
}

class _ScannerIconButton extends StatelessWidget {
  const _ScannerIconButton({
    required this.semanticLabel,
    required this.onTap,
    required this.child,
  });

  final String semanticLabel;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            width: 52,
            height: 52,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
