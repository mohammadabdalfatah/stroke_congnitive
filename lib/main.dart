import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'services/app_state.dart';
import 'screens/splash/welcome_page.dart';

void main() {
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
            scaffoldBackgroundColor: const Color(0xFFF4FAFC),
            primaryColor: const Color(0xFF159A9C),
            cardColor: Colors.white,
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF159A9C),
              secondary: Color(0xFF123B66),
              surface: Colors.white,
            ),
            // إعدادات الخطوط الكبيرة لتناسب مريض الجلطة
            textTheme: const TextTheme(
              displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF123B66)),
              displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF123B66)),
              bodyLarge: TextStyle(fontSize: 20, color: Color(0xFF123B66)),
              bodyMedium: TextStyle(fontSize: 18, color: Color(0xFF526577)),
              labelLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              titleTextStyle: TextStyle(color: Color(0xFF123B66), fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
              iconTheme: IconThemeData(color: Color(0xFF123B66), size: 28),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                padding: const EdgeInsets.symmetric(vertical: 16),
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
              displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
              bodyLarge: TextStyle(fontSize: 20, color: Colors.white70),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              titleTextStyle: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
              iconTheme: IconThemeData(color: Colors.white, size: 28),
            ),
          ),
          locale: state.locale,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            final isDark = state.themeMode == ThemeMode.dark;
            return MediaQuery(
              // Keep accessibility scaling, but stop it from breaking the layout.
              data: media.copyWith(
                textScaler: media.textScaler.clamp(
                  minScaleFactor: 1.0,
                  maxScaleFactor: 1.3,
                ),
              ),
              child: ColoredBox(
                color:
                    isDark ? const Color(0xFF0B1120) : const Color(0xFFE8F1F5),
                child: Center(
                  child: ConstrainedBox(
                    // On tablets and desktop, keep the same phone layout and
                    // centre it instead of stretching the design.
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                      child: child,
                    ),
                  ),
                ),
              ),
            );
          },
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('ar', ''),
            Locale('en', ''),
          ],
          home: const WelcomePage(),
        );
      },
    );
  }
}