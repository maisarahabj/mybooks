import 'package:flutter/material.dart';

import '../controller/my_library_controller.dart';

class MyLibraryFilter extends StatelessWidget {
  const MyLibraryFilter({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final BorrowingFilter selected;
  final ValueChanged<BorrowingFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      margin: const EdgeInsets.fromLTRB(17, 7, 17, 10),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFFF7A2E),
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: <Widget>[
          _FilterButton(
            label: 'All',
            selected: selected == BorrowingFilter.all,
            onTap: () => onChanged(BorrowingFilter.all),
          ),
          _FilterButton(
            label: 'Physical',
            selected: selected == BorrowingFilter.physical,
            onTap: () => onChanged(BorrowingFilter.physical),
          ),
          _FilterButton(
            label: 'E-Books',
            selected: selected == BorrowingFilter.digital,
            onTap: () => onChanged(BorrowingFilter.digital),
          ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(17),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Raleway',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: selected
                    ? const Color(0xFF665D4A)
                    : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
