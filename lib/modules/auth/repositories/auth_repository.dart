import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthRepository {
  static const _kToken = 'auth_access_token'; // << use sempre esta key
  final FlutterSecureStorage _s = const FlutterSecureStorage();

  Future<void> saveToken(String token) async {
    await _s.write(key: _kToken, value: token);
  }

  Future<String?> getToken() async {
    return _s.read(key: _kToken);
  }

  Future<void> clearToken() async {
    await _s.delete(key: _kToken);
  }

  Future<bool> isLoggedIn() async {
    final t = await getToken();
    return t != null && t.isNotEmpty;
  }
}
