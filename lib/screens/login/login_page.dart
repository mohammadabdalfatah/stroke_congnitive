import 'package:flutter/material.dart';
import '../../services/app_state.dart';
import '../home/home_page.dart';
import 'register_page.dart';
import '../doctor/doctor_login_page.dart';
import '../../widgets/app_logo.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _submit() {
    final email = _emailController.text.trim();
    final pass = _passwordController.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppState.instance
                .tr('أدخل البريد وكلمة المرور', 'Enter email and password'),
            style: const TextStyle(fontSize: 18),
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    bool success = AppState.instance.loginUser(email, pass);
    if (success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppState.instance.tr('الحساب غير موجود! اضغط إنشاء حساب أدناه',
                'Account not found! Click Register below'),
            style: const TextStyle(fontSize: 18),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppLogo(size: 110),
                const SizedBox(height: 40),
                Text(
                  state.tr('أهلاً بعودتك', 'Welcome Back'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF123B66)),
                ),
                const SizedBox(height: 10),
                Text(
                  state.tr('سجل دخول للمتابعة', 'Login to continue'),
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(fontSize: 20, color: Color(0xFF526577)),
                ),
                const SizedBox(height: 45),
                TextField(
                  controller: _emailController,
                  style: const TextStyle(fontSize: 22),
                  decoration: InputDecoration(
                    labelText: state.tr('البريد الإلكتروني', 'Email'),
                    labelStyle: const TextStyle(fontSize: 20),
                    prefixIcon: const Icon(Icons.person_outline,
                        color: Color(0xFF159A9C), size: 30),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 22, horizontal: 20),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(fontSize: 22),
                  decoration: InputDecoration(
                    labelText: state.tr('كلمة المرور', 'Password'),
                    labelStyle: const TextStyle(fontSize: 20),
                    prefixIcon: const Icon(Icons.lock_outline,
                        color: Color(0xFF159A9C), size: 30),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 22, horizontal: 20),
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  height: 65,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF159A9C),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 4,
                    ),
                    child: Text(
                      state.tr('دخول', 'Login'),
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterPage()),
                    );
                  },
                  child: Text(
                    state.tr('ليس لديك حساب؟ إنشاء حساب جديد',
                        'Don\'t have an account? Register'),
                    style: const TextStyle(
                        fontSize: 18,
                        color: Color(0xFF159A9C),
                        fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        state.tr('أو', 'OR'),
                        style:
                            const TextStyle(fontSize: 15, color: Colors.grey),
                      ),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const DoctorLoginPage()),
                      );
                    },
                    icon: const Icon(Icons.medical_services_outlined, size: 25),
                    label: Text(
                      state.tr('دخول الطبيب المتابع', 'Doctor Login'),
                      style: const TextStyle(
                          fontSize: 19, fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF123B66),
                      side: const BorderSide(
                          color: Color(0xFF123B66), width: 1.5),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  state.tr(
                    'للتجربة: مريض demo@patient.app / 123456',
                    'Demo patient: demo@patient.app / 123456',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
