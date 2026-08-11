import 'package:flutter_test/flutter_test.dart';
import 'package:mybooks_app/features/catalogue/model/book_model.dart';

void main() {
  test('BookModel.fromJson converts valid JSON correctly', () {
    final Map<String, dynamic> json = {
      'book_id': 'BK001',
      'title':
          'The Architecture Reference & Specification Book Updated & Revised: Everything Architects Need to Know Every Day',
      'author': 'Julia McMorrough',
      'genre': 'Arts',
      'category': 'Architecture',
      'isbn': '9781631593796',
      'publisher': 'Rockport Publishers',
      'publication_date': '2018-01-09',
      'binding_type': 'Paperback',
      'language_code': 'en',
      'description': 'Architectural reference book.',

      'average_rating': 5.0,
      'cover_image_path': 'assets/images/book_covers/9781631593796.png',
    };

    final BookModel book = BookModel.fromJson(json);

    expect(book.bookId, 'BK001');
    expect(book.author, 'Julia McMorrough');
    expect(book.isbn, '9781631593796');
  });
}
