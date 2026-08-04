import 'package:flutter/material.dart';

import '../../../shared/widgets/book_cover_widget.dart';
import '../model/book_model.dart';

class BookDetailsScreen extends StatelessWidget {
  const BookDetailsScreen({required this.book, super.key});

  final BookModel book;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: BookCoverWidget(
                  title: book.title,
                  author: book.author,
                  coverImagePath: book.coverImagePath,
                  width: 190,
                  height: 285,
                ),
              ),
              const SizedBox(height: 24),

              Text(
                book.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                'by ${book.author}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 20),

              _BookInformationRow(label: 'ISBN', value: book.isbn),
              _BookInformationRow(label: 'Genre', value: book.genre),
              _BookInformationRow(label: 'Category', value: book.category),
              _BookInformationRow(label: 'Publisher', value: book.publisher),
              _BookInformationRow(label: 'Binding', value: book.bindingType),
              _BookInformationRow(label: 'Language', value: book.languageCode),
              _BookInformationRow(
                label: 'Rating',
                value: '${book.averageRating.toStringAsFixed(1)} / 5',
              ),
              _BookInformationRow(
                label: 'Publication date',
                value: _formatDate(book.publicationDate),
              ),
              const SizedBox(height: 24),

              Text(
                'Description',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              Text(
                book.description,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }
}

class _BookInformationRow extends StatelessWidget {
  const _BookInformationRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
