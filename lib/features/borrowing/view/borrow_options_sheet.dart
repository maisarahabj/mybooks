import 'package:flutter/material.dart';

class BorrowOptionsSheet extends StatelessWidget {
  const BorrowOptionsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text('Borrow Options'),
      ),
    );
  }
}
