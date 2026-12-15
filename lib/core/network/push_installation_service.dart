import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_endpoints.dart';

/// Firebase registration and session restoration can finish in either order.
class PushInstallationService {
  PushInstallationService(this._dio);

  final Dio _dio;
  String? _installationId;
  String? _userId;
  Future<void> _pending = Future.value();

  Future<void> onRegistered(String id) {
    _installationId = id;
    return _sync();
  }

  Future<void> onSession(String? userId) {
    _userId = userId;
    return _sync();
  }

  Future<void> _sync() {
    final id = _installationId;
    final user = _userId;
    if (id == null || id.isEmpty || user == null) return Future.value();
    return _pending = _pending.then((_) async {
      if (_userId != user || _installationId != id) return;
      await _send('PUT', id);
    });
  }

  Future<void> beforeLogout() async {
    _userId = null;
    final id = _installationId;
    if (id == null) return;
    // Finish an in-flight registration before removing the device.
    await _pending;
    await _send('DELETE', id);
  }

  Future<void> _send(String method, String id) async {
    try {
      // Both endpoints return 204 without a JSON body.
      await _dio.request<void>(
        ApiEndpoints.pushInstallations,
        options: Options(method: method),
        data: {'installationId': id},
      );
      debugPrint('Push installation $method succeeded');
    } on DioException catch (error) {
      debugPrint(
        'Push installation $method failed: ${error.response?.statusCode ?? error.type}',
      );
    }
  }
}
