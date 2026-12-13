import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import '../home/home_page.dart';
import '../splash/welcome_page.dart';

class AssessmentPendingPage extends StatelessWidget {
  const AssessmentPendingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final reviewed = state.activeUser?.assessmentStatus == 'reviewed';
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        color: const Color(0xFF159A9C).withOpacity(.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        reviewed ? Icons.task_alt : Icons.hourglass_top_rounded,
                        size: 58,
                        color: const Color(0xFF159A9C),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      reviewed
                          ? state.tr('تم اعتماد خطتك', 'Your plan is ready')
                          : state.tr(
                              'نتائجك قيد المراجعة',
                              'Your results are being reviewed',
                            ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF123B66),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      reviewed
                          ? state.tr(
                              'راجع الطبيب نتائج الاختبار وحدد خطة التمارين المناسبة. يمكنك الآن بدء التدريب.',
                              'Your therapist reviewed the assessment and prepared your exercise plan. You can begin training now.',
                            )
                          : state.tr(
                              'أرسلنا نتائج الاختبار الأولي إلى فريق التأهيل. بعد مراجعتها سيحدد المعالج المجالات التي ستتدرب عليها وخطتك.',
                              'Your initial assessment is ready for your rehabilitation team. Your therapist will review it and prepare your training plan.',
                            ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        height: 1.65,
                        color: Color(0xFF526577),
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => state.refreshPatientPortalData(),
                        icon: const Icon(Icons.sync_rounded),
                        label: Text(state.tr(
                            'تحديث حالة الخطة', 'Refresh plan status')),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (reviewed)
                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const HomePage()),
                            (_) => false,
                          ),
                          icon: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                          ),
                          label: Text(
                            state.tr('عرض خطتي', 'View my plan'),
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF159A9C),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      )
                    else
                      OutlinedButton.icon(
                        onPressed: () {
                          state.logout();
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const WelcomePage(),
                            ),
                            (_) => false,
                          );
                        },
                        icon: const Icon(Icons.logout),
                        label: Text(state.tr('تسجيل الخروج', 'Log out')),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
