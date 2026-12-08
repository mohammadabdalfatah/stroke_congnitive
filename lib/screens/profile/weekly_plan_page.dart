import 'package:flutter/material.dart';
import '../../services/app_state.dart';
import 'doctor_plan_page.dart';

class WeeklyPlanPage extends StatelessWidget {
  const WeeklyPlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final schedule = state.trainingDays;

        return Scaffold(
          appBar: AppBar(
            title: Text(state.tr('خطتي التأهيلية', 'My Rehab Plan')),
          ),
          body: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.tr('خطة هذا الأسبوع', 'Plan for This Week'),
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF123B66)),
                ),
                const SizedBox(height: 10),
                Text(
                  state.tr('الأيام المحددة للجلسات من قبل طبيبك:',
                      'Prescribed training days by your doctor:'),
                  style:
                      const TextStyle(fontSize: 18, color: Color(0xFF526577)),
                ),
                const SizedBox(height: 18),
                if (state.assignedExercises.isNotEmpty) ...[
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DoctorPlanPage()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDFA),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF159A9C).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.assignment_outlined,
                            color: Color(0xFF159A9C),
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.tr('تمارين الطبيب المعينة',
                                      'Doctor Assigned Exercises'),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF123B66),
                                  ),
                                ),
                                Text(
                                  state.tr(
                                    '${state.assignedExercises.length} تمرين - اضغط للعرض',
                                    '${state.assignedExercises.length} exercise(s) - tap to view',
                                  ),
                                  style: const TextStyle(
                                      fontSize: 13, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios,
                              size: 16, color: Color(0xFF159A9C)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Expanded(
                  child: ListView(
                    children: schedule.keys.map((day) {
                      bool isActive = schedule[day] ?? false;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                        decoration: BoxDecoration(
                          color: isActive
                              ? const Color(0xFF159A9C).withOpacity(0.05)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: isActive
                                ? const Color(0xFF159A9C)
                                : Colors.grey.shade200,
                            width: isActive ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                day,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: isActive
                                      ? const Color(0xFF159A9C)
                                      : Colors.grey,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (isActive)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      state.tr('يوجد جلسة', 'Session Active'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          color: Color(0xFF159A9C)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.check_circle,
                                      color: Color(0xFF159A9C)),
                                ],
                              )
                            else
                              Flexible(
                                child: Text(
                                  state.tr('يوم راحة', 'Rest Day'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 16, color: Colors.grey),
                                ),
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
