import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import 'session_progress_page.dart';

class AttentionExercisePage extends StatefulWidget {
  const AttentionExercisePage({super.key});

  @override
  State<AttentionExercisePage> createState() => _AttentionExercisePageState();
}

class _AttentionExercisePageState extends State<AttentionExercisePage> {
  late Stopwatch stopwatch;
  int userSelected = -1;
  late int targetIndex;
  late List<IconData> gridShapes;

  @override
  void initState() {
    super.initState();
    stopwatch = Stopwatch()..start();
    int level = AppState.instance.userLevel;

    // توليد شبكة أشكال بناءً على المستوى
    if (level == 1) {
      gridShapes = [
        Icons.square_outlined,
        Icons.change_history,
        Icons.circle,
        Icons.star_border,
      ];
      targetIndex = 2;
    } else {
      gridShapes = [
        Icons.square_outlined,
        Icons.change_history,
        Icons.star_border,
        Icons.hexagon_outlined,
        Icons.pentagon_outlined,
        Icons.circle,
        Icons.square_outlined,
        Icons.change_history,
      ];
      targetIndex = 5;
    }
  }

  void _onShapeTap(int index) {
    if (userSelected != -1) return;
    stopwatch.stop();
    double timeSeconds = stopwatch.elapsedMilliseconds / 1000.0;
    setState(() => userSelected = index);

    bool isCorrect = index == targetIndex;
    AppState.instance.logExerciseAttempt(
      exerciseId: 'attention_${DateTime.now().millisecondsSinceEpoch}',
      domain: 'الانتباه',
      level: AppState.instance.userLevel,
      score: isCorrect ? 95 : 50,
      durationSeconds: timeSeconds,
    );

    Future.delayed(const Duration(milliseconds: 600), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SessionProgressPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text(state.tr('تمرين الانتباه', 'Attention Exercise')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              Text(
                state.tr(
                  'اضغط على "الدائرة" فور العثور عليها:',
                  'Tap the "Circle" as soon as you find it:',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123B66),
                ),
              ),
              const SizedBox(height: 40),
              // الشكل المستهدف للتوضيح
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFF159A9C).withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF159A9C), width: 2),
                ),
                child: const Icon(
                  Icons.circle,
                  size: 60,
                  color: Color(0xFF159A9C),
                ),
              ),
              const Spacer(),
              GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                itemCount: gridShapes.length,
                itemBuilder: (context, index) {
                  bool isSel = userSelected == index;
                  return GestureDetector(
                    onTap: () => _onShapeTap(index),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSel
                            ? (index == targetIndex
                                  ? Colors.green[100]
                                  : Colors.red[100])
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSel
                              ? (index == targetIndex
                                    ? Colors.green
                                    : Colors.red)
                              : Colors.grey.shade300,
                          width: 3,
                        ),
                      ),
                      child: Icon(
                        gridShapes[index],
                        size: 55,
                        color: const Color(0xFF123B66),
                      ),
                    ),
                  );
                },
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
