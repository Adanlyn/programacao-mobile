import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/constants/env.dart';

abstract class TokenStorage {
  Future<void> saveToken(String token);
  Future<String?> readToken();
  Future<void> deleteToken();
}

class SecureTokenStorage implements TokenStorage {
  final FlutterSecureStorage _storage;

  SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  @override
  Future<void> saveToken(String token) async {
    await _storage.write(key: Env.tokenKey, value: token);
  }

  @override
  Future<String?> readToken() async {
    return _storage.read(key: Env.tokenKey);
  }

  @override
  Future<void> deleteToken() async {
    await _storage.delete(key: Env.tokenKey);
  }
}
