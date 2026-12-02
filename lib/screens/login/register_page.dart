import 'package:flutter/material.dart';
import '../../services/app_state.dart';
import '../home/home_page.dart';
import '../../widgets/app_logo.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _register() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final pass = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppState.instance.tr('يرجى ملء جميع الحقول', 'Please fill all fields'),
            style: const TextStyle(fontSize: 18),
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    bool success = AppState.instance.createAccount(
      name: name,
      email: email,
      password: pass,
    );

    if (success) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
            (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppState.instance.tr('هذا الحساب مسجل مسبقاً', 'Account already exists'),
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
      appBar: AppBar(
        title: Text(
          state.tr('إنشاء حساب جديد', 'Create Account'),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppLogo(size: 90),
              const SizedBox(height: 30),
              Text(
                state.tr('تسجيل مريض جديد', 'Patient Registration'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF123B66)),
              ),
              const SizedBox(height: 35),
              TextField(
                controller: _nameController,
                style: const TextStyle(fontSize: 22),
                decoration: InputDecoration(
                  labelText: state.tr('الاسم الكامل', 'Full Name'),
                  labelStyle: const TextStyle(fontSize: 20),
                  prefixIcon: const Icon(Icons.badge_outlined, color: Color(0xFF159A9C), size: 30),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(fontSize: 22),
                decoration: InputDecoration(
                  labelText: state.tr('البريد الإلكتروني', 'Email'),
                  labelStyle: const TextStyle(fontSize: 20),
                  prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF159A9C), size: 30),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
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
                  prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF159A9C), size: 30),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                height: 65,
                child: ElevatedButton(
                  onPressed: _register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF159A9C),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                  ),
                  child: Text(
                    state.tr('إنشاء الحساب والبدء', 'Register & Start'),
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // التنبيه القانوني في صفحة التسجيل أيضاً
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  state.clinicalDisclaimer,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: Colors.grey, fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
