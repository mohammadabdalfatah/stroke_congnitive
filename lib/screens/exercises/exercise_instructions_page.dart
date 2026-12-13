import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import 'memory_exercise_page.dart';
import 'attention_exercise_page.dart';
import 'reaction_exercise_page.dart';
import 'problem_solving_page.dart';
import 'visual_perception_page.dart';
import 'language_exercise_page.dart';

class ExerciseInstructionsPage extends StatelessWidget {
  final String domain;
  const ExerciseInstructionsPage({super.key, required this.domain});

  Widget _getTargetPage() {
    switch (domain) {
      case 'الذاكرة':
        return const MemoryExercisePage();
      case 'الانتباه':
        return const AttentionExercisePage();
      case 'سرعة الاستجابة':
        return const ReactionExercisePage();
      case 'حل المشكلات':
        return const ProblemSolvingPage();
      case 'الإدراك البصري':
        return const VisualPerceptionPage();
      case 'اللغة':
        return const LanguageExercisePage();
      default:
        return const MemoryExercisePage();
    }
  }

  String _getInstructions(AppState state) {
    switch (domain) {
      case 'الذاكرة':
        return state.tr(
          'ستظهر أمامك مجموعة من الصور لعدة ثوانٍ.\nاحفظها جيداً لتحددها لاحقاً.',
          'Items will appear for a few seconds.\nMemorize them to select them later.',
        );
      case 'الانتباه':
        return state.tr(
          'ابحث عن الشكل المستهدف (الدائرة) بين الأشكال واضغط عليه مباشرة.',
          'Find and tap the circle shape among the distractors.',
        );
      case 'سرعة الاستجابة':
        return state.tr(
          'انتظر الشاشة... واضغط فور تحول الدائرة إلى اللون الأخضر بأسرع وقت.',
          'Wait... and tap immediately when the circle turns green.',
        );
      case 'حل المشكلات':
        return state.tr(
          'رتّب خطوات النشاط اليومي بالترتيب المنطقي الصحيح عبر الأسهم أو السحب.',
          'Order daily life steps logically using arrows or dragging.',
        );
      case 'الإدراك البصري':
        return state.tr(
          'طابق الشكل الهندسي الأساسي مع الشكل المماثل له من الخيارات.',
          'Match the base shape with the identical one from options.',
        );
      case 'اللغة':
        return state.tr(
          'ستظهر لك كلمة مكتوبة، اختر الصورة الصحيحة التي تعبر عنها من الخيارات.',
          'A word will appear, select the correct image that represents it.',
        );
      default:
        return '';
    }
  }

  IconData _getIcon() {
    switch (domain) {
      case 'اللغة':
        return Icons.translate;
      case 'حل المشكلات':
        return Icons.extension;
      case 'الإدراك البصري':
        return Icons.remove_red_eye;
      case 'الانتباه':
        return Icons.center_focus_strong;
      case 'سرعة الاستجابة':
        return Icons.bolt;
      default:
        return Icons.psychology;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.tr('تعليمات التمرين', 'Exercise Instructions'),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 15),
              Text(
                '${state.tr("تمرين", "Exercise")} $domain',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123B66),
                ),
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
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
                  children: [
                    Icon(_getIcon(), size: 85, color: const Color(0xFF159A9C)),
                    const SizedBox(height: 25),
                    Text(
                      _getInstructions(state),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        height: 1.6,
                        color: Color(0xFF526577),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 70,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => _getTargetPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF159A9C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    state.tr('فهمت، ابدأ الآن', 'Got it, Start Now'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
