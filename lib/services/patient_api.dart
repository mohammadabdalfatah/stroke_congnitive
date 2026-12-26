import 'dart:convert';

import 'package:http/http.dart' as http;

class PatientApi {
  PatientApi._();

  static final PatientApi instance = PatientApi._();

  /// الخادم المنشور المشترك مع الويب، مع إمكانية تجاوزه محليًا عبر
  /// `--dart-define=REHAB_API_URL=...`.
  static const String _productionBase =
      'https://stroke-congnitive-web-main-zz.onrender.com/api';
  static const String _envBase =
      String.fromEnvironment('REHAB_API_URL', defaultValue: '');
  static const Duration _timeout = Duration(seconds: 45);

  static String get baseUrl =>
      _envBase.isNotEmpty ? _envBase : _productionBase;

  Future<Map<String, dynamic>> getHome(String patientCode) async {
    final response = await http
        .get(Uri.parse('$baseUrl/therapist/patient-app/$patientCode/home'))
        .timeout(_timeout);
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
        .timeout(_timeout);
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
        .timeout(_timeout);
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
        .timeout(_timeout);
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
        .timeout(_timeout);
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
