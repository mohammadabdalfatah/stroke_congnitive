import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import 'exercise_instructions_page.dart';
import 'session_summary_page.dart';

class SessionProgressPage extends StatelessWidget {
  const SessionProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final assigned = state.assignedDomains;

        int completedCount = 0;
        for (var domain in assigned) {
          if (state.isDomainCompletedToday(domain)) completedCount++;
        }

        double progress = assigned.isEmpty
            ? 0
            : completedCount / assigned.length;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.tr('تقدم الجلسة الحالية', 'Current Session Progress'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        state.tr('المهام المنجزة', 'Tasks Completed'),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF123B66),
                        ),
                      ),
                      Text(
                        '$completedCount / ${assigned.length}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF159A9C),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey.shade200,
                      color: const Color(0xFF159A9C),
                      minHeight: 14,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Expanded(
                    child: ListView.builder(
                      itemCount: assigned.length,
                      itemBuilder: (context, index) {
                        final domain = assigned[index];
                        final isDone = state.isDomainCompletedToday(domain);
                        return _taskItem(state.tr(domain, domain), isDone);
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 65,
                    child: ElevatedButton(
                      onPressed: () {
                        if (completedCount == assigned.length) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SessionSummaryPage(),
                            ),
                          );
                        } else {
                          try {
                            String nextDomain = assigned.firstWhere(
                              (d) => !state.isDomainCompletedToday(d),
                            );
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => _getPageForDomain(nextDomain),
                              ),
                            );
                          } catch (e) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SessionSummaryPage(),
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF159A9C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        elevation: 4,
                      ),
                      child: Text(
                        completedCount == assigned.length
                            ? state.tr(
                                'عرض ملخص الجلسة',
                                'View Session Summary',
                              )
                            : state.tr(
                                'متابعة التمرين التالي',
                                'Continue to Next Drill',
                              ),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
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

  Widget _getPageForDomain(String domain) {
    switch (domain) {
      case 'الذاكرة':
        return const ExerciseInstructionsPage(domain: 'الذاكرة');
      case 'الانتباه':
        return const ExerciseInstructionsPage(domain: 'الانتباه');
      case 'سرعة الاستجابة':
        return const ExerciseInstructionsPage(domain: 'سرعة الاستجابة');
      case 'حل المشكلات':
        return const ExerciseInstructionsPage(domain: 'حل المشكلات');
      case 'الإدراك البصري':
        return const ExerciseInstructionsPage(domain: 'الإدراك البصري');
      default:
        return const SessionSummaryPage();
    }
  }

  Widget _taskItem(String title, bool isDone) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: isDone ? const Color(0xFFF0FDFA) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDone
              ? const Color(0xFF159A9C).withOpacity(0.5)
              : Colors.grey.shade200,
          width: 2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: isDone ? FontWeight.bold : FontWeight.w500,
              color: isDone ? const Color(0xFF123B66) : Colors.grey.shade600,
            ),
          ),
          Icon(
            isDone ? Icons.check_circle : Icons.circle_outlined,
            color: isDone ? const Color(0xFF159A9C) : Colors.grey.shade300,
            size: 28,
          ),
        ],
      ),
    );
  }
}
