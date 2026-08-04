import 'package:flutter/material.dart';

class BorrowConfirmationSheet extends StatelessWidget {
  const BorrowConfirmationSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text('Confirm Borrowing'),
      ),
    );
  }
}
