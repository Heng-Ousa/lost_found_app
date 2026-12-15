import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l_f_app/core/network/push_installation_service.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart' hide Response;
import 'package:l_f_app/app/bindings/global_binding.dart';
import 'package:l_f_app/core/storage/local_storage_service.dart';
import 'package:l_f_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements LocalStorageService {}

void main() {
  testWidgets('startup shares the push service with the session controller', (
    tester,
  ) async {
    addTearDown(Get.reset);
    dotenv.testLoad(fileInput: 'BASE_URL=http://127.0.0.1:8080');
    Get.put<LocalStorageService>(_Storage());
    GlobalBinding().dependencies();
    expect(
      Get.find<AuthController>().push,
      same(Get.find<PushInstallationService>()),
    );
  });
  late PushInstallationService push;
  late List<RequestOptions> requests;
  setUp(() {
    requests = [];
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          handler.resolve(
            Response<void>(requestOptions: options, statusCode: 204),
          );
        },
      ),
    );
    push = PushInstallationService(dio);
  });

  test('FCM before login waits for a session and handles 204', () async {
    await push.onRegistered('phone');
    expect(requests, isEmpty);
    await push.onSession('alice');
    expect(requests.single.method, 'PUT');
    expect(requests.single.path, '/api/users/me/push-installations');
    expect(requests.single.data, {'installationId': 'phone'});
  });

  test('restored session waits for Firebase and handles a new ID', () async {
    await push.onSession('alice');
    expect(requests, isEmpty);
    await push.onRegistered('one');
    await push.onRegistered('two');
    expect(requests.last.data, {'installationId': 'two'});
    await push.beforeLogout();
    expect(requests.last.method, 'DELETE');
    expect(requests.last.data, {'installationId': 'two'});
    await push.onRegistered('three');
    expect(requests.length, 3);
    await push.onSession('bob');
    expect(requests.last.method, 'PUT');
    expect(requests.last.data, {'installationId': 'three'});
  });

  test('offline registration does not break login or logout', () async {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(DioException(requestOptions: options));
        },
      ),
    );
    final offline = PushInstallationService(dio);
    await offline.onRegistered('phone');
    await offline.onSession('alice');
    await offline.beforeLogout();
  });
}
