import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _apiClient;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  AuthService(this._apiClient);

  Future<LoginResponse> login(String email, String password) async {
    final response = await _apiClient.post('/auth/session', data: {
      'email': email,
      'password': password,
    });

    final data = response.data['data'] as Map<String, dynamic>;
    final loginResponse = LoginResponse.fromJson(data);

    if (!loginResponse.roles.contains('STUDENT')) {
      throw AuthException('This app is for students only');
    }

    await _saveCredentials(loginResponse);
    _apiClient.setToken(loginResponse.token);

    return loginResponse;
  }

  Future<void> logout() async {
    try {
      await _apiClient.post('/auth/logout');
    } catch (_) {}

    await _clearCredentials();
    _apiClient.setToken(null);
  }

  Future<bool> tryRestoreSession() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null) return false;

    _apiClient.setToken(token);

    final userJson = await _storage.read(key: _userKey);
    if (userJson == null) return false;

    return true;
  }

  Future<LoginResponse?> getCachedUser() async {
    final userJson = await _storage.read(key: _userKey);
    if (userJson == null) return null;
    return LoginResponse.fromJson(JsonUtils.parse(userJson));
  }

  Future<void> _saveCredentials(LoginResponse user) async {
    await _storage.write(key: _tokenKey, value: user.token);
    await _storage.write(key: _userKey, value: JsonUtils.encode({
      'id': user.id,
      'token': user.token,
      'email': user.email,
      'first_name': user.firstName,
      'last_name': user.lastName,
      'school_id': user.schoolId,
      'roles': user.roles,
    }));
  }

  Future<void> _clearCredentials() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}

class JsonUtils {
  static Map<String, dynamic> parse(String json) {
    // Simple JSON parse without dart:convert imported separately
    final map = <String, dynamic>{};
    final clean = json.replaceAll('{', '').replaceAll('}', '').replaceAll('"', '');
    for (final entry in clean.split(',')) {
      final parts = entry.split(':');
      if (parts.length == 2) {
        map[parts[0].trim()] = parts[1].trim();
      }
    }
    return map;
  }

  static String encode(Map<String, dynamic> map) {
    final entries = map.entries.map((e) => '"${e.key}":"${e.value}"').join(',');
    return '{$entries}';
  }
}
