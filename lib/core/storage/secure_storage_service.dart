import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/storage_keys.dart';

class SecureStorageService {
  final _storage = const FlutterSecureStorage();

  Future<void> saveTokens({required String access, String? refresh}) async {
    await _storage.write(key: StorageKeys.accessToken, value: access);
    if (refresh != null) {
      await _storage.write(key: StorageKeys.refreshToken, value: refresh);
    }
  }

  Future<String?> get accessToken =>
      _storage.read(key: StorageKeys.accessToken);
  Future<String?> get refreshToken =>
      _storage.read(key: StorageKeys.refreshToken);

  Future<void> saveCachedUser(String userJson) =>
      _storage.write(key: StorageKeys.cachedUser, value: userJson);

  Future<String?> get cachedUser => _storage.read(key: StorageKeys.cachedUser);

  Future<void> clear() => _storage.deleteAll();
}
