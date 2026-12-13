import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'services/app_state.dart';
import 'services/auth_service.dart';
import 'screens/login/patient_landing_page.dart';
import 'screens/splash/welcome_page.dart';
import 'screens/staff/staff_shell.dart';
import 'widgets/app_logo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar');
  await initializeDateFormatting('en');
  runApp(const StrokeCognitiveApp());
}

class StrokeCognitiveApp extends StatelessWidget {
  const StrokeCognitiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'منصة التأهيل المعرفي',
          themeMode: state.themeMode,
          theme: ThemeData(
            useMaterial3: true,
            fontFamily: 'Cairo',
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF2F6F8),
            primaryColor: const Color(0xFF119A9B),
            cardColor: Colors.white,
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF119A9B),
              secondary: Color(0xFF123B66),
              surface: Colors.white,
              onSurface: Color(0xFF183B55),
            ),
            visualDensity: VisualDensity.standard,
            cardTheme: CardThemeData(
              color: Colors.white,
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: Color(0xFFDCE7ED)),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              labelStyle:
                  const TextStyle(color: Color(0xFF526A7C), fontSize: 15),
              hintStyle:
                  const TextStyle(color: Color(0xFF718696), fontSize: 15),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFD4E1E8))),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFD4E1E8))),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: Color(0xFF119A9B), width: 1.6)),
            ),
            navigationBarTheme: NavigationBarThemeData(
              height: 72,
              backgroundColor: Colors.white,
              indicatorColor: const Color(0xFFDDF4F1),
              labelTextStyle:
                  WidgetStateProperty.resolveWith((states) => TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        fontWeight: states.contains(WidgetState.selected)
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: states.contains(WidgetState.selected)
                            ? const Color(0xFF087E80)
                            : const Color(0xFF607789),
                      )),
              iconTheme:
                  WidgetStateProperty.resolveWith((states) => IconThemeData(
                        size: 22,
                        color: states.contains(WidgetState.selected)
                            ? const Color(0xFF087E80)
                            : const Color(0xFF607789),
                      )),
            ),
            textTheme: const TextTheme(
              displayLarge: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Color(0xFF123B66),
              ),
              displayMedium: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF123B66),
              ),
              headlineSmall: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF123B66)),
              titleMedium: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF183B55)),
              bodyLarge: TextStyle(
                  fontSize: 16, height: 1.5, color: Color(0xFF183B55)),
              bodyMedium: TextStyle(
                  fontSize: 14, height: 1.5, color: Color(0xFF526A7C)),
              labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFF2F6F8),
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: false,
              titleTextStyle: TextStyle(
                color: Color(0xFF123B66),
                fontSize: 19,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
              iconTheme: IconThemeData(color: Color(0xFF123B66), size: 23),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: const Color(0xFF119A9B),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
                minimumSize: const Size(48, 50),
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            fontFamily: 'Cairo',
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0F172A),
            primaryColor: const Color(0xFF159A9C),
            cardColor: const Color(0xFF1E293B),
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF159A9C),
              secondary: Color(0xFF38BDF8),
              surface: Color(0xFF1E293B),
            ),
            textTheme: const TextTheme(
              displayLarge: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              bodyLarge: TextStyle(fontSize: 20, color: Colors.white70),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              titleTextStyle: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
              iconTheme: IconThemeData(color: Colors.white, size: 28),
            ),
          ),
          locale: state.locale,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('ar', ''), Locale('en', '')],
          home: const SessionGate(),
        );
      },
    );
  }
}

/// يعيد استخدام الجلسة المحفوظة إن وُجدت، وإلا يبدأ من شاشة الترحيب.
class SessionGate extends StatefulWidget {
  const SessionGate({super.key});

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  late final Future<AuthAccount?> _restore;

  @override
  void initState() {
    super.initState();
    _restore = AppState.instance.restoreRemoteSession();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthAccount?>(
      future: _restore,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _StartupSplash();
        }
        final account = snapshot.data;
        if (account == null) return const WelcomePage();
        if (account.isPatient) return patientLandingPage();
        return StaffShell(account: account);
      },
    );
  }
}

class _StartupSplash extends StatelessWidget {
  const _StartupSplash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppLogo(size: 110),
              SizedBox(height: 22),
              Text(
                'منصة التأهيل المعرفي',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123B66),
                ),
              ),
              SizedBox(height: 18),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
