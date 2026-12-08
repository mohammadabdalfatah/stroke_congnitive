import 'package:flutter/material.dart';
import '../../services/app_state.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final hasRecords = state.exerciseHistory.isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            title: Text(state.tr('تقدمي', 'My Progress')),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.tr('النقاط المعرفية (Cognitive Score)', 'Cognitive Score'),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF123B66)),
                ),
                const SizedBox(height: 20),
                
                // حاوية الرسم البياني (محاكاة للشاشة 15)
                Container(
                  padding: const EdgeInsets.all(20),
                  height: 250,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${state.totalPercentage}%', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF159A9C))),
                          const Icon(Icons.trending_up, color: Colors.green, size: 30),
                        ],
                      ),
                      const Spacer(),
                      // رسم بياني بسيط (خطوط)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(7, (index) {
                          double height = 40.0 + (index * 15.0) % 100;
                          if (!hasRecords) height = 10;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                    width: 12,
                                    height: height,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF159A9C).withOpacity(index == 6 ? 1 : 0.3),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      'أسبوع ${index + 1}',
                                      maxLines: 1,
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                Text(
                  state.tr('مستوى الأداء في المهارات', 'Skill Performance Levels'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                _skillProgressRow(state.tr('الذاكرة', 'Memory'), state.memoryScore),
                _skillProgressRow(state.tr('الانتباه', 'Attention'), state.attentionScore),
                _skillProgressRow(state.tr('سرعة الاستجابة', 'Speed'), state.reactionScore),
                _skillProgressRow(state.tr('حل المشكلات', 'Solving'), state.problemSolvingScore),
                _skillProgressRow(state.tr('الإدراك البصري', 'Visual'), state.visualScore),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _skillProgressRow(String title, int score) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Text('$score%', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF159A9C))),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: score / 100,
              minHeight: 12,
              backgroundColor: Colors.grey.shade200,
              color: const Color(0xFF159A9C),
            ),
          ),
        ],
      ),
    );
  }
}
