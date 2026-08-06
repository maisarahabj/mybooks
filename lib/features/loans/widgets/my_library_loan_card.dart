import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../shared/widgets/book_cover_widget.dart';
import '../model/my_library_data_model.dart';

class MyLibraryLoanCard extends StatelessWidget {
  const MyLibraryLoanCard({
    required this.loan,
    super.key,
  });

  final MyLibraryLoanItem loan;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE6DDD5)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 84,
            height: 126,
            child: BookCoverWidget(
              title: loan.title,
              author: loan.author,
              coverImagePath: loan.coverImagePath,
              width: 84,
              height: 126,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  loan.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Raleway',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF65583B),
                    decoration: TextDecoration.underline,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'by ${loan.author}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 11,
                    color: Color(0xFFB1B1B1),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'ISBN: ${loan.isbn}',
                  style: const TextStyle(
                    fontFamily: 'RobotoCondensed',
                    fontSize: 12,
                    color: Color(0xFF777777),
                  ),
                ),
                const SizedBox(height: 6),
                _LoanTypeBadge(isPhysical: loan.isPhysical),
                const SizedBox(height: 7),
                Row(
                  children: <Widget>[
                    SvgPicture.asset(
                      AppAssets.clockDue,
                      width: 15,
                      height: 15,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        _dueLabel(loan),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'RobotoCondensed',
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: loan.isOverdue
                              ? const Color(0xFFE23A2E)
                              : const Color(0xFF6C7A60),
                        ),
                      ),
                    ),
                  ],
                ),
                if (loan.isDigital && loan.progressPercentage != null) ...<Widget>[
                  const SizedBox(height: 9),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: LinearProgressIndicator(
                            value: (loan.progressPercentage! / 100)
                                .clamp(0, 1)
                                .toDouble(),
                            minHeight: 4,
                            backgroundColor: const Color(0xFFD8D8D8),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFFFF9D00),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        '${loan.progressPercentage!.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontFamily: 'RobotoCondensed',
                          fontSize: 10,
                          color: Color(0xFF9B9B9B),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _dueLabel(MyLibraryLoanItem loan) {
    if (loan.isReturned && loan.returnedAt != null) {
      return 'Returned ${_formatDate(loan.returnedAt!)}';
    }

    final DateTime today = DateTime.now();
    final DateTime dueDate = DateTime(
      loan.dueAt.year,
      loan.dueAt.month,
      loan.dueAt.day,
    );
    final DateTime todayOnly = DateTime(today.year, today.month, today.day);
    final int days = dueDate.difference(todayOnly).inDays;

    if (days < 0) {
      return 'Overdue by ${days.abs()} day${days.abs() == 1 ? '' : 's'}';
    }

    return 'Due ${_formatDate(loan.dueAt)}  ·  '
        '$days day${days == 1 ? '' : 's'} left';
  }

  String _formatDate(DateTime value) {
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${value.day} ${months[value.month - 1]} ${value.year}';
  }
}

class _LoanTypeBadge extends StatelessWidget {
  const _LoanTypeBadge({required this.isPhysical});

  final bool isPhysical;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4DC),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: const Color(0xFFFFC972)),
      ),
      child: Text(
        isPhysical ? 'PHYSICAL COPY' : 'E-BOOK',
        style: const TextStyle(
          fontFamily: 'RobotoCondensed',
          fontSize: 8,
          fontWeight: FontWeight.w600,
          color: Color(0xFFFF8A00),
        ),
      ),
    );
  }
}
