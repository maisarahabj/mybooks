import 'package:flutter/material.dart';

import '../model/my_library_data_model.dart';

class MyLibraryFineCard extends StatelessWidget {
  const MyLibraryFineCard({
    required this.fine,
    super.key,
  });

  final MyLibraryFineItem fine;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(17, 8, 17, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFD6B8)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  fine.bookTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Raleway',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF65583B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  fine.reason,
                  style: const TextStyle(
                    fontFamily: 'RobotoCondensed',
                    fontSize: 12,
                    color: Color(0xFF8A8177),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'RM${fine.amount.toStringAsFixed(2)}',
            style: const TextStyle(
              fontFamily: 'RobotoCondensed',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFFF01818),
            ),
          ),
        ],
      ),
    );
  }
}
