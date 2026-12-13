import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import '../../widgets/app_logo.dart';
import 'doctor_home_page.dart';

class DoctorLoginPage extends StatefulWidget {
  const DoctorLoginPage({super.key});

  @override
  State<DoctorLoginPage> createState() => _DoctorLoginPageState();
}

class _DoctorLoginPageState extends State<DoctorLoginPage> {
  final _emailController = TextEditingController(
    text: AppState.demoDoctorEmail,
  );
  final _passwordController = TextEditingController(
    text: AppState.demoDoctorPassword,
  );
  bool _obscure = true;

  void _login() {
    final email = _emailController.text.trim();
    final pass = _passwordController.text.trim();
    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppState.instance.tr(
              'أدخل البريد وكلمة المرور',
              'Enter email and password',
            ),
            style: const TextStyle(fontSize: 18),
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (AppState.instance.loginDoctor(email, pass)) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DoctorHomePage()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppState.instance.tr(
              'بيانات الطبيب غير صحيحة',
              'Invalid doctor credentials',
            ),
            style: const TextStyle(fontSize: 18),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.tr('دخول الطبيب', 'Doctor Login'),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppLogo(size: 90),
              const SizedBox(height: 24),
              Text(
                state.tr('لوحة الطبيب المتابع', 'Doctor Follow-up Portal'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123B66),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                state.tr(
                  'تابع مرضاك، راجع تقدمهم، وأضف التمارين من مكان واحد.',
                  'Follow your patients, review progress, and assign exercises.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  color: Color(0xFF526577),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(fontSize: 20),
                decoration: InputDecoration(
                  labelText: state.tr('البريد الإلكتروني', 'Email'),
                  labelStyle: const TextStyle(fontSize: 19),
                  prefixIcon: const Icon(
                    Icons.email_outlined,
                    color: Color(0xFF159A9C),
                    size: 28,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 20,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _passwordController,
                obscureText: _obscure,
                style: const TextStyle(fontSize: 20),
                decoration: InputDecoration(
                  labelText: state.tr('كلمة المرور', 'Password'),
                  labelStyle: const TextStyle(fontSize: 19),
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                    color: Color(0xFF159A9C),
                    size: 28,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 20,
                  ),
                ),
              ),
              const SizedBox(height: 26),
              SizedBox(
                height: 62,
                child: ElevatedButton.icon(
                  onPressed: _login,
                  icon: const Icon(Icons.login, size: 26),
                  label: Text(
                    state.tr('دخول لوحة الطبيب', 'Enter Doctor Panel'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF123B66),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDFA),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF159A9C).withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: Color(0xFF159A9C),
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          state.tr('حساب تجريبي', 'Demo account'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF123B66),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${state.tr('البريد', 'Email')}: ${AppState.demoDoctorEmail}',
                      style: const TextStyle(fontSize: 15),
                    ),
                    Text(
                      '${state.tr('كلمة المرور', 'Password')}: ${AppState.demoDoctorPassword}',
                      style: const TextStyle(fontSize: 15),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TextButton(
                onPressed: () => Navigator.maybePop(context),
                child: Text(
                  state.tr(
                    'أنا مريض، العودة لتسجيل الدخول',
                    'I am a patient, back to login',
                  ),
                  style: const TextStyle(
                    fontSize: 17,
                    color: Color(0xFF159A9C),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
