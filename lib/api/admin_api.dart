import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class AdminAuthResponse {
  final String token;
  final Map<String, dynamic> user;

  const AdminAuthResponse({required this.token, required this.user});
}

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  ApiException({this.statusCode, required this.message});

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, message: $message)';
}

class AdminApiClient {
  AdminApiClient({String? baseUrl, http.Client? client})
    : baseUrl = baseUrl ?? 'https://gatepass.pkbhai.com/api/v1',
      _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Future<AdminAuthResponse> loginAdmin({
    required String email,
    required String password,
  }) async {
    final data = await _post(
      '/auth/admin/login',
      body: {'email': email, 'password': password},
    );
    final token = (data['token'] ?? '').toString();
    final user = _asMap(data['user']);
    return AdminAuthResponse(token: token, user: user);
  }

  Future<Map<String, dynamic>> fetchMe({required String token}) async {
    // Admin profile endpoint returns an envelope: { user: {...}, abilities: [...] }
    final data = await _get('/admin/me', token: token);
    if (data is Map && data['user'] != null) {
      return _asMap(data['user']);
    }
    return _asMap(data);
  }

  Future<List<Map<String, dynamic>>> fetchResidents({String? token}) async {
    final path = token == null || token.isEmpty
        ? '/public/residents'
        : '/admin/residents';
    final raw = await _get(path, token: token);
    return _extractList(raw, fallbackKey: 'residents');
  }

  Future<List<Map<String, dynamic>>> fetchGuards({String? token}) async {
    final path = token == null || token.isEmpty
        ? '/public/guards'
        : '/admin/guards';
    final raw = await _get(path, token: token);
    return _extractList(raw, fallbackKey: 'guards');
  }

  Future<List<Map<String, dynamic>>> fetchPasses({String? token}) async {
    final path = token == null || token.isEmpty
        ? '/public/passes'
        : '/admin/passes';
    final raw = await _get(path, token: token);
    return _extractList(raw, fallbackKey: 'passes');
  }

  Future<List<Map<String, dynamic>>> fetchLogs({String? token}) async {
    final path = token == null || token.isEmpty
        ? '/public/logs'
        : '/admin/logs';
    final raw = await _get(path, token: token);
    return _extractList(raw, fallbackKey: 'logs');
  }

  Future<Map<String, dynamic>> createResident({
    required Map<String, dynamic> payload,
    required String token,
  }) async {
    final res = await _post('/admin/residents', body: payload, token: token);
    return _asMap(res);
  }

  Future<Map<String, dynamic>> updateResident({
    required String id,
    required Map<String, dynamic> payload,
    required String token,
  }) async {
    final res = await _put('/admin/residents/$id', body: payload, token: token);
    return _asMap(res);
  }

  Future<void> deleteResident({
    required String id,
    required String token,
  }) async {
    await _delete('/admin/residents/$id', token: token);
  }

  Future<Map<String, dynamic>> createGuard({
    required Map<String, dynamic> payload,
    required String token,
  }) async {
    final res = await _post('/admin/guards', body: payload, token: token);
    return _asMap(res);
  }

  Future<Map<String, dynamic>> updateGuard({
    required String id,
    required Map<String, dynamic> payload,
    required String token,
  }) async {
    final res = await _put('/admin/guards/$id', body: payload, token: token);
    return _asMap(res);
  }

  Future<void> deleteGuard({required String id, required String token}) async {
    await _delete('/admin/guards/$id', token: token);
  }

  Future<Map<String, dynamic>> createPass({
    required Map<String, dynamic> payload,
    required String token,
  }) async {
    final res = await _post('/admin/passes', body: payload, token: token);
    return _asMap(res);
  }

  Future<Map<String, dynamic>> updatePass({
    required String id,
    required Map<String, dynamic> payload,
    required String token,
  }) async {
    final res = await _put('/admin/passes/$id', body: payload, token: token);
    return _asMap(res);
  }

  Future<void> deletePass({required String id, required String token}) async {
    await _delete('/admin/passes/$id', token: token);
  }

  Future<Map<String, dynamic>> checkInPass({
    required String id,
    required String token,
  }) async {
    final res = await _post('/admin/passes/$id/check-in', token: token);
    return _asMap(res);
  }

  Future<Map<String, dynamic>> checkOutPass({
    required String id,
    required String token,
  }) async {
    final res = await _post('/admin/passes/$id/check-out', token: token);
    return _asMap(res);
  }

  Future<Map<String, dynamic>> updateAdminProfile({
    required Map<String, dynamic> payload,
    required String token,
  }) async {
    // Backend route: PUT|PATCH /api/v1/admin/profile
    try {
      final res = await _patch('/admin/profile', body: payload, token: token);
      if (res is Map && res['user'] != null) return _asMap(res['user']);
      return _asMap(res);
    } on ApiException catch (e) {
      // Some servers may not accept PATCH; fallback to PUT.
      if (e.statusCode == 405) {
        final res = await _put('/admin/profile', body: payload, token: token);
        if (res is Map && res['user'] != null) return _asMap(res['user']);
        return _asMap(res);
      }
      rethrow;
    }
  }

  Future<dynamic> _get(String path, {String? token}) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _client
        .get(uri, headers: _headers(token))
        .timeout(const Duration(seconds: 12));
    _throwIfNeeded(response);
    return _decodeBody(response);
  }

  Future<dynamic> _post(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _client
        .post(uri, headers: _headers(token), body: jsonEncode(body ?? {}))
        .timeout(const Duration(seconds: 12));
    _throwIfNeeded(response);
    return _decodeBody(response);
  }

  Future<dynamic> _put(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _client
        .put(uri, headers: _headers(token), body: jsonEncode(body ?? {}))
        .timeout(const Duration(seconds: 12));
    _throwIfNeeded(response);
    return _decodeBody(response);
  }

  Future<dynamic> _patch(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _client
        .patch(uri, headers: _headers(token), body: jsonEncode(body ?? {}))
        .timeout(const Duration(seconds: 12));
    _throwIfNeeded(response);
    return _decodeBody(response);
  }

  Future<void> _delete(String path, {String? token}) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _client
        .delete(uri, headers: _headers(token))
        .timeout(const Duration(seconds: 12));
    _throwIfNeeded(response);
  }

  Map<String, String> _headers(String? token) {
    return {
      HttpHeaders.acceptHeader: 'application/json',
      HttpHeaders.contentTypeHeader: 'application/json',
      if (token != null && token.isNotEmpty)
        HttpHeaders.authorizationHeader: 'Bearer $token',
    };
  }

  dynamic _decodeBody(http.Response response) {
    if (response.body.isEmpty) return {};
    return json.decode(response.body);
  }

  void _throwIfNeeded(http.Response response) {
    final status = response.statusCode;
    if (status >= 200 && status < 300) return;

    String message = 'Request failed';
    try {
      final data = json.decode(response.body);
      if (data is Map && data['message'] is String) {
        message = data['message'];
      }
    } catch (_) {
      // ignore parsing errors
    }

    throw ApiException(statusCode: status, message: message);
  }

  List<Map<String, dynamic>> _extractList(dynamic raw, {String? fallbackKey}) {
    if (raw is List) {
      return raw.map(_asMap).toList();
    }

    if (raw is Map<String, dynamic>) {
      if (raw['data'] is List) {
        return (raw['data'] as List).map(_asMap).toList();
      }

      if (fallbackKey != null && raw[fallbackKey] is List) {
        return (raw[fallbackKey] as List).map(_asMap).toList();
      }
    }

    return <Map<String, dynamic>>[];
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, val) => MapEntry(key.toString(), val));
    }
    return <String, dynamic>{};
  }
}
