import 'package:dio/dio.dart';

import '../../core/errors/error_mapper.dart';
import '../../core/errors/app_exception.dart';
import 'auth_interceptor.dart';
import '../services/token_storage.dart';

class ApiClient {
  ApiClient(TokenStorage tokenStorage)
      : dio = Dio(BaseOptions(
          baseUrl: const String.fromEnvironment('API_BASE_URL',
              defaultValue: 'http://127.0.0.1:8000'),
          connectTimeout: const Duration(seconds: 12),
          sendTimeout: const Duration(seconds: 12),
          receiveTimeout: const Duration(seconds: 15),
          headers: const {'Accept': 'application/json'},
        )) {
    dio.interceptors.add(AuthInterceptor(tokenStorage));
  }

  final Dio dio;

  Future<T> request<T>(Future<Response<T>> Function() action) async {
    try {
      final response = await action();
      return response.data as T;
    } on DioException catch (error) {
      throw ErrorMapper.map(error);
    } on TypeError {
      throw const AppException('Data dari server tidak dapat dibaca.');
    }
  }
}
