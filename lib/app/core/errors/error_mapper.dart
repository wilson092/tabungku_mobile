import 'package:dio/dio.dart';

import 'app_exception.dart';

abstract final class ErrorMapper {
  static AppException map(DioException error) {
    if (error.error is FormatException) {
      return const AppException('Data dari server tidak dapat dibaca.');
    }
    final status = error.response?.statusCode;
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const AppException('Server terlalu lama merespons.');
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        return const AppException(
            'Tidak dapat terhubung ke server. Periksa koneksi Anda.');
      case DioExceptionType.cancel:
        return const AppException('Permintaan dibatalkan.');
      case DioExceptionType.badCertificate:
        return const AppException('Koneksi ke server tidak aman.');
      case DioExceptionType.badResponse:
        break;
    }

    if (status == 401) {
      return const AppException(
        'Sesi berakhir, silakan login kembali.',
        statusCode: 401,
        requiresLogin: true,
      );
    }
    if (status == 403) {
      return const AppException('Anda tidak memiliki akses.', statusCode: 403);
    }
    if (status == 404) {
      return const AppException('Data tidak ditemukan.', statusCode: 404);
    }
    if (status == 400 || status == 422) {
      return AppException(_validationMessage(error.response?.data),
          statusCode: status);
    }
    if (status != null && status >= 500) {
      return AppException('Server sedang bermasalah. Coba beberapa saat lagi.',
          statusCode: status);
    }
    return const AppException('Data dari server tidak dapat dibaca.');
  }

  static String _validationMessage(Object? body) {
    if (body is Map<String, dynamic>) {
      final detail = body['detail'];
      if (detail is String && detail.trim().isNotEmpty) return detail;
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first['msg'] is String) {
          final field = (first['loc'] as List?)?.lastOrNull?.toString();
          return field == null
              ? first['msg'] as String
              : 'Periksa kembali bagian $field.';
        }
      }
    }
    return 'Periksa kembali data yang Anda masukkan.';
  }
}
