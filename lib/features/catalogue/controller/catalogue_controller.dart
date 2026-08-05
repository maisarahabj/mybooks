import 'package:flutter/foundation.dart';

import '../../../core/services/api_client.dart';
import '../model/book_model.dart';
import '../model/explore_header_model.dart';

class CatalogueController extends ChangeNotifier {
  CatalogueController({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient.instance;

  final ApiClient _apiClient;

  static const Map<String, List<String>> _categoryOrderByGenre =
      <String, List<String>>{
        'Arts': <String>['Architecture', 'Fashion Design', 'Fine Arts'],
        'Biography': <String>[
          'Memoir and Autobiography',
          'Historical Figures',
          'Leaders and Innovators',
        ],
        'History': <String>[
          'Malaysian History',
          'Asian History',
          'World History',
        ],
        'Literature': <String>[
          'Western Literature',
          'Southeast Asian Literature',
          'East Asian Literature',
        ],
        'Philosophy': <String>[
          'Ethics',
          'Eastern Philosophy',
          'Western Philosophy',
        ],
      };

  ExploreHeaderModel? _header;
  final List<BookModel> _books = <BookModel>[];

  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedGenre = 'Literature';

  ExploreHeaderModel? get header => _header;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedGenre => _selectedGenre;

  List<BookModel> get books {
    final Iterable<BookModel> source = _books.where(
      (book) => book.genre == _selectedGenre,
    );

    if (_searchQuery.isEmpty) {
      return source.toList(growable: false);
    }

    final String query = _searchQuery.toLowerCase();

    return source
        .where((book) {
          return book.title.toLowerCase().contains(query) ||
              book.author.toLowerCase().contains(query) ||
              book.isbn.toLowerCase().contains(query) ||
              book.publisher.toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  Map<String, List<BookModel>> get booksGroupedByCategory {
    final Map<String, List<BookModel>> unordered = <String, List<BookModel>>{};

    for (final BookModel book in books) {
      unordered.putIfAbsent(book.category, () => <BookModel>[]).add(book);
    }

    final Map<String, List<BookModel>> ordered = <String, List<BookModel>>{};
    final List<String> preferredOrder =
        _categoryOrderByGenre[_selectedGenre] ?? const <String>[];

    for (final String category in preferredOrder) {
      final List<BookModel>? categoryBooks = unordered.remove(category);
      if (categoryBooks != null) {
        ordered[category] = categoryBooks;
      }
    }

    ordered.addAll(unordered);
    return ordered;
  }

  Future<void> loadExploreData({
    required String userId,
    String genre = 'Literature',
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _selectedGenre = genre;
    notifyListeners();

    try {
      final Map<String, dynamic> headerJson = await _apiClient.getJson(
        '/explore/header/$userId',
      );
      final Map<String, dynamic> booksJson = await _apiClient.getJson(
        '/explore/books?genre=${Uri.encodeQueryComponent(genre)}',
      );

      _header = ExploreHeaderModel.fromJson(headerJson);

      final Object? rawBooks = booksJson['books'];
      if (rawBooks is! List<dynamic>) {
        throw const ApiException(
          'The server did not return a valid books list.',
        );
      }

      _books
        ..clear()
        ..addAll(
          rawBooks.map(
            (item) => BookModel.fromJson(
              Map<String, dynamic>.from(item as Map<dynamic, dynamic>),
            ),
          ),
        );
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> changeGenre(String genre, String userId) {
    return loadExploreData(userId: userId, genre: genre);
  }

  void search(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }
}
