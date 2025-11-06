// lib/shared/services/api_client.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../../core/constants/env.dart';
import '../../core/exceptions/app_exceptions.dart';
import '../../modules/auth/repositories/auth_repository.dart';

typedef Json = Map<String, dynamic>;

class ApiClient extends http.BaseClient {
  final http.Client _inner;
  final AuthRepository _authRepo;
  final int _timeoutSec;

  ApiClient({
    http.Client? inner,
    AuthRepository? authRepository,
    int? timeoutSeconds,
  }) : _inner = inner ?? http.Client(),
       _authRepo = authRepository ?? AuthRepository(),
       _timeoutSec = timeoutSeconds ?? Env.requestTimeout;

  // ================== Helpers públicos ==================
  Future<Json> getJson(
    String path, {
    Map<String, String>? query,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, query);
    final mergedHeaders = {..._defaultHeaders(), ...?headers};

    final streamed = await _sendRequest(
      () => send(_buildRequest('GET', uri, mergedHeaders, null)),
    );

    final resp = await http.Response.fromStream(
      streamed,
    ).timeout(Duration(seconds: _timeoutSec));

    return _decodeJsonOrThrow(resp);
  }

  Future<Json> postJson(
    String path, {
    Map<String, String>? query,
    Object? body,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, query);
    final mergedHeaders = {..._defaultHeaders(), ...?headers};
    final payload = body is String ? body : jsonEncode(body);

    final streamed = await _sendRequest(
      () => send(_buildRequest('POST', uri, mergedHeaders, payload)),
    );

    final resp = await http.Response.fromStream(
      streamed,
    ).timeout(Duration(seconds: _timeoutSec));

    return _decodeJsonOrThrow(resp);
  }

  Future<Json> putJson(
    String path, {
    Map<String, String>? query,
    Object? body,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, query);
    final mergedHeaders = {..._defaultHeaders(), ...?headers};
    final payload = body is String ? body : jsonEncode(body);

    final streamed = await _sendRequest(
      () => send(_buildRequest('PUT', uri, mergedHeaders, payload)),
    );

    final resp = await http.Response.fromStream(
      streamed,
    ).timeout(Duration(seconds: _timeoutSec));

    return _decodeJsonOrThrow(resp);
  }

  Future<Json> patchJson(
    String path, {
    Map<String, String>? query,
    Object? body,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, query);
    final mergedHeaders = {..._defaultHeaders(), ...?headers};
    final payload = body is String ? body : jsonEncode(body);

    final streamed = await _sendRequest(
      () => send(_buildRequest('PATCH', uri, mergedHeaders, payload)),
    );

    final resp = await http.Response.fromStream(
      streamed,
    ).timeout(Duration(seconds: _timeoutSec));

    return _decodeJsonOrThrow(resp);
  }

  Future<void> deleteJson(
    String path, {
    Map<String, String>? query,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, query);
    final mergedHeaders = {..._defaultHeaders(), ...?headers};

    final streamed = await _sendRequest(
      () => send(_buildRequest('DELETE', uri, mergedHeaders, null)),
    );

    final resp = await http.Response.fromStream(
      streamed,
    ).timeout(Duration(seconds: _timeoutSec));

    if (resp.statusCode >= 400) _decodeJsonOrThrow(resp);
  }

  // ================== BaseClient override ==================
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    // Merge SEM mutar mapas const; depois aplica no request (que é mutável)
    final isLogin = request.url.path.endsWith('/user/login');
    final merged = {..._defaultHeaders(), ...request.headers};

    if (!isLogin) {
      final token = await _authRepo.getToken();
      if (token != null && token.isNotEmpty) {
        merged['Authorization'] = 'Bearer $token';
      }
    }

    request.headers
      ..clear()
      ..addAll(merged);

    try {
      return await _inner.send(request);
    } on TimeoutException {
      throw NetworkException('Timeout de rede.');
    } on SocketException {
      throw NetworkException('Sem conexão com a internet.');
    } on HandshakeException {
      throw NetworkException('Falha de TLS/SSL.');
    } on Exception catch (e) {
      throw NetworkException('Falha de rede: $e');
    }
  }

  // ================== Internos ==================
  http.Request _buildRequest(
    String method,
    Uri uri,
    Map<String, String> headers,
    String? body,
  ) {
    final req = http.Request(method, uri)..headers.addAll(headers);
    if (body != null) req.body = body;
    return req;
  }

  Future<http.StreamedResponse> _sendRequest(
    Future<http.StreamedResponse> Function() fn,
  ) async {
    // ponto único para adicionar lógica de retry/refresh no futuro
    final resp = await fn();
    // retry-after/5xx poderiam ser tratados aqui se quiser evoluir
    return resp;
  }

  Uri _buildUri(String path, Map<String, String>? query) {
    final clean = path.startsWith('/') ? path : '/$path';
    return Uri.parse('${Env.baseUrl}$clean').replace(queryParameters: query);
  }

  // **IMPORTANTE**: mutável (sem const) para evitar "unmodifiable map"
  Map<String, String> _defaultHeaders() => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  Json _decodeJsonOrThrow(http.Response resp) {
    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      if (resp.body.isEmpty) return {};
      final decoded = jsonDecode(resp.body);
      if (decoded is Map<String, dynamic>) return decoded;
      return {'data': decoded};
    }

    if (resp.statusCode == 401) {
      final msg = _extractMessage(resp.body) ?? 'Não autorizado (401)';
      throw UnauthorizedException(msg);
    }
    if (resp.statusCode == 404) {
      throw ApiException('Recurso não encontrado (404)', statusCode: 404);
    }
    if (resp.statusCode == 429) {
      throw ApiException('Muitas requisições (429).', statusCode: 429);
    }

    final msg = _extractMessage(resp.body) ?? 'Erro ${resp.statusCode}';
    throw ApiException(msg, statusCode: resp.statusCode);
  }

  String? _extractMessage(String body) {
    try {
      final map = jsonDecode(body);
      if (map is Map && map['message'] is String)
        return map['message'] as String;
      if (map is Map && map['error'] is String) return map['error'] as String;
    } catch (_) {}
    return null;
  }
}
