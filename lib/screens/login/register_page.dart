import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import '../../services/patient_api.dart';
import '../../widgets/app_logo.dart';
import 'patient_landing_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _patientCodeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _registering = false;

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final patientCode = _patientCodeController.text.trim();
    final email = _emailController.text.trim();
    final pass = _passwordController.text.trim();

    if (name.isEmpty || patientCode.isEmpty || email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppState.instance.tr(
              'يرجى ملء جميع الحقول',
              'Please fill all fields',
            ),
            style: const TextStyle(fontSize: 18),
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _registering = true);
    try {
      await PatientApi.instance.getHome(patientCode.toUpperCase());
      final success = AppState.instance.createAccount(
        name: name,
        email: email,
        password: pass,
        patientCode: patientCode,
      );
      if (!success) {
        throw Exception(
            'هذا البريد أو رمز المريض مرتبط بحساب آخر على هذا الجهاز');
      }
      await AppState.instance.refreshPatientPortalData();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => patientLandingPage()),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${AppState.instance.tr('تعذر ربط الحساب. تأكد من رمز المريض واتصال الخادم.', 'Could not link account. Check the patient code and server connection.')}\n$error",
            style: const TextStyle(fontSize: 16),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _registering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.tr('إنشاء حساب جديد', 'Create Account'),
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Center(
            child: SizedBox(
              width: MediaQuery.sizeOf(context).width >= 560
                  ? 500
                  : MediaQuery.sizeOf(context).width - 40,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppLogo(size: 68),
                  const SizedBox(height: 18),
                  Text(
                    state.tr('تسجيل مريض جديد', 'Patient Registration'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF123B66),
                    ),
                  ),
                  const SizedBox(height: 22),
                  TextField(
                    controller: _nameController,
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      labelText: state.tr('الاسم الكامل', 'Full Name'),
                      labelStyle: const TextStyle(fontSize: 15),
                      prefixIcon: const Icon(
                        Icons.badge_outlined,
                        color: Color(0xFF159A9C),
                        size: 23,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 15,
                        horizontal: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _patientCodeController,
                    textCapitalization: TextCapitalization.characters,
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      labelText: state.tr('رمز المريض من المعالج',
                          'Patient code from your therapist'),
                      helperText: state.tr('تجده في ملفك على بوابة المعالج',
                          'Find it in your profile on the therapist portal'),
                      labelStyle: const TextStyle(fontSize: 15),
                      prefixIcon: const Icon(Icons.confirmation_number_outlined,
                          color: Color(0xFF159A9C), size: 23),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 15, horizontal: 16),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      labelText: state.tr('البريد الإلكتروني', 'Email'),
                      labelStyle: const TextStyle(fontSize: 15),
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: Color(0xFF159A9C),
                        size: 23,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 15,
                        horizontal: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      labelText: state.tr('كلمة المرور', 'Password'),
                      labelStyle: const TextStyle(fontSize: 15),
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: Color(0xFF159A9C),
                        size: 23,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 15,
                        horizontal: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 23),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _registering ? null : _register,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF159A9C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                      ),
                      child: Text(
                        _registering
                            ? state.tr('جارٍ ربط الحساب…', 'Linking account…')
                            : state.tr(
                                'إنشاء الحساب والبدء', 'Register & Start'),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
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
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
