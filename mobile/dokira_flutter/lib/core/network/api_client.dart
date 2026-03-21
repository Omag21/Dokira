import 'dart:convert';

import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../storage/session_storage.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  final SessionStorage _storage = SessionStorage();

  late final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.timeout,
      receiveTimeout: ApiConfig.timeout,
      sendTimeout: ApiConfig.timeout,
      responseType: ResponseType.json,
      validateStatus: (status) => status != null && status < 500,
    ),
  )..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final cookie = await _storage.getCookie();
          final token = await _storage.getToken();
          if (cookie != null && cookie.isNotEmpty) {
            options.headers['Cookie'] = cookie;
          }
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onResponse: (response, handler) async {
          await _captureSession(response);
          handler.next(response);
        },
      ),
    );

  Future<void> _captureSession(Response<dynamic> response) async {
    final setCookies = response.headers.map['set-cookie'];
    if (setCookies != null && setCookies.isNotEmpty) {
      final cookieHeader = setCookies
          .map((cookie) => cookie.split(';').first.trim())
          .where((cookie) => cookie.contains('='))
          .join('; ');
      if (cookieHeader.isNotEmpty) {
        await _storage.saveCookie(cookieHeader);
        final maybeToken = _extractCookieValue(cookieHeader, 'access_token');
        if (maybeToken != null) {
          await _storage.saveToken(maybeToken);
        }
      }
    }

    final data = response.data;
    if (data is Map<String, dynamic>) {
      final token = data['access_token']?.toString();
      if (token != null && token.isNotEmpty) {
        await _storage.saveToken(token);
      }
    }
  }

  String? _extractCookieValue(String cookieHeader, String key) {
    final entries = cookieHeader.split(';');
    for (final entry in entries) {
      final idx = entry.indexOf('=');
      if (idx <= 0) continue;
      final k = entry.substring(0, idx).trim();
      if (k == key) {
        return entry.substring(idx + 1).trim();
      }
    }
    return null;
  }

  Future<ApiResult> get(String path, {Map<String, dynamic>? query}) async {
    try {
      final res = await dio.get(path, queryParameters: query);
      return ApiResult.fromResponse(res);
    } catch (e) {
      return ApiResult.error(e.toString());
    }
  }

  Future<ApiResult> delete(String path, {Map<String, dynamic>? body}) async {
    try {
      final res = await dio.delete(path, data: body);
      return ApiResult.fromResponse(res);
    } catch (e) {
      return ApiResult.error(e.toString());
    }
  }

  Future<ApiResult> postJson(String path, {Map<String, dynamic>? body}) async {
    try {
      final res = await dio.post(
        path,
        data: body ?? <String, dynamic>{},
        options: Options(contentType: Headers.jsonContentType),
      );
      return ApiResult.fromResponse(res);
    } catch (e) {
      return ApiResult.error(e.toString());
    }
  }

  Future<ApiResult> putJson(String path, {Map<String, dynamic>? body}) async {
    try {
      final res = await dio.put(
        path,
        data: body ?? <String, dynamic>{},
        options: Options(contentType: Headers.jsonContentType),
      );
      return ApiResult.fromResponse(res);
    } catch (e) {
      return ApiResult.error(e.toString());
    }
  }

  Future<ApiResult> postForm(String path, {Map<String, dynamic>? body}) async {
    try {
      final form = FormData.fromMap(body ?? <String, dynamic>{});
      final res = await dio.post(path, data: form);
      return ApiResult.fromResponse(res);
    } catch (e) {
      return ApiResult.error(e.toString());
    }
  }

  Future<ApiResult> putForm(String path, {Map<String, dynamic>? body}) async {
    try {
      final form = FormData.fromMap(body ?? <String, dynamic>{});
      final res = await dio.put(path, data: form);
      return ApiResult.fromResponse(res);
    } catch (e) {
      return ApiResult.error(e.toString());
    }
  }

  static String pretty(dynamic data) {
    const encoder = JsonEncoder.withIndent('  ');
    try {
      return encoder.convert(data);
    } catch (_) {
      return data.toString();
    }
  }
}

class ApiResult {
  final bool ok;
  final int? status;
  final dynamic data;
  final String? message;

  const ApiResult({
    required this.ok,
    this.status,
    this.data,
    this.message,
  });

  factory ApiResult.fromResponse(Response<dynamic> response) {
    final status = response.statusCode;
    final ok = status != null && status >= 200 && status < 300;
    return ApiResult(
      ok: ok,
      status: status,
      data: response.data,
      message: ok ? null : _messageFromData(response.data),
    );
  }

  factory ApiResult.error(String message) {
    return ApiResult(ok: false, message: message);
  }

  static String _messageFromData(dynamic data) {
    if (data == null) return 'Erreur inconnue';
    if (data is String) return data;
    if (data is Map<String, dynamic>) {
      return data['detail']?.toString() ?? data['message']?.toString() ?? data.toString();
    }
    return data.toString();
  }
}

