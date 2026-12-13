import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../services/app_state.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_logo.dart';
import '../staff/staff_common.dart';
import '../staff/staff_shell.dart';
import 'patient_landing_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otpController = TextEditingController();

  bool _loading = false;
  bool _obscure = true;
  String _error = '';
  LoginOutcome? _challenge;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final pass = _passwordController.text;
    if (email.isEmpty || pass.isEmpty) {
      setState(() => _error = 'أدخل البريد الإلكتروني وكلمة المرور.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final outcome = await AuthService.instance.login(email, pass);
      if (!mounted) return;
      if (outcome.otpRequired) {
        setState(() {
          _challenge = outcome;
          _otpController.text = outcome.devCode ?? '';
          _loading = false;
        });
        return;
      }
      await _complete(outcome.account!);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'تعذر تسجيل الدخول. تحقق من الاتصال بالخادم.';
        _loading = false;
      });
    }
  }

  Future<void> _verifyOtp() async {
    final challenge = _challenge;
    if (challenge == null || (challenge.challengeId ?? '').isEmpty) {
      setState(() => _error = 'انتهت صلاحية التحدي، أعد تسجيل الدخول.');
      return;
    }
    final code = _otpController.text.trim();
    if (code.length < 4) {
      setState(() => _error = 'أدخل رمز التحقق المكوّن من 6 أرقام.');
      return;
    }
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final account =
          await AuthService.instance.verifyOtp(challenge.challengeId!, code);
      await _complete(account);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  Future<void> _resendOtp() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final outcome = await AuthService.instance.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;
      if (outcome.otpRequired) {
        setState(() {
          _challenge = outcome;
          _otpController.text = outcome.devCode ?? '';
          _loading = false;
        });
        staffSnack(context, 'تم إرسال رمز تحقق جديد');
      } else {
        await _complete(outcome.account!);
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  Future<void> _complete(AuthAccount account) async {
    if (account.isPatient && (account.patientCode ?? '').trim().isEmpty) {
      setState(() {
        _loading = false;
        _error =
            'هذا الحساب غير مرتبط بملف مريض. تواصل مع المعالج لربط حسابك بملف المتابعة.';
      });
      return;
    }
    await AppState.instance.applyRemoteAccount(
      account,
      password: _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (account.isPatient) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => patientLandingPage()),
        (route) => false,
      );
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => StaffShell(account: account)),
        (route) => false,
      );
    }
  }

  void _fillDemo(String email, String password) {
    setState(() {
      _challenge = null;
      _otpController.clear();
      _error = '';
      _emailController.text = email;
      _passwordController.text = password;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final challenge = _challenge;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: SizedBox(
              width: MediaQuery.sizeOf(context).width >= 520
                  ? 460
                  : MediaQuery.sizeOf(context).width - 40,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppLogo(size: 78),
                  const SizedBox(height: 18),
                  Text(
                    challenge == null
                        ? state.tr('أهلاً بعودتك', 'Welcome Back')
                        : 'التحقق بخطوتين',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF123B66),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    challenge == null
                        ? 'نفس حساب الموقع الإلكتروني للمريض والطبيب والمدير.'
                        : 'أدخل الرمز المرسل إلى ${challenge.otpEmail ?? ''}.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF526577),
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_error.isNotEmpty) StaffErrorBanner(_error),
                  if (challenge != null)
                    _otpForm(challenge)
                  else
                    _loginForm(),
                  if (challenge == null) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDFA),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: const Color(0xFF159A9C).withOpacity(0.25)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.bolt_rounded,
                                  color: Color(0xFF159A9C), size: 18),
                              SizedBox(width: 6),
                              Text(
                                'حسابات تجريبية — اضغط للتعبئة',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF123B66),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _demoChip('مريض', 'demo@patient.app', '123456'),
                              _demoChip(
                                  'طبيب', 'doctor@rehab.app', '123456'),
                              _demoChip(
                                  'طبيب OTP', 'otp@rehab.app', '123456'),
                              _demoChip(
                                  'مدير', 'admin@rehab.app', 'admin123'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'يُنشئ المعالج أو مدير المنصة حسابات المرضى. للتجربة استخدم الحسابات أعلاه.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _loginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.username],
          style: const TextStyle(fontSize: 15),
          decoration: const InputDecoration(
            labelText: 'البريد الإلكتروني',
            prefixIcon:
                Icon(Icons.alternate_email_rounded, color: Color(0xFF159A9C)),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _passwordController,
          obscureText: _obscure,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => _loading ? null : _submit(),
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            labelText: 'كلمة المرور',
            prefixIcon:
                const Icon(Icons.lock_outline_rounded, color: Color(0xFF159A9C)),
            suffixIcon: IconButton(
              icon: Icon(
                _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: Colors.grey,
              ),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 50,
          child: FilledButton(
            onPressed: _loading ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF159A9C),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
            ),
            child: _loading
                ? const SizedBox(
                    width: 21,
                    height: 21,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.2, color: Colors.white),
                  )
                : const Text(
                    'دخول إلى المنصة',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_rounded, size: 12, color: Colors.grey),
            SizedBox(width: 4),
            Text(
              'اتصال مشفّر ومصادقة موحّدة مع الخادم',
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }

  Widget _otpForm(LoginOutcome challenge) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if ((challenge.devCode ?? '').isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF0),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEFE0C2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.science_outlined,
                    size: 17, color: Color(0xFFB57B18)),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'رمز العرض التجريبي: ${challenge.devCode}',
                    style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF8A5A18)),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(
                      () => _otpController.text = challenge.devCode ?? ''),
                  child: const Text('تعبئة'),
                ),
              ],
            ),
          ),
        TextField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
          maxLength: 6,
          style: const TextStyle(
              fontSize: 24, letterSpacing: 6, fontWeight: FontWeight.bold),
          decoration: const InputDecoration(
            labelText: 'رمز التحقق',
            counterText: '',
            hintText: '000000',
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 50,
          child: FilledButton(
            onPressed: _loading ? null : _verifyOtp,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF159A9C),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
            ),
            child: _loading
                ? const SizedBox(
                    width: 21,
                    height: 21,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.2, color: Colors.white),
                  )
                : const Text('تأكيد الدخول',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: _loading ? null : _resendOtp,
              icon: const Icon(Icons.refresh_rounded, size: 15),
              label: const Text('إعادة إرسال الرمز',
                  style: TextStyle(fontSize: 12)),
            ),
            TextButton(
              onPressed: _loading
                  ? null
                  : () => setState(() {
                        _challenge = null;
                        _otpController.clear();
                        _error = '';
                      }),
              child: const Text('العودة لتسجيل الدخول',
                  style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _demoChip(String label, String email, String password) {
    return ActionChip(
      avatar: const Icon(Icons.person_outline_rounded, size: 14),
      label: Text(label, style: const TextStyle(fontSize: 10.5)),
      onPressed: () => _fillDemo(email, password),
    );
  }
}
