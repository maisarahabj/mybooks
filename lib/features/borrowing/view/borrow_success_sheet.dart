import 'package:flutter/material.dart';

class BorrowSuccessSheet extends StatelessWidget {
  const BorrowSuccessSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text('Borrow Successful'),
      ),
    );
  }
}
