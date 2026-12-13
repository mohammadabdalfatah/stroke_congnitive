import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// خطأ موحّد قادم من الخادم مع رسالة عربية جاهزة للعرض.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401 || statusCode == 403;

  @override
  String toString() => message;
}

/// عميل HTTP واحد لكل طلبات التطبيق إلى نظام الويب نفسه.
///
/// على الويب يستخدم المسار النسبي `/api` حتى تعمل النسخة المنشورة على نفس
/// النطاق، وعلى محاكي أندرويد يستخدم عنوان الجهاز المضيف 10.0.2.2.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const String _envBase =
      String.fromEnvironment('REHAB_API_URL', defaultValue: '');

  String? token;

  String get baseUrl {
    if (_envBase.isNotEmpty) return _envBase;
    if (kIsWeb) return '/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool auth = true,
  }) =>
      _request('GET', path, query: query, auth: auth);

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool auth = true,
  }) =>
      _request('POST', path, body: body, query: query, auth: auth);

  Future<dynamic> put(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool auth = true,
  }) =>
      _request('PUT', path, body: body, query: query, auth: auth);

  Future<dynamic> patch(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool auth = true,
  }) =>
      _request('PATCH', path, body: body, query: query, auth: auth);

  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? query,
    bool auth = true,
  }) =>
      _request('DELETE', path, query: query, auth: auth);

  Future<dynamic> _request(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool auth = true,
  }) async {
    var uri = Uri.parse('$baseUrl$path');
    if (query != null && query.isNotEmpty) {
      final params = <String, String>{};
      query.forEach((key, value) {
        if (value != null && '$value'.isNotEmpty) params[key] = '$value';
      });
      if (params.isNotEmpty) uri = uri.replace(queryParameters: params);
    }

    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (auth && (token ?? '').isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await http
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 25));
          break;
        case 'POST':
          response = await http
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(const Duration(seconds: 25));
          break;
        case 'PUT':
          response = await http
              .put(uri, headers: headers, body: jsonEncode(body))
              .timeout(const Duration(seconds: 25));
          break;
        case 'PATCH':
          response = await http
              .patch(uri, headers: headers, body: jsonEncode(body))
              .timeout(const Duration(seconds: 25));
          break;
        case 'DELETE':
          response = await http
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 25));
          break;
        default:
          throw ApiException('نوع الطلب غير مدعوم');
      }
    } on TimeoutException {
      throw ApiException('انتهت مهلة الاتصال بالخادم، تحقق من الشبكة وحاول مجددًا.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'تعذر الاتصال بالخادم. تأكد من تشغيل الخادم ومن اتصال الإنترنت.',
      );
    }

    dynamic decoded;
    if (response.bodyBytes.isNotEmpty) {
      try {
        decoded = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        decoded = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    var message = 'تعذر تنفيذ الطلب (${response.statusCode})';
    if (decoded is Map && decoded['detail'] != null) {
      final detail = decoded['detail'];
      if (detail is List) {
        final parts = detail
            .map((item) => item is Map ? '${item['msg'] ?? ''}' : '$item')
            .where((item) => item.trim().isNotEmpty)
            .toList();
        if (parts.isNotEmpty) message = parts.join('، ');
      } else {
        message = '$detail';
      }
    }
    if (response.statusCode == 401) {
      message = message == 'تعذر تنفيذ الطلب (401)'
          ? 'انتهت صلاحية الجلسة، سجّل الدخول من جديد'
          : message;
    }
    throw ApiException(message, statusCode: response.statusCode);
  }
}
