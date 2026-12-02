import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:l_f_app/core/storage/secure_storage_service.dart';
import 'package:l_f_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:l_f_app/features/auth/data/models/auth_response_model.dart';
import 'package:l_f_app/features/auth/data/models/login_request_model.dart';
import 'package:l_f_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:l_f_app/features/auth/domain/entities/user_entity.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class _MockSecureStorageService extends Mock implements SecureStorageService {}

class _FakeLoginRequestModel extends Fake implements LoginRequestModel {}

void main() {
  setUpAll(() => registerFallbackValue(_FakeLoginRequestModel()));

  test(
    'login persists tokens and the returned user profile securely',
    () async {
      final remote = _MockAuthRemoteDataSource();
      final storage = _MockSecureStorageService();
      const user = UserModel(
        id: 'user-id',
        name: 'Avery User',
        email: 'avery@example.com',
        avatar: 'https://example.com/avatar.png',
      );
      when(() => remote.login(any())).thenAnswer(
        (_) async => const AuthResponseModel(
          accessToken: 'access-token',
          refreshToken: 'refresh-token',
          user: user,
        ),
      );
      when(
        () => storage.saveTokens(
          access: 'access-token',
          refresh: 'refresh-token',
        ),
      ).thenAnswer((_) async {});
      when(() => storage.saveCachedUser(any())).thenAnswer((_) async {});

      final repository = AuthRepositoryImpl(remote, storage);
      final result = await repository.login('avery@example.com', 'password');

      expect(result.fold<UserEntity?>((_) => null, (value) => value), user);
      verify(
        () => storage.saveTokens(
          access: 'access-token',
          refresh: 'refresh-token',
        ),
      ).called(1);
      final cachedJson =
          verify(() => storage.saveCachedUser(captureAny())).captured.single
              as String;
      expect(jsonDecode(cachedJson), {
        'id': user.id,
        'name': user.name,
        'email': user.email,
        'avatar': user.avatar,
      });
    },
  );

  test(
    'logout clears the saved session even if the server is unavailable',
    () async {
      final remote = _MockAuthRemoteDataSource();
      final storage = _MockSecureStorageService();
      when(() => remote.logout()).thenThrow(Exception('offline'));
      when(() => storage.clear()).thenAnswer((_) async {});

      final repository = AuthRepositoryImpl(remote, storage);
      final result = await repository.logout();

      expect(result.fold((_) => false, (_) => true), isTrue);
      verify(() => storage.clear()).called(1);
    },
  );
}
