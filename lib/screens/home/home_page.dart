import 'package:flutter/material.dart';
import '../../services/app_state.dart';
import '../chat/chat_page.dart';
import '../profile/progress_page.dart';
import '../profile/weekly_plan_page.dart';
import '../profile/profile_page.dart';
import '../profile/notifications_page.dart';
import '../profile/doctor_plan_page.dart';
import '../exercises/exercises_library_page.dart';
import '../exercises/todays_session_page.dart';
import '../exercises/today_session_overview_page.dart';
import '../exercises/exercise_instructions_page.dart';
import 'emergency_quiz_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;

        final List<Widget> pages = [
          _buildHomeBody(context, state),
          const ProgressPage(),
          const WeeklyPlanPage(),
          const ProfilePage(),
        ];

        return Scaffold(
          body: pages[_currentIndex],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: const Color(0xFF159A9C),
            unselectedItemColor: Colors.grey,
            selectedFontSize: 16,
            unselectedFontSize: 14,
            onTap: (index) {
              setState(() => _currentIndex = index);
            },
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home, size: 30),
                label: state.tr('الرئيسية', 'Home'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.bar_chart, size: 30),
                label: state.tr('التقدم', 'Progress'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.calendar_today, size: 30),
                label: state.tr('الجدول', 'Schedule'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person, size: 30),
                label: state.tr('حسابي', 'Profile'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHomeBody(BuildContext context, AppState state) {
    final aiRecs = state.getAIRecommendations();
    final assignedExercises = state.assignedExercises;
    final completedAssigned =
        assignedExercises.where((exercise) => exercise.isCompleted).length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${state.tr("مرحباً،", "Hello,")} ${state.patientName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF123B66)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      state.tr('جاهز لجلسة التأهيل اليوم؟',
                          'Ready for rehab today?'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 18, color: Color(0xFF526577)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        iconSize: 32,
                        icon: const Icon(Icons.notifications_none,
                            color: Color(0xFF123B66)),
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const NotificationsPage())),
                      ),
                      if (state.aiNotifications.isNotEmpty)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                                color: Colors.red, shape: BoxShape.circle),
                            child: Text(
                              '${state.aiNotifications.length}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        iconSize: 30,
                        icon: const Icon(Icons.chat_bubble_outline,
                            color: Color(0xFF123B66)),
                        tooltip:
                            state.tr('المحادثة مع الطبيب', 'Chat with doctor'),
                        onPressed: () {
                          final patient = state.activeUser;
                          if (patient == null) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatPage(
                                patientEmail: patient.email,
                                asDoctor: false,
                              ),
                            ),
                          );
                        },
                      ),
                      if (state.patientUnreadCount > 0)
                        Positioned(
                          right: 4,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                                color: Colors.red, shape: BoxShape.circle),
                            child: Text(
                              '${state.patientUnreadCount}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => setState(() => _currentIndex = 3),
                    child: const CircleAvatar(
                      radius: 30,
                      backgroundColor: Color(0xFF159A9C),
                      child: Icon(Icons.person, color: Colors.white, size: 35),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // زر الطوارئ
          ElevatedButton(
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const EmergencyQuizPage()));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18)),
              elevation: 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.warning_amber_rounded, size: 34),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    state.tr('حالة طوارئ؟ إضغط هنا', 'Emergency? Click here'),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // اختصارات سريعة
          Row(
            children: [
              Expanded(
                child: _quickAction(
                  context: context,
                  icon: Icons.menu_book_rounded,
                  title: state.tr('مكتبة التمارين', 'Exercises Library'),
                  color: const Color(0xFF159A9C),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ExercisesLibraryPage())),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _quickAction(
                  context: context,
                  icon: Icons.assignment_turned_in_rounded,
                  title: state.tr('التقييم المعرفي', 'Cognitive Assessment'),
                  color: const Color(0xFF123B66),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const TodaysSessionPage())),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          // خطة الطبيب والتمارين المعينة
          if (assignedExercises.isNotEmpty) ...[
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DoctorPlanPage()),
              ),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF159A9C), Color(0xFF123B66)],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.medical_services,
                          color: Colors.white, size: 27),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.tr('تمارين من طبيبك',
                                'Exercises from your doctor'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            state.tr(
                              'أكملت $completedAssigned من ${assignedExercises.length} تمرين',
                              'Completed $completedAssigned of ${assignedExercises.length}',
                            ),
                            style: const TextStyle(
                                fontSize: 14, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios,
                        color: Colors.white, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),
          ],

          // قسم توصيات الذكاء الاصطناعي (AI Plan)
          if (aiRecs.isNotEmpty) ...[
            Text(
              state.tr('خطة AI المقترحة لك اليوم:', 'AI Suggested Plan:'),
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123B66)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDFA),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: const Color(0xFF159A9C).withOpacity(0.3), width: 2),
              ),
              child: Column(
                children: [
                  ...aiRecs.map((domain) => _aiRecTile(context, state, domain)),
                  const Divider(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const TodaySessionOverviewPage()));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF159A9C),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        state.tr('بدء الجلسة الكاملة', 'Start Full Session'),
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 25),

          // كرت التنبيه الطبي (Clinical Disclaimer)
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.orange),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    state.clinicalDisclaimer,
                    style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _aiRecTile(BuildContext context, AppState state, String domain) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ExerciseInstructionsPage(domain: domain)));
        },
        leading: const CircleAvatar(
          backgroundColor: Color(0xFF159A9C),
          child: Icon(Icons.auto_awesome, color: Colors.white, size: 20),
        ),
        title: Text(
          state.tr('تحسين $domain', 'Improve $domain'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        contentPadding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Widget _quickAction({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.25), width: 2),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 34),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123B66)),
            ),
          ],
        ),
      ),
    );
  }
}
