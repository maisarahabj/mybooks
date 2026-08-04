import 'package:flutter/foundation.dart';

import '../../../core/services/api_client.dart';
import '../model/app_user_model.dart';

class AuthController extends ChangeNotifier {
  AuthController({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient.instance;

  final ApiClient _apiClient;

  AppUserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AppUserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  Future<bool> signIn({required String email, required String password}) async {
    return _performAuthRequest(
      endpoint: '/auth/login',
      body: <String, dynamic>{'email': email.trim(), 'password': password},
    );
  }

  Future<bool> register({
    required String fullName,
    required String studentId,
    required String email,
    required String password,
  }) async {
    return _performAuthRequest(
      endpoint: '/auth/register',
      body: <String, dynamic>{
        'full_name': fullName.trim(),
        'student_id': studentId.trim(),
        'email': email.trim(),
        'password': password,
      },
    );
  }

  Future<bool> _performAuthRequest({
    required String endpoint,
    required Map<String, dynamic> body,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final response = await _apiClient.postJson(endpoint, body: body);
      final userJson = response['user'];

      if (userJson is! Map<String, dynamic>) {
        throw const ApiException(
          'The server response did not contain a valid user profile.',
        );
      }

      final user = AppUserModel.fromJson(userJson);

      if (!user.isActive) {
        throw const ApiException('This account is not active.');
      }

      _currentUser = user;
      return true;
    } catch (error) {
      _currentUser = null;
      _errorMessage = _readableError(error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  String _readableError(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return error.toString().replaceFirst('Exception: ', '');
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void signOut() {
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }
}
