import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import 'exercise_instructions_page.dart';

class TodaySessionOverviewPage extends StatelessWidget {
  const TodaySessionOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final assigned = state.assignedDomains;

    // Domains available in the current training plan.
    final Map<String, Map<String, dynamic>> allAvailableExercises = {
      'الذاكرة': {'titleEn': 'Memory', 'icon': Icons.psychology},
      'الانتباه': {'titleEn': 'Attention', 'icon': Icons.center_focus_strong},
      'سرعة الاستجابة': {'titleEn': 'Reaction', 'icon': Icons.bolt},
      'حل المشكلات': {'titleEn': 'Problem Solving', 'icon': Icons.extension},
      'الإدراك البصري': {
        'titleEn': 'Visual Perception',
        'icon': Icons.remove_red_eye,
      },
      'اللغة': {'titleEn': 'Language', 'icon': Icons.translate},
    };

    // تصفية التمارين بناءً على ما حدده الطبيب
    final List<String> exercisesToShow = assigned
        .where((d) => allAvailableExercises.containsKey(d))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.tr('خطة جلسة اليوم', 'Today\'s Session Plan'),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                state.tr(
                  'تمارينك المحددة من قبل الطبيب لهذا اليوم:',
                  'Your prescribed exercises for today:',
                ),
                style: const TextStyle(
                  fontSize: 20,
                  color: Color(0xFF526577),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 25),
              Expanded(
                child: exercisesToShow.isEmpty
                    ? Center(
                        child: Text(
                          state.tr(
                            'لا توجد تمارين محددة لليوم',
                            'No exercises assigned for today',
                          ),
                        ),
                      )
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                        itemCount: exercisesToShow.length,
                        itemBuilder: (context, index) {
                          final domain = exercisesToShow[index];
                          final data = allAvailableExercises[domain]!;
                          return _exerciseCard(
                            context: context,
                            title: state.tr(domain, data['titleEn']),
                            icon: data['icon'],
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ExerciseInstructionsPage(domain: domain),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 20),
              if (exercisesToShow.isNotEmpty)
                SizedBox(
                  height: 65,
                  child: ElevatedButton(
                    onPressed: () {
                      // بدء أول تمرين مخصص في القائمة
                      final firstDomain = exercisesToShow.first;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ExerciseInstructionsPage(domain: firstDomain),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF159A9C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                    ),
                    child: Text(
                      state.tr(
                        'بدء الجلسة المخصصة (${exercisesToShow.length} تمارين)',
                        'Start Prescribed Session (${exercisesToShow.length} Ex)',
                      ),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _exerciseCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF159A9C).withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 35,
              backgroundColor: const Color(0xFF159A9C).withOpacity(0.1),
              child: Icon(icon, size: 40, color: const Color(0xFF159A9C)),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF123B66),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
