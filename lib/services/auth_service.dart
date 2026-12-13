import 'dart:convert';

import 'api_client.dart';
import 'platform_storage.dart' as platform_storage;

/// الحساب الموحّد القادم من الخادم، مطابق لما يستخدمه موقع الويب.
class AuthAccount {
  const AuthAccount({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.patientCode,
    this.patientName,
    this.patientId,
    this.otpEnabled = false,
    this.isActive = true,
  });

  final int id;
  final String email;
  final String name;
  final String role;
  final String? patientCode;
  final String? patientName;
  final int? patientId;
  final bool otpEnabled;
  final bool isActive;

  bool get isAdmin => role == 'admin';
  bool get isDoctor => role == 'doctor';
  bool get isPatient => role == 'patient';
  bool get isStaff => isAdmin || isDoctor;

  String get roleLabel {
    switch (role) {
      case 'admin':
        return 'مدير المنصة';
      case 'doctor':
        return 'طبيب';
      case 'patient':
        return 'مريض';
      default:
        return role;
    }
  }

  factory AuthAccount.fromJson(Map<String, dynamic> json) => AuthAccount(
        id: (json['id'] as num?)?.toInt() ?? 0,
        email: '${json['email'] ?? ''}',
        name: '${json['name'] ?? ''}',
        role: '${json['role'] ?? ''}',
        patientCode: json['patientCode'] as String?,
        patientName: json['patientName'] as String?,
        patientId: (json['patientId'] as num?)?.toInt(),
        otpEnabled: json['otpEnabled'] == true,
        isActive: json['isActive'] != false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'role': role,
        'patientCode': patientCode,
        'patientName': patientName,
        'patientId': patientId,
        'otpEnabled': otpEnabled,
        'isActive': isActive,
      };
}

/// نتيجة محاولة الدخول: إما جلسة جاهزة أو تحدٍّ للتحقق بخطوتين.
class LoginOutcome {
  const LoginOutcome({
    this.account,
    this.otpRequired = false,
    this.challengeId,
    this.otpEmail,
    this.devCode,
    this.message,
  });

  final AuthAccount? account;
  final bool otpRequired;
  final String? challengeId;
  final String? otpEmail;
  final String? devCode;
  final String? message;
}

/// خدمة واحدة لتسجيل الدخول والتحقق بخطوتين واستعادة الجلسة وحفظها.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  static const String _tokenKey = 'rehab_auth_token_v1';
  static const String _accountKey = 'rehab_auth_account_v1';

  AuthAccount? account;
  String? token;

  bool get isLoggedIn => account != null && (token ?? '').isNotEmpty;

  Future<LoginOutcome> login(String email, String password) async {
    final data = await ApiClient.instance.post(
      '/auth/login',
      body: {'email': email.trim(), 'password': password},
      auth: false,
    );
    final map = _asMap(data);
    if (map['otpRequired'] == true) {
      return LoginOutcome(
        otpRequired: true,
        challengeId: '${map['challengeId'] ?? ''}',
        otpEmail: '${map['email'] ?? email.trim()}',
        devCode: map['devCode'] == null ? null : '${map['devCode']}',
        message: '${map['message'] ?? 'أدخل رمز التحقق لإكمال الدخول.'}',
      );
    }
    final saved = await _saveSession(map);
    return LoginOutcome(account: saved);
  }

  Future<AuthAccount> verifyOtp(String challengeId, String code) async {
    final data = await ApiClient.instance.post(
      '/auth/otp/verify',
      body: {'challengeId': challengeId, 'code': code.trim()},
      auth: false,
    );
    return _saveSession(_asMap(data));
  }

  /// استعادة الجلسة المحفوظة عند فتح التطبيق من جديد.
  Future<AuthAccount?> restore() async {
    try {
      final storedToken = await platform_storage.read(_tokenKey);
      final storedAccount = await platform_storage.read(_accountKey);
      if ((storedToken ?? '').isEmpty || (storedAccount ?? '').isEmpty) {
        return null;
      }
      ApiClient.instance.token = storedToken;
      final cached = AuthAccount.fromJson(
        _asMap(jsonDecode(storedAccount!)),
      );
      account = cached;
      token = storedToken;
      try {
        final data = await ApiClient.instance.get('/auth/me');
        final fresh = AuthAccount.fromJson(
          _asMap(_asMap(data)['account']),
        );
        await _persist(fresh, storedToken!);
        return fresh;
      } on ApiException catch (error) {
        if (error.isUnauthorized) {
          await clear();
          return null;
        }
        // تعذر مؤقت في الشبكة: نُبقي الجلسة المحفوظة.
        return cached;
      }
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    try {
      if ((token ?? '').isNotEmpty) {
        await ApiClient.instance.post('/auth/logout');
      }
    } catch (_) {
      // تسجيل الخروج محليًا يجب أن ينجح حتى لو تعذر الوصول للخادم.
    } finally {
      await clear();
    }
  }

  Future<void> clear() async {
    account = null;
    token = null;
    ApiClient.instance.token = null;
    try {
      await platform_storage.write(_tokenKey, '');
      await platform_storage.write(_accountKey, '');
    } catch (_) {
      // لا نعطّل الخروج بسبب التخزين.
    }
  }

  Future<AuthAccount> _saveSession(Map<String, dynamic> data) async {
    final freshToken = '${data['token'] ?? ''}';
    final freshAccount = AuthAccount.fromJson(_asMap(data['account']));
    if (freshToken.isEmpty) {
      throw ApiException('لم يصل رمز جلسة صالح من الخادم');
    }
    await _persist(freshAccount, freshToken);
    return freshAccount;
  }

  Future<void> _persist(AuthAccount freshAccount, String freshToken) async {
    account = freshAccount;
    token = freshToken;
    ApiClient.instance.token = freshToken;
    try {
      await platform_storage.write(_tokenKey, freshToken);
      await platform_storage.write(
        _accountKey,
        jsonEncode(freshAccount.toJson()),
      );
    } catch (_) {
      // الحفظ للراحة فقط، والجلسة تعمل داخل الذاكرة.
    }
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return <String, dynamic>{};
  }
}
