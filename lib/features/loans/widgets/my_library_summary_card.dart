import 'package:flutter/material.dart';

import '../model/my_library_data_model.dart';

class MyLibrarySummaryCard extends StatelessWidget {
  const MyLibrarySummaryCard({
    required this.summary,
    super.key,
  });

  final MyLibrarySummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFFFD6B8),
          width: 1,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.13),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _SummaryValue(
              value: summary.currentLoans.toString(),
              label: 'Current loans',
              valueColor: const Color(0xFFFF6600),
            ),
          ),
          const _SummaryDivider(),
          Expanded(
            child: _SummaryValue(
              value: summary.dueSoon.toString(),
              label: 'Due soon',
              valueColor: const Color(0xFFFF6600),
            ),
          ),
          const _SummaryDivider(),
          Expanded(
            child: _SummaryValue(
              value: 'RM${summary.unpaidFine.toStringAsFixed(2)}',
              label: 'Unpaid fine',
              valueColor: const Color(0xFFF01818),
              valueSize: 29,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryDivider extends StatelessWidget {
  const _SummaryDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 46,
      color: const Color(0xFFE4E4E4),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({
    required this.value,
    required this.label,
    required this.valueColor,
    this.valueSize = 36,
  });

  final String value;
  final String label;
  final Color valueColor;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          value,
          maxLines: 1,
          style: TextStyle(
            fontFamily: 'RobotoCondensed',
            fontSize: valueSize,
            fontWeight: FontWeight.w500,
            color: valueColor,
            height: 0.95,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          style: const TextStyle(
            fontFamily: 'Raleway',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF54624B),
            height: 1,
          ),
        ),
      ],
    );
  }
}
