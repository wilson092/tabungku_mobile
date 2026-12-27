import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../models/app_user.dart';
import '../providers/api_client.dart';
import '../services/token_storage.dart';

class AuthRepository {
  AuthRepository(this._api, this._tokens);

  final ApiClient _api;
  final TokenStorage _tokens;
  String? _currentUsername;
  String? get currentUsername => _currentUsername;

  Future<AppUser> login(String username, String password) async {
    final result = await _api.request<Map<String, dynamic>>(() => _api.dio.post(
          '/auth/login',
          data: {'username': username, 'password': password},
          options: Options(
            contentType: Headers.formUrlEncodedContentType,
            extra: const {'requiresAuth': false},
          ),
        ));
    final token = result['access_token'];
    if (token is! String || token.isEmpty) {
      throw const AppException('Data dari server tidak dapat dibaca.');
    }
    await _tokens.write(token);
    final user = await me();
    _currentUsername = user.username;
    return user;
  }

  Future<AppUser> me() async {
    final data = await _api.request<Map<String, dynamic>>(
      () => _api.dio.get('/auth/me'),
    );
    final user = AppUser.fromJson(data);
    _currentUsername = user.username;
    return user;
  }

  Future<void> logout() async {
    _currentUsername = null;
    await _tokens.clear();
  }

  Future<String?> token() => _tokens.read();
}
