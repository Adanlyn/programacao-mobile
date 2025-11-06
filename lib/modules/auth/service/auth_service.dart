// lib/modules/auth/services/auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../core/constants/env.dart';
import '../../../core/exceptions/app_exceptions.dart';
import '../models/auth_models.dart';

class AuthService {
  final http.Client _http;

  AuthService({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  Uri _loginUri() => Uri.parse('${Env.baseUrl}${Env.loginEndpoint}');

  Future<AuthResponse> login(LoginRequest data) async {
    try {
      final resp = await _http
          .post(
            _loginUri(),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(data.toJson()),
          )
          .timeout(Duration(seconds: Env.requestTimeout));

      if (resp.statusCode == 200) {
        final map = jsonDecode(resp.body) as Map<String, dynamic>;

        // valida formato novo: accessToken/refreshToken
        final at = map['accessToken'];
        final rt = map['refreshToken'];
        if (at is! String || at.isEmpty || rt is! String || rt.isEmpty) {
          throw ApiException(
            'Resposta sem tokens',
            statusCode: resp.statusCode,
          );
        }
        return AuthResponse.fromJson(map);
      }

      if (resp.statusCode == 401) {
        final msg = _extractMessage(resp.body) ?? 'Credenciais inválidas';
        throw UnauthorizedException(msg);
      }

      final msg = _extractMessage(resp.body) ?? 'Erro ${resp.statusCode}';
      throw ApiException(msg, statusCode: resp.statusCode);
    } on UnauthorizedException {
      rethrow;
    } on ApiException {
      rethrow;
    } on Exception catch (e) {
      throw NetworkException('Falha de rede: ${e.toString()}');
    }
  }

  String? _extractMessage(String body) {
    try {
      final map = jsonDecode(body);
      if (map is Map && map['message'] is String)
        return map['message'] as String;
    } catch (_) {}
    return null;
  }
}
