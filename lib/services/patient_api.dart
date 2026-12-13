import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class PatientApi {
  PatientApi._();

  static final PatientApi instance = PatientApi._();

  /// نفس منطق عميل API الموحّد: مسار نسبي على الويب، وعنوان المحاكي على
  /// أندرويد، وعنوان محلي على بقية المنصات.
  static const String _envBase =
      String.fromEnvironment('REHAB_API_URL', defaultValue: '');

  static String get baseUrl {
    if (_envBase.isNotEmpty) return _envBase;
    if (kIsWeb) return '/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  Future<Map<String, dynamic>> getHome(String patientCode) async {
    final response = await http
        .get(Uri.parse('$baseUrl/therapist/patient-app/$patientCode/home'))
        .timeout(const Duration(seconds: 8));
    return _decode(response);
  }

  Future<Map<String, dynamic>> submitAssessment(
      {required String patientCode, required Map<String, int> scores}) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/therapist/patient-app/initial-assessment'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'patientCode': patientCode,
            'domainScores': scores,
            'durationMinutes': 2
          }),
        )
        .timeout(const Duration(seconds: 8));
    return _decode(response);
  }

  Future<Map<String, dynamic>> submitExerciseResult(
      {required String patientCode,
      required String exerciseSlug,
      required String domain,
      required int level,
      required int score,
      required double durationSeconds,
      double? responseTimeMs}) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/therapist/patient-app/results'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'resultKey':
                '${patientCode}_${DateTime.now().microsecondsSinceEpoch}',
            'patientCode': patientCode,
            'exerciseSlug': exerciseSlug,
            'domain': domain,
            'level': level,
            'score': score,
            'durationSeconds': durationSeconds,
            'responseTimeMs': responseTimeMs,
            'completedAt': DateTime.now().toUtc().toIso8601String(),
          }),
        )
        .timeout(const Duration(seconds: 8));
    return _decode(response);
  }

  Future<Map<String, dynamic>> sendContactRequest({
    required String patientCode,
    required String kind,
    required String message,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/therapist/patient-app/contact'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(
              {'patientCode': patientCode, 'kind': kind, 'message': message}),
        )
        .timeout(const Duration(seconds: 8));
    return _decode(response);
  }

  Future<Map<String, dynamic>> updatePatientProfile({
    required String patientCode,
    required Map<String, dynamic> profile,
  }) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/therapist/patient-app/$patientCode/profile'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(profile),
        )
        .timeout(const Duration(seconds: 8));
    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    final data = jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data is Map
          ? data['detail'] ?? 'تعذر الاتصال بالخادم'
          : 'تعذر الاتصال بالخادم');
    }
    return Map<String, dynamic>.from(data as Map);
  }
}
