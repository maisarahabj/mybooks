/// Shared API gateway.
///
/// This uses the Singleton pattern so one configured API client can be reused
/// throughout the application. Add an HTTP package and the real request methods
/// after the REST API has been created.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  String baseUrl = 'http://localhost:3000/api';

  Future<Map<String, dynamic>> getJson(String endpoint) async {
    throw UnimplementedError(
      'Connect ApiClient to the selected REST API before calling $endpoint.',
    );
  }
}
