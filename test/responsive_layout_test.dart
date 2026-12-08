import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stroke_cognitive_app/screens/chat/chat_page.dart';
import 'package:stroke_cognitive_app/screens/doctor/assign_exercise_page.dart';
import 'package:stroke_cognitive_app/screens/doctor/doctor_chats_page.dart';
import 'package:stroke_cognitive_app/screens/doctor/doctor_home_page.dart';
import 'package:stroke_cognitive_app/screens/doctor/doctor_login_page.dart';
import 'package:stroke_cognitive_app/screens/doctor/doctor_profile_page.dart';
import 'package:stroke_cognitive_app/screens/doctor/patient_followup_page.dart';
import 'package:stroke_cognitive_app/screens/exercises/attention_exercise_page.dart';
import 'package:stroke_cognitive_app/screens/exercises/exercise_instructions_page.dart';
import 'package:stroke_cognitive_app/screens/exercises/exercises_library_page.dart';
import 'package:stroke_cognitive_app/screens/exercises/language_exercise_page.dart';
import 'package:stroke_cognitive_app/screens/exercises/memory_exercise_page.dart';
import 'package:stroke_cognitive_app/screens/exercises/problem_solving_page.dart';
import 'package:stroke_cognitive_app/screens/exercises/reaction_exercise_page.dart';
import 'package:stroke_cognitive_app/screens/exercises/session_progress_page.dart';
import 'package:stroke_cognitive_app/screens/exercises/session_summary_page.dart';
import 'package:stroke_cognitive_app/screens/exercises/today_session_overview_page.dart';
import 'package:stroke_cognitive_app/screens/exercises/todays_session_page.dart';
import 'package:stroke_cognitive_app/screens/exercises/visual_perception_page.dart';
import 'package:stroke_cognitive_app/screens/home/emergency_quiz_page.dart';
import 'package:stroke_cognitive_app/screens/home/home_page.dart';
import 'package:stroke_cognitive_app/screens/login/login_page.dart';
import 'package:stroke_cognitive_app/screens/login/register_page.dart';
import 'package:stroke_cognitive_app/screens/profile/cognitive_profile_page.dart';
import 'package:stroke_cognitive_app/screens/profile/doctor_plan_page.dart';
import 'package:stroke_cognitive_app/screens/profile/doctor_report_page.dart';
import 'package:stroke_cognitive_app/screens/profile/notifications_page.dart';
import 'package:stroke_cognitive_app/screens/profile/personal_info_page.dart';
import 'package:stroke_cognitive_app/screens/profile/profile_page.dart';
import 'package:stroke_cognitive_app/screens/profile/progress_page.dart';
import 'package:stroke_cognitive_app/screens/profile/settings_page.dart';
import 'package:stroke_cognitive_app/screens/profile/weekly_plan_page.dart';
import 'package:stroke_cognitive_app/screens/splash/welcome_page.dart';
import 'package:stroke_cognitive_app/services/app_state.dart';

void main() {
  final sizes = <String, Size>{
    '320x568': const Size(320, 568),
    '360x640': const Size(360, 640),
    '390x844': const Size(390, 844),
  };

  Future<PatientUser> preparePatient() async {
    final state = AppState.instance;
    final email = 'layout_${DateTime.now().microsecondsSinceEpoch}@patient.app';
    state.createAccount(name: 'مريض اختبار', email: email, password: '123456');
    state.updatePatientProfile(
      fullName: 'مريض اختبار',
      phone: '0599000000',
      age: 50,
      gender: 'ذكر',
      strokeDate: '2025/01/01',
      diagnosis: 'جلطة دماغية',
      affectedSide: 'الجانب الأيسر',
      emergencyContact: 'جهة اتصال - 0599111111',
      address: 'غزة - شارع عمر المختار',
    );
    return state.patientByEmail(email)!;
  }

  testWidgets('All screens fit small phone widths', (tester) async {
    final patient = await preparePatient();
    final state = AppState.instance;
    final failures = <String>[];

    Future<void> check(String name, Widget child) async {
      for (final scale in <double>[1.0, 1.3]) {
        for (final entry in sizes.entries) {
          tester.view.physicalSize = entry.value;
          tester.view.devicePixelRatio = 1.0;
          while (tester.takeException() != null) {}
          final captured = <String>[];
          final previousOnError = FlutterError.onError;
          FlutterError.onError = (details) {
            captured.add(details.exceptionAsString());
          };
          await tester.pumpWidget(
            MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: const Locale('ar'),
              builder: (context, appChild) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: appChild!,
              ),
              home: child,
            ),
          );
          await tester.pump(const Duration(milliseconds: 350));
          FlutterError.onError = previousOnError;
          for (final message in captured.toSet()) {
            failures.add('$name @ ${entry.key} x$scale: $message');
          }
        }
      }
    }

    // Patient session.
    state.loginUser(patient.email, patient.password);
    await check('WelcomePage', const WelcomePage());
    await check('LoginPage', const LoginPage());
    await check('RegisterPage', const RegisterPage());
    await check('DoctorLoginPage', const DoctorLoginPage());
    await check('HomePage', const HomePage());
    await check('ProgressPage', const ProgressPage());
    await check('WeeklyPlanPage', const WeeklyPlanPage());
    await check('ProfilePage', const ProfilePage());
    await check('PersonalInfoPage', const PersonalInfoPage());
    await check('DoctorPlanPage', const DoctorPlanPage());
    await check('DoctorReportPage', const DoctorReportPage());
    await check('CognitiveProfilePage', const CognitiveProfilePage());
    await check('NotificationsPage', const NotificationsPage());
    await check('SettingsPage', const SettingsPage());
    await check(
      'ChatPage',
      ChatPage(patientEmail: patient.email, asDoctor: false),
    );
    await check('ExercisesLibraryPage', const ExercisesLibraryPage());
    await check('TodaysSessionPage', const TodaysSessionPage());
    await check(
      'TodaySessionOverviewPage',
      const TodaySessionOverviewPage(),
    );
    await check(
      'ExerciseInstructionsPage',
      const ExerciseInstructionsPage(domain: 'الذاكرة'),
    );
    await check('EmergencyQuizPage', const EmergencyQuizPage());
    await check('SessionProgressPage', const SessionProgressPage());
    await check('SessionSummaryPage', const SessionSummaryPage());
    await check('MemoryExercisePage', const MemoryExercisePage());
    await check('AttentionExercisePage', const AttentionExercisePage());
    await check('ReactionExercisePage', const ReactionExercisePage());
    await check('ProblemSolvingPage', const ProblemSolvingPage());
    await check('VisualPerceptionPage', const VisualPerceptionPage());
    await check('LanguageExercisePage', const LanguageExercisePage());

    // Doctor session.
    state.loginDoctor(AppState.demoDoctorEmail, AppState.demoDoctorPassword);
    await check('DoctorHomePage', const DoctorHomePage());
    await check(
      'PatientFollowupPage',
      PatientFollowupPage(patientEmail: patient.email),
    );
    await check('AssignExercisePage', AssignExercisePage(patient: patient));
    await check('DoctorChatsPage', const DoctorChatsPage());
    await check('DoctorProfilePage', const DoctorProfilePage());

    expect(
      failures,
      isEmpty,
      reason: '\n${failures.join('\n')}',
    );
  });
}
