import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l_f_app/core/network/auth_interceptor.dart';
import 'package:l_f_app/core/storage/secure_storage_service.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements SecureStorageService {}

class _Adapter implements HttpClientAdapter {
  int rotations = 0;
  int retries = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? body,
    Future<void>? cancelFuture,
  ) async {
    var status = 200;
    var data = <String, dynamic>{};
    if (options.path == '/api/auth/refresh') {
      expect(options.data, {'refreshToken': 'old-refresh'});
      expect(options.headers['Authorization'], isNull);
      rotations++;
      data = {'accessToken': 'new-access', 'refreshToken': 'new-refresh'};
    } else if (options.headers['Authorization'] == 'Bearer new-access') {
      retries++;
    } else {
      status = 401;
    }
    return ResponseBody.fromString(
      jsonEncode({'data': data}),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test(
    'two expired requests rotate once and both retry with the new bearer',
    () async {
      final storage = _Storage();
      var access = 'old-access';
      var refresh = 'old-refresh';
      when(() => storage.accessToken).thenAnswer((_) async => access);
      when(() => storage.refreshToken).thenAnswer((_) async => refresh);
      when(
        () => storage.saveTokens(access: 'new-access', refresh: 'new-refresh'),
      ).thenAnswer((_) async {
        access = 'new-access';
        refresh = 'new-refresh';
      });
      final adapter = _Adapter();
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:8080'))
        ..httpClientAdapter = adapter;
      dio.interceptors.add(AuthInterceptor(dio, storage));
      addTearDown(dio.close);

      final responses = await Future.wait([
        dio.get('/api/users/me'),
        dio.get('/api/users/me'),
      ]).timeout(const Duration(seconds: 5));
      expect(responses.map((response) => response.statusCode), [200, 200]);
      expect(adapter.rotations, 1);
      expect(adapter.retries, 2);
    },
  );
}
