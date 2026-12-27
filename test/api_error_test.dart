import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabungku_mobile/app/core/errors/app_exception.dart';
import 'package:tabungku_mobile/app/data/providers/api_client.dart';
import 'package:tabungku_mobile/app/data/services/token_storage.dart';

void main() {
  group('ApiClient errors from Dio adapter', () {
    late _MemoryTokens tokens;
    late ApiClient api;

    setUp(() {
      tokens = _MemoryTokens('test-jwt');
      api = ApiClient(tokens);
    });

    tearDown(() => api.dio.close(force: true));

    test('connection failure maps to the offline message', () async {
      api.dio.httpClientAdapter = _Adapter((_) => throw DioException(
            requestOptions: RequestOptions(path: '/transactions'),
            type: DioExceptionType.connectionError,
          ));

      await expectLater(
        api.request<dynamic>(() => api.dio.get('/transactions')),
        throwsA(isA<AppException>().having(
          (error) => error.message,
          'message',
          'Tidak dapat terhubung ke server. Periksa koneksi Anda.',
        )),
      );
    });

    test('timeout maps to the slow server message', () async {
      api.dio.httpClientAdapter = _Adapter((options) => throw DioException(
            requestOptions: options,
            type: DioExceptionType.receiveTimeout,
          ));

      await expectLater(
        api.request<dynamic>(() => api.dio.get('/transactions')),
        throwsA(isA<AppException>().having(
          (error) => error.message,
          'message',
          'Server terlalu lama merespons.',
        )),
      );
    });

    for (final status in [401, 403, 500]) {
      test('HTTP $status maps correctly and sends Bearer token', () async {
        RequestOptions? captured;
        api.dio.httpClientAdapter = _Adapter((options) {
          captured = options;
          return _jsonResponse(status, {'detail': 'server response'});
        });

        await expectLater(
          api.request<dynamic>(() => api.dio.get('/transactions')),
          throwsA(isA<AppException>().having(
            (error) => error.statusCode,
            'statusCode',
            status,
          )),
        );
        expect(captured?.headers['Authorization'], 'Bearer test-jwt');
      });
    }

    test('malformed JSON maps to unreadable server data', () async {
      api.dio.httpClientAdapter = _Adapter((_) => ResponseBody.fromString(
            '{not json',
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json']
            },
          ));

      await expectLater(
        api.request<dynamic>(() => api.dio.get('/transactions')),
        throwsA(isA<AppException>().having(
          (error) => error.message,
          'message',
          'Data dari server tidak dapat dibaca.',
        )),
      );
    });
  });
}

ResponseBody _jsonResponse(int status, Object body) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json']
      },
    );

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final ResponseBody Function(RequestOptions options) respond;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

class _MemoryTokens extends TokenStorage {
  _MemoryTokens(this.value);
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String token) async => value = token;

  @override
  Future<void> clear() async => value = null;
}
