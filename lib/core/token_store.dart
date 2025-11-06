import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import './constants/env.dart';

class TokenStore {
  final _storage = const FlutterSecureStorage();

  Future<void> save(String token) =>
      _storage.write(key: Env.tokenKey, value: token);
  Future<String?> read() => _storage.read(key: Env.tokenKey);
  Future<void> clear() => _storage.delete(key: Env.tokenKey);
}
