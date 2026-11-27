import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import '../config.dart';
import 'models.dart';

class TokenStore {
  static const _key = 'cartwise.session.token';
  static String? _memory;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> read() async {
    if (_memory != null) return _memory;
    try {
      _memory = await _storage.read(key: _key);
    } catch (_) {
      // Web without a secure context, or a platform without the plugin.
    }
    return _memory;
  }

  Future<void> write(String token) async {
    _memory = token;
    try {
      await _storage.write(key: _key, value: token);
    } catch (_) {
      // memory fallback
    }
  }

  Future<void> clear() async {
    _memory = null;
    try {
      await _storage.delete(key: _key);
    } catch (_) {
      // ignore
    }
  }
}

class ApiClient {
  ApiClient({required String baseUrl, TokenStore? tokenStore})
      : _tokenStore = tokenStore ?? TokenStore(),
        _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 40),
            sendTimeout: const Duration(seconds: 40),
            headers: const {'accept': 'application/json'},
            validateStatus: (status) => status != null && status < 500,
          ),
        ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStore.read();
          if (token != null) options.headers['authorization'] = 'Bearer $token';
          options.headers['x-app-version'] = AppConfig.appVersion;
          options.headers['x-request-id'] = const Uuid().v7();
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenStore _tokenStore;

  String get baseUrl => _dio.options.baseUrl;
  TokenStore get tokens => _tokenStore;

  ApiException _error(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final response = error.response;
      if (response != null) {
        final data = response.data;
        if (data is Map && data['error'] is Map) {
          final e = (data['error'] as Map).cast<String, dynamic>();
          return ApiException(
            response.statusCode,
            e['code'] as String? ?? 'server_error',
            e['message'] as String? ?? 'Something went wrong',
            (e['details'] as Map?)?.cast<String, dynamic>(),
          );
        }
        return ApiException(
          response.statusCode,
          'server_error',
          'Request failed (${response.statusCode})',
        );
      }
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ApiException(null, 'timeout', 'The connection timed out');
        case DioExceptionType.connectionError:
          return ApiException(null, 'network', 'You appear to be offline');
        default:
          return ApiException(null, 'network', error.message ?? 'Network error');
      }
    }
    return ApiException(null, 'unknown', error.toString());
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: (options ?? Options()).copyWith(method: method),
      );
      if (response.statusCode == 204) return const {};
      final data = response.data;
      if (data is Map) return data.cast<String, dynamic>();
      if (data is String && data.isNotEmpty) {
        final decoded = jsonDecode(data);
        if (decoded is Map) return decoded.cast<String, dynamic>();
      }
      return const {};
    } catch (e) {
      throw _error(e);
    }
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) =>
      _request('GET', path, query: query);

  Future<Map<String, dynamic>> post(String path, {Object? body}) =>
      _request('POST', path, body: body);

  Future<Map<String, dynamic>> put(String path, {Object? body}) =>
      _request('PUT', path, body: body);

  Future<Map<String, dynamic>> patch(String path, {Object? body}) =>
      _request('PATCH', path, body: body);

  Future<void> delete(String path, {Object? body}) async {
    await _request('DELETE', path, body: body);
  }

  // ───────── auth ─────────
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final data = await post('/api/v1/auth/register', body: {
      'email': email,
      'password': password,
      'displayName': displayName,
    });
    final session = data['session'] as Map<String, dynamic>?;
    final token = session?['token'] as String?;
    if (token != null) await _tokenStore.write(token);
    return data;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final data = await post('/api/v1/auth/login', body: {
      'email': email,
      'password': password,
      'deviceLabel': kIsWeb ? 'Web browser' : defaultTargetPlatform.name,
      'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
    });
    final session = data['session'] as Map<String, dynamic>?;
    final token = session?['token'] as String?;
    if (token != null) await _tokenStore.write(token);
    return data;
  }

  Future<void> logout() async {
    try {
      await post('/api/v1/auth/logout');
    } finally {
      await _tokenStore.clear();
    }
  }

  Future<void> verifyEmail(String token) =>
      post('/api/v1/auth/verify-email', body: {'token': token});

  Future<void> forgotPassword(String email) =>
      post('/api/v1/auth/forgot', body: {'email': email});

  Future<void> resetPassword(String token, String newPassword) =>
      post('/api/v1/auth/reset', body: {'token': token, 'newPassword': newPassword});

  // ───────── me ─────────
  Future<Map<String, dynamic>> me() => get('/api/v1/me');

  Future<Map<String, dynamic>> patchMe({
    String? displayName,
    String? locale,
  }) =>
      patch('/api/v1/me', body: {
        'displayName': ?displayName,
        'locale': ?locale,
      });

  Future<void> changePassword(String current, String next) =>
      post('/api/v1/me/password', body: {'current': current, 'new': next});

  Future<List<Map<String, dynamic>>> sessions() async {
    final data = await get('/api/v1/me/sessions');
    return ((data['sessions'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<void> revokeSession(String id) => delete('/api/v1/me/sessions/$id');

  Future<Uint8List> exportMe() => _download('/api/v1/me/export');

  Future<void> deleteAccount() => delete('/api/v1/me');

  // ───────── houses ─────────
  Future<Map<String, dynamic>> createHouse({
    required String name,
    required String countryCode,
    required int cityGeonameId,
    String? language,
    Map<String, int>? profile,
    List<String>? diet,
  }) =>
      post('/api/v1/houses', body: {
        'name': name,
        'countryCode': countryCode,
        'cityGeonameId': cityGeonameId,
        'language': ?language,
        'profile': ?profile,
        'diet': ?diet,
      });

  Future<Map<String, dynamic>> joinPreview(String code) =>
      get('/api/v1/houses/join-preview', query: {'code': code});

  Future<Map<String, dynamic>> joinHouse(String code) =>
      post('/api/v1/houses/join', body: {'code': code});

  Future<Map<String, dynamic>> house(String id) => get('/api/v1/houses/$id');

  Future<Map<String, dynamic>> patchHouse(
    String id, {
    String? name,
    String? language,
    Map<String, int>? profile,
    List<String>? diet,
    Map<String, dynamic>? settings,
  }) =>
      patch('/api/v1/houses/$id', body: {
        'name': ?name,
        'language': ?language,
        'profile': ?profile,
        'diet': ?diet,
        'settings': ?settings,
      });

  Future<Map<String, dynamic>> changeLocation(
    String id, {
    required String countryCode,
    required int cityGeonameId,
  }) =>
      post('/api/v1/houses/$id/location', body: {
        'countryCode': countryCode,
        'cityGeonameId': cityGeonameId,
      });

  Future<void> deleteHouse(String id, String confirmName) =>
      delete('/api/v1/houses/$id', body: {'confirmName': confirmName});

  Future<Map<String, dynamic>> regenerateInvite(String id) =>
      post('/api/v1/houses/$id/invites', body: {'regenerate': true});

  Future<List<Map<String, dynamic>>> invites(String id) async {
    final data = await get('/api/v1/houses/$id/invites');
    return ((data['invites'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<void> removeMember(String houseId, String userId) =>
      delete('/api/v1/houses/$houseId/members/$userId');

  Future<void> transferOwnership(String houseId, String userId) =>
      post('/api/v1/houses/$houseId/transfer', body: {'toUserId': userId});

  Future<Uint8List> exportHouse(String houseId, {String format = 'json'}) =>
      _download('/api/v1/houses/$houseId/export', query: {'format': format});

  // ───────── AI ─────────
  Future<Map<String, dynamic>> setAiKey(String houseId, String apiKey) =>
      put('/api/v1/houses/$houseId/ai-key', body: {'apiKey': apiKey});

  Future<void> removeAiKey(String houseId) => delete('/api/v1/houses/$houseId/ai-key');

  Future<AiStatus> aiStatus(String houseId) async =>
      AiStatus.fromJson(await get('/api/v1/houses/$houseId/ai-status'));

  Future<Map<String, dynamic>> patchAiSettings(
    String houseId, {
    double? monthlyBudgetUsd,
    bool? photos,
    bool? prices,
    bool? altHints,
    bool? aiAutocomplete,
  }) =>
      patch('/api/v1/houses/$houseId/ai-settings', body: {
        'monthlyBudgetUsd': ?monthlyBudgetUsd,
        'photos': ?photos,
        'prices': ?prices,
        'altHints': ?altHints,
        'aiAutocomplete': ?aiAutocomplete,
      });

  // ───────── sync ─────────
  Future<SyncResult> sync(
    String houseId, {
    String? cursor,
    required List<Map<String, dynamic>> mutations,
  }) async {
    final data = await post('/api/v1/houses/$houseId/sync', body: {
      'cursor': cursor,
      'schema': AppConfig.dataSchemaVersion,
      'mutations': mutations,
    });
    return SyncResult(
      cursor: data['cursor']?.toString() ?? cursor ?? '0',
      hasMore: data['hasMore'] as bool? ?? false,
      applied: ((data['applied'] as List?) ?? const []).cast<String>(),
      rejected: ((data['rejected'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => RejectedMutation(
                id: e['id']?.toString() ?? '',
                code: e['code']?.toString() ?? 'validation',
                message: e['message']?.toString() ?? '',
              ))
          .toList(),
      changes: ((data['changes'] as Map?) ?? const {}).cast<String, dynamic>(),
    );
  }

  Future<String> websocketUrl(String houseId) async {
    final data = await post('/api/v1/houses/$houseId/ws-ticket');
    final ticket = data['ticket'] as String;
    final origin = Uri.parse(baseUrl);
    final wsOrigin = origin.replace(scheme: origin.scheme == 'https' ? 'wss' : 'ws');
    return '$wsOrigin/api/v1/houses/$houseId/ws?ticket=${Uri.encodeQueryComponent(ticket)}';
  }

  // ───────── AI features ─────────
  Future<List<Map<String, dynamic>>> suggest(
    String houseId, {
    required String q,
    List<String> recent = const [],
  }) async {
    final data = await post('/api/v1/houses/$houseId/suggest', body: {
      'q': q,
      'recent': recent,
    });
    return ((data['suggestions'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<MealPlan> planMeal(
    String houseId, {
    required String prompt,
    int? servings,
  }) async {
    final data = await post('/api/v1/houses/$houseId/meals', body: {
      'prompt': prompt,
      'servings': ?servings,
    });
    return MealPlan(
      title: data['title'] as String? ?? prompt,
      servings: (data['servings'] as num?)?.toDouble() ?? 4,
      ingredients: ((data['ingredients'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => MealIngredient(
                displayName: e['displayName'] as String? ?? '',
                nameEn: e['nameEn'] as String? ?? '',
                quantity: (e['quantity'] as num?)?.toDouble(),
                unit: e['unit'] as String?,
                aisleId: e['aisleId'] as String? ?? 'other',
                pantryStaple: e['pantryStaple'] as bool? ?? false,
              ))
          .toList(),
    );
  }

  Future<Map<String, dynamic>> substitutes(String houseId, String itemId) =>
      post('/api/v1/houses/$houseId/items/$itemId/substitutes');

  Future<void> reenrich(String houseId, String itemId) =>
      post('/api/v1/houses/$houseId/items/$itemId/reenrich');

  Future<void> regeneratePhoto(String houseId, String itemId) =>
      post('/api/v1/houses/$houseId/items/$itemId/regenerate-photo');

  Future<String> uploadPhoto(String houseId, String itemId, Uint8List bytes, String filename) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    final data = await _request(
      'POST',
      '/api/v1/houses/$houseId/items/$itemId/photo',
      body: form,
    );
    return data['photoKey'] as String? ?? '';
  }

  Future<void> altFeedback(String houseId, String canonicalKey, {required bool up}) =>
      post('/api/v1/houses/$houseId/alt-feedback', body: {
        'canonicalKey': canonicalKey,
        'vote': up ? 'up' : 'down',
      });

  Future<List<Map<String, dynamic>>> restock(String houseId) async {
    final data = await get('/api/v1/houses/$houseId/restock');
    return ((data['suggestions'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<void> snoozeRestock(String houseId, String canonicalKey, {int? until}) =>
      post('/api/v1/houses/$houseId/restock/snooze', body: {
        'canonicalKey': canonicalKey,
        'until': ?until,
      });

  Future<Map<String, dynamic>> insights(String houseId) =>
      get('/api/v1/houses/$houseId/insights');

  // ───────── public ─────────
  Future<List<CityOption>> cities(String country, String q) async {
    final data = await _dio.get<List<dynamic>>(
      '/api/v1/geo/cities',
      queryParameters: {'country': country, 'q': q},
    );
    return (data.data ?? const [])
        .whereType<Map>()
        .map((e) => CityOption(
              geonameId: (e['geonameId'] as num).toInt(),
              name: e['name'] as String,
              admin1: e['admin1'] as String?,
              lat: (e['lat'] as num?)?.toDouble(),
              lon: (e['lon'] as num?)?.toDouble(),
            ))
        .toList();
  }

  Future<Map<String, dynamic>> starterCatalog(String country, String language) =>
      get('/api/v1/meta/starter', query: {'country': country, 'language': language});

  Future<Map<String, dynamic>> metaConfig() => get('/api/v1/meta/config');

  Future<void> clientLog(String message, {String? stack}) async {
    try {
      await post('/api/v1/client-log', body: {
        'message': message,
        'stack': stack,
        'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
        'appVersion': AppConfig.appVersion,
      });
    } catch (_) {
      // telemetry is best effort
    }
  }

  Future<Uint8List> _download(String path, {Map<String, dynamic>? query}) async {
    try {
      final response = await _dio.get<List<int>>(
        path,
        queryParameters: query,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data ?? const []);
    } catch (e) {
      throw _error(e);
    }
  }
}
