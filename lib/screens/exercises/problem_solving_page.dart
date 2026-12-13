import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import 'session_progress_page.dart';

class ProblemSolvingPage extends StatefulWidget {
  const ProblemSolvingPage({super.key});

  @override
  State<ProblemSolvingPage> createState() => _ProblemSolvingPageState();
}

class _ProblemSolvingPageState extends State<ProblemSolvingPage> {
  late List<String> steps;
  late List<String> correctOrder;
  late Stopwatch stopwatch;

  @override
  void initState() {
    super.initState();
    stopwatch = Stopwatch()..start();
    _setupLevel();
  }

  void _setupLevel() {
    int level = AppState.instance.userLevel;

    // بيانات التمارين حسب المستويات
    if (level == 1) {
      correctOrder = [
        'الاستيقاظ',
        'غسل الوجه',
        'ارتداء الملابس',
        'تناول الطعام',
      ];
    } else if (level == 2) {
      correctOrder = [
        'الاستيقاظ',
        'الوضوء',
        'الصلاة',
        'تحضير الإفطار',
        'تناول الطعام',
        'غسل الأطباق',
      ];
    } else {
      correctOrder = [
        'الاستيقاظ',
        'ترتيب السرير',
        'الاستحمام',
        'تفريش الأسنان',
        'ارتداء الملابس',
        'الخروج للعمل',
        'ركوب السيارة',
        'بدء العمل',
      ];
    }

    steps = List.from(correctOrder)..shuffle();
  }

  void _finish() {
    stopwatch.stop();
    double timeSpent = stopwatch.elapsedMilliseconds / 1000.0;

    // حساب الدقة
    int correctCount = 0;
    for (int i = 0; i < steps.length; i++) {
      if (steps[i] == correctOrder[i]) correctCount++;
    }

    int score = ((correctCount / steps.length) * 100).round();

    AppState.instance.logExerciseAttempt(
      exerciseId: 'problem_solving_${DateTime.now().millisecondsSinceEpoch}',
      domain: 'حل المشكلات',
      level: AppState.instance.userLevel,
      score: score,
      durationSeconds: timeSpent,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const SessionProgressPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text(state.tr('تمرين حل المشكلات', 'Problem Solving')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              Text(
                state.tr(
                  'رتّب الخطوات اليومية بالترتيب الصحيح:',
                  'Arrange the steps in the correct order:',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123B66),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                state.tr(
                  '(اسحب العناصر للأعلى وللأسفل)',
                  '(Drag items up or down)',
                ),
                style: const TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ReorderableListView.builder(
                  itemCount: steps.length,
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (oldIndex < newIndex) newIndex -= 1;
                      final item = steps.removeAt(oldIndex);
                      steps.insert(newIndex, item);
                    });
                  },
                  itemBuilder: (context, index) {
                    return Container(
                      key: ValueKey(steps[index]),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF159A9C).withOpacity(0.3),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF159A9C),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          steps[index],
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF123B66),
                          ),
                        ),
                        trailing: const Icon(
                          Icons.drag_handle,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 65,
                child: ElevatedButton(
                  onPressed: _finish,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF159A9C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    state.tr('تأكيد الترتيب', 'Confirm Order'),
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
  }
}
