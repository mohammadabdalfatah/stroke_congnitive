import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stroke_cognitive_app/screens/chat/chat_page.dart';
import 'package:stroke_cognitive_app/screens/doctor/assign_exercise_page.dart';
import 'package:stroke_cognitive_app/screens/doctor/doctor_home_page.dart';
import 'package:stroke_cognitive_app/screens/doctor/patient_followup_page.dart';
import 'package:stroke_cognitive_app/screens/profile/doctor_plan_page.dart';
import 'package:stroke_cognitive_app/screens/profile/personal_info_page.dart';
import 'package:stroke_cognitive_app/services/app_state.dart';

void main() {
  Future<PatientUser> preparePatient() async {
    final state = AppState.instance;
    final email = 'test_${DateTime.now().microsecondsSinceEpoch}@patient.app';
    state.createAccount(
      name: 'مريض اختبار',
      email: email,
      password: '123456',
      patientCode: 'P-${DateTime.now().microsecondsSinceEpoch}',
    );
    state.updatePatientProfile(
      fullName: 'مريض اختبار',
      phone: '0599000000',
      age: 50,
      gender: 'ذكر',
      strokeDate: '2025/01/01',
      diagnosis: 'جلطة دماغية',
      affectedSide: 'الجانب الأيسر',
      emergencyContact: 'جهة اتصال - 0599111111',
      address: 'غزة',
    );
    return state.patientByEmail(email)!;
  }

  Widget wrap(Widget child) => MaterialApp(
        locale: const Locale('ar'),
        home: child,
      );

  testWidgets('Doctor home and follow-up pages render', (tester) async {
    final patient = await preparePatient();
    AppState.instance.activeDoctor = DoctorUser(
      fullName: 'د. اختبار',
      email: 'doctor.test@example.com',
      password: '',
      specialty: 'أخصائي التأهيل المعرفي',
      hospital: 'منصة التأهيل المعرفي',
      phone: '',
    );

    await tester.pumpWidget(wrap(const DoctorHomePage()));
    await tester.pumpAndSettle();
    expect(find.text('قائمة المرضى'), findsOneWidget);

    await tester.pumpWidget(
      wrap(PatientFollowupPage(patientEmail: patient.email)),
    );
    await tester.pumpAndSettle();
    expect(find.text('متابعة المريض'), findsOneWidget);
    expect(find.text('إضافة تمرين'), findsOneWidget);

    await tester.pumpWidget(wrap(AssignExercisePage(patient: patient)));
    await tester.pumpAndSettle();
    expect(find.text('إضافة تمرين للمريض'), findsOneWidget);
  });

  testWidgets('Patient profile, doctor plan and chat render', (tester) async {
    final patient = await preparePatient();
    AppState.instance.logExerciseAttempt(
      exerciseId: 'test_1',
      domain: 'الذاكرة',
      level: 1,
      score: 80,
      durationSeconds: 30,
    );

    await tester.pumpWidget(wrap(const PersonalInfoPage()));
    await tester.pumpAndSettle();
    expect(find.text('الملف الشخصي'), findsOneWidget);

    await tester.pumpWidget(wrap(const DoctorPlanPage()));
    await tester.pumpAndSettle();
    expect(find.text('خطة الطبيب'), findsOneWidget);

    await tester.pumpWidget(
      wrap(ChatPage(patientEmail: patient.email, asDoctor: false)),
    );
    await tester.pumpAndSettle();
    expect(find.text('اكتب رسالتك...'), findsOneWidget);
  });
}
