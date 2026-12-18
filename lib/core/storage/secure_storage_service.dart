
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/storage_keys.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService(this._storage);

  Future<void> saveToken(String token) async {
    await _storage.write(
      key: StorageKeys.authToken,
      value: token,
    );
  }

  Future<String?> getToken() async {
    return await _storage.read(
      key: StorageKeys.authToken,
    );
  }

  Future<void> deleteToken() async {
    await _storage.delete(
      key: StorageKeys.authToken,
    );
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
