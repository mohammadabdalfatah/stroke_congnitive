import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import 'exercise_instructions_page.dart';

class ExercisesLibraryPage extends StatelessWidget {
  const ExercisesLibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final assigned = state.assignedDomains.toSet();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.tr('مكتبة التمارين المعرفية', 'Cognitive Exercises Library'),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            Text(
              state.tr(
                'المجالات التي حددها المعالج ضمن خطتك:',
                'Domains selected by your therapist:',
              ),
              style: const TextStyle(fontSize: 20, color: Color(0xFF526577)),
            ),
            const SizedBox(height: 20),
            if (assigned.contains('الذاكرة'))
              _domainCard(
                context: context,
                title: state.tr('الذاكرة', 'Memory'),
                desc: state.tr(
                  'تذكر واسترجاع الصور والأشكال المتطابقة',
                  'Remembering and matching shapes',
                ),
                icon: Icons.psychology,
                score: state.memoryScore,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const ExerciseInstructionsPage(domain: 'الذاكرة'),
                  ),
                ),
              ),
            if (assigned.contains('الانتباه'))
              _domainCard(
                context: context,
                title: state.tr('الانتباه والتركيز', 'Attention & Focus'),
                desc: state.tr(
                  'تحديد الرموز المستهدفة وسط المشتتات',
                  'Target detection among distractors',
                ),
                icon: Icons.center_focus_strong,
                score: state.attentionScore,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const ExerciseInstructionsPage(domain: 'الانتباه'),
                  ),
                ),
              ),
            if (assigned.contains('سرعة الاستجابة'))
              _domainCard(
                context: context,
                title: state.tr('سرعة الاستجابة', 'Reaction Speed'),
                desc: state.tr(
                  'قياس زمن رد الفعل اللحظي بالمللي ثانية',
                  'Millisecond response time test',
                ),
                icon: Icons.bolt,
                score: state.reactionScore,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ExerciseInstructionsPage(
                      domain: 'سرعة الاستجابة',
                    ),
                  ),
                ),
              ),
            if (assigned.contains('حل المشكلات'))
              _domainCard(
                context: context,
                title: state.tr('حل المشكلات والتسلسل', 'Problem Solving'),
                desc: state.tr(
                  'ترتيب خطوات المهام اليومية بالمنطق السليم',
                  'Ordering daily logical steps',
                ),
                icon: Icons.extension,
                score: state.problemSolvingScore,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const ExerciseInstructionsPage(domain: 'حل المشكلات'),
                  ),
                ),
              ),
            if (assigned.contains('الإدراك البصري'))
              _domainCard(
                context: context,
                title: state.tr('الإدراك البصري والمكاني', 'Visual Perception'),
                desc: state.tr(
                  'مطابقة الأشكال الهندسية وتحديد التطابق',
                  'Geometric shape matching',
                ),
                icon: Icons.remove_red_eye,
                score: state.visualScore,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ExerciseInstructionsPage(
                      domain: 'الإدراك البصري',
                    ),
                  ),
                ),
              ),
            if (assigned.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 32),
                child: Text(
                  state.tr(
                    'لم يحدد المعالج مجالات التدريب بعد.',
                    'Your therapist has not selected training domains yet.',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF526577),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _domainCard({
    required BuildContext context,
    required String title,
    required String desc,
    required IconData icon,
    required int score,
    required VoidCallback onTap,
  }) {
    final state = AppState.instance;
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF159A9C).withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        leading: CircleAvatar(
          radius: 32,
          backgroundColor: const Color(0xFF159A9C).withOpacity(0.1),
          child: Icon(icon, size: 35, color: const Color(0xFF159A9C)),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF123B66),
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                desc,
                style: const TextStyle(fontSize: 16, color: Color(0xFF526577)),
              ),
              if (score > 0) ...[
                const SizedBox(height: 6),
                Text(
                  '${state.tr("أفضل نتيجة:", "Best Score:")} $score%',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF159A9C),
                  ),
                ),
              ],
            ],
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Color(0xFF159A9C),
          size: 22,
        ),
        onTap: onTap,
      ),
    );
  }
}
