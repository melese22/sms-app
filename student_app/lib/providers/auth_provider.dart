import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/api_error.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/api_client.dart';

enum AuthStatus { uninitialized, authenticated, unauthenticated, loading }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final ApiClient _apiClient;
  VoidCallback? onLogoutCleanup;

  AuthStatus _status = AuthStatus.uninitialized;
  LoginResponse? _user;
  String? _error;

  AuthProvider(this._authService, this._apiClient);

  ApiClient get apiClient => _apiClient;
  AuthStatus get status => _status;
  LoginResponse? get user => _user;
  String? get error => _error;

  Future<void> tryAutoLogin() async {
    try {
      final restored = await _authService.tryRestoreSession();
      if (restored) {
        _user = await _authService.getCachedUser();
        if (_user != null) {
          _status = AuthStatus.authenticated;
        } else {
          await _authService.logout();
          _status = AuthStatus.unauthenticated;
        }
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (_) {
      await _authService.logout();
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      _user = await _authService.login(email, password);
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } catch (e) {
      _error = _extractError(e);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _status = AuthStatus.unauthenticated;
    _error = null;
    _apiClient.setToken(null);
    onLogoutCleanup?.call();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _extractError(dynamic e) {
    if (e is ApiException) return e.toString();
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map<String, dynamic> && data['message'] is String) {
        return data['message'] as String;
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        return 'Connection error. Please check your internet and try again.';
      }
    }
    if (e is Exception) {
      final s = e.toString();
      if (s.contains('message')) return s;
    }
    return 'Connection error. Please check your internet and try again.';
  }
}
