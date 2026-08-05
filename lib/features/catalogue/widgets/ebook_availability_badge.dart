import 'package:flutter/material.dart';

class EbookAvailabilityBadge extends StatelessWidget {
  const EbookAvailabilityBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFC972), width: 1.2),
      ),
      child: const Text(
        'E-BOOK AVAILABLE',
        style: TextStyle(
          fontFamily: 'RobotoCondensed',
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: Color(0xFF666C62),
          height: 1,
        ),
      ),
    );
  }
}
