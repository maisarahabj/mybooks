import 'package:flutter/material.dart';

import '../model/book_details_model.dart';

class BookInformationTable extends StatelessWidget {
  const BookInformationTable({required this.details, super.key});

  final BookDetailsModel details;

  @override
  Widget build(BuildContext context) {
    final book = details.book;

    // The interface says Shelf ID, so display SHELF.shelf_id rather than the
    // descriptive shelf_code.
    final String shelfId = details.shelf?.shelfId ?? 'Not assigned';
    final String category = _shortCategory(book.genre, book.category);

    return Column(
      children: <Widget>[
        _InformationRow(label: 'ISBN', value: book.isbn),
        _InformationRow(label: 'Shelf ID', value: shelfId),
        _InformationRow(label: 'Type', value: book.bindingType),
        _InformationRow(
          label: 'Year',
          value:
              '${book.publicationDate.year}/${book.publicationDate.month.toString().padLeft(2, '0')}',
        ),
        _InformationRow(label: 'Genre', value: '${book.genre} - $category'),
        _InformationRow(label: 'Publisher', value: book.publisher),
        _AvailabilityRow(availableCopies: details.availableCopies),
      ],
    );
  }

  String _shortCategory(String genre, String category) {
    final String shortened = category
        .replaceAll(genre, '')
        .replaceAll('Literature', '')
        .trim();

    return shortened.isEmpty ? category : shortened;
  }
}

class _InformationRow extends StatelessWidget {
  const _InformationRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'RobotoCondensed',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF777777),
                height: 1.12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'RobotoCondensed',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF777777),
                height: 1.12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvailabilityRow extends StatelessWidget {
  const _AvailabilityRow({required this.availableCopies});

  final int availableCopies;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(
          width: 88,
          child: Text(
            'Status',
            style: TextStyle(
              fontFamily: 'RobotoCondensed',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF777777),
            ),
          ),
        ),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontFamily: 'RobotoCondensed',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF777777),
              ),
              children: <InlineSpan>[
                TextSpan(
                  text: '$availableCopies',
                  style: const TextStyle(color: Color(0xFFFF8A00)),
                ),
                TextSpan(
                  text: availableCopies == 1
                      ? ' copy available'
                      : ' copies available',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
