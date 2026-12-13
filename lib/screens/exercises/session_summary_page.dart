import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import '../home/home_page.dart';
import '../profile/cognitive_profile_page.dart';

class SessionSummaryPage extends StatelessWidget {
  const SessionSummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final todayRecords = state.todayRecords;

        // حساب إحصائيات الجلسة الحالية فقط
        double sessionMinutes =
            todayRecords.fold(0.0, (acc, r) => acc + r.durationSeconds) / 60.0;
        int completedCount = todayRecords.length;

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 30,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF159A9C).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.stars,
                        size: 100,
                        color: Color(0xFF159A9C),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    state.tr('أحسنت!', 'Well Done!'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF123B66),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    state.tr(
                      'لقد أتممت جلسة اليوم بنجاح!',
                      'You have successfully completed today\'s session!',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      color: Color(0xFF526577),
                    ),
                  ),
                  const SizedBox(height: 40),

                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _summaryStat(
                              state.tr('الوقت', 'Time'),
                              '${sessionMinutes.toStringAsFixed(1)} د',
                            ),
                            _summaryStat(
                              state.tr('التمارين', 'Exercises'),
                              '$completedCount',
                            ),
                            _summaryStat(
                              state.tr('المستوى', 'Level'),
                              '${state.userLevel}',
                            ),
                          ],
                        ),
                        const Divider(height: 40),
                        // عرض نتائج تمارين اليوم فقط
                        ...todayRecords.map(
                          (rec) => _resultRow(
                            state.tr(rec.domain, rec.domain),
                            rec.score,
                          ),
                        ),
                        if (todayRecords.isEmpty)
                          Text(
                            state.tr(
                              'لا توجد سجلات لليوم',
                              'No records for today',
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    height: 65,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CognitiveProfilePage(),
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
                          'عرض تقرير التقدم العام',
                          'View Overall Progress',
                        ),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const HomePage()),
                        (route) => false,
                      );
                    },
                    child: Text(
                      state.tr('العودة للرئيسية', 'Back to Home'),
                      style: const TextStyle(
                        fontSize: 20,
                        color: Color(0xFF526577),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _summaryStat(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 16, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF123B66),
          ),
        ),
      ],
    );
  }

  Widget _resultRow(String title, int score) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: score / 100,
                minHeight: 12,
                backgroundColor: Colors.grey.shade200,
                color: const Color(0xFF159A9C),
              ),
            ),
          ),
          const SizedBox(width: 15),
          Text(
            '$score%',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF159A9C),
            ),
          ),
        ],
      ),
    );
  }
}
