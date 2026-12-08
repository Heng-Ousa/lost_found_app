import 'package:flutter_test/flutter_test.dart';
import 'package:l_f_app/core/network/api_client.dart';
import 'package:l_f_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:l_f_app/features/auth/data/models/login_request_model.dart';
import 'package:mocktail/mocktail.dart';

class _Api extends Mock implements ApiClient {}

void main() {
  test(
    'Google mobile login exchanges the ID token for an app session',
    () async {
      final api = _Api();
      final remote = AuthRemoteDataSourceImpl(api);
      when(
        () => api.post('/api/auth/google/mobile', data: any(named: 'data')),
      ).thenAnswer(
        (_) async => {
          'data': {
            'accessToken': 'app-access',
            'refreshToken': 'app-refresh',
            'user': {'id': '123', 'name': 'Test', 'email': 'test@example.com'},
          },
        },
      );

      final session = await remote.loginWithGoogle('google-id-token');
      final body = verify(
        () => api.post(
          '/api/auth/google/mobile',
          data: captureAny(named: 'data'),
        ),
      ).captured.single;
      expect(body, {'idToken': 'google-id-token'});
      expect(session.accessToken, 'app-access');
      expect(session.refreshToken, 'app-refresh');
      expect(session.user.id, '123');
    },
  );

  test('login and profile decode Spring response envelopes', () async {
    final api = _Api();
    final remote = AuthRemoteDataSourceImpl(api);
    final user = {
      'id': 'user-id',
      'name': 'Heak',
      'email': 'heak@example.com',
      'profilePhotoUrl': '/photo.jpg',
    };
    when(
      () => api.post('/api/auth/login', data: any(named: 'data')),
    ).thenAnswer(
      (_) async => {
        'success': true,
        'data': {
          'accessToken': 'access',
          'refreshToken': 'refresh',
          'user': user,
        },
      },
    );
    when(
      () => api.get('/api/users/me'),
    ).thenAnswer((_) async => {'success': true, 'data': user});

    final session = await remote.login(
      const LoginRequestModel(email: 'heak@example.com', password: 'password'),
    );
    expect(session.accessToken, 'access');
    expect(session.refreshToken, 'refresh');
    expect((await remote.getCurrentUser()).avatar, '/photo.jpg');
  });

  test(
    'recovery sends the trimmed email and accepts a null data payload',
    () async {
      final api = _Api();
      final remote = AuthRemoteDataSourceImpl(api);
      when(
        () => api.post('/api/auth/forgot-password', data: any(named: 'data')),
      ).thenAnswer((_) async => {'success': true, 'data': null});
      await remote.requestPasswordReset(' heak@example.com ');
      final body = verify(
        () => api.post(
          '/api/auth/forgot-password',
          data: captureAny(named: 'data'),
        ),
      ).captured.single;
      expect(body, {'email': 'heak@example.com'});
    },
  );
}
