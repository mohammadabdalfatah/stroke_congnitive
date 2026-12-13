import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import 'session_progress_page.dart';

class ReactionExercisePage extends StatefulWidget {
  const ReactionExercisePage({super.key});

  @override
  State<ReactionExercisePage> createState() => _ReactionExercisePageState();
}

class _ReactionExercisePageState extends State<ReactionExercisePage> {
  bool isReady = false;
  Timer? delayTimer;
  late Stopwatch stopwatch;
  String info = '';

  @override
  void initState() {
    super.initState();
    stopwatch = Stopwatch();
    info = AppState.instance.tr(
      'ركّز... انتظر ظهور اللون الأخضر',
      'Focus... wait for the Green color',
    );

    int delay = 2 + Random().nextInt(3);
    delayTimer = Timer(Duration(seconds: delay), () {
      if (mounted) {
        setState(() {
          isReady = true;
          info = AppState.instance.tr('إضغط الآن!', 'TAP NOW!');
          stopwatch.start();
        });
      }
    });
  }

  void _tap() {
    if (!isReady) return;
    stopwatch.stop();

    int ms = stopwatch.elapsedMilliseconds;
    double sec = ms / 1000.0;

    // درجة احترافية بناءً على سرعة الاستجابة السريرية
    int score;
    if (ms < 500)
      score = 100;
    else if (ms < 800)
      score = 85;
    else if (ms < 1200)
      score = 70;
    else
      score = 55;

    AppState.instance.logExerciseAttempt(
      exerciseId: 'reaction_${DateTime.now().millisecondsSinceEpoch}',
      domain: 'سرعة الاستجابة',
      level: AppState.instance.userLevel,
      score: score,
      durationSeconds: sec,
    );

    _showResultDialog(ms, score);
  }

  void _showResultDialog(int ms, int score) {
    final state = AppState.instance;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          state.tr('استجابة ممتازة!', 'Great Reaction!'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Color(0xFF159A9C),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${state.tr("زمن الاستجابة:", "Time:")} $ms ${state.tr("ملي ثانية", "ms")}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Text(
              '${state.tr("الدرجة:", "Score:")} $score%',
              style: const TextStyle(fontSize: 20, color: Color(0xFF526577)),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF159A9C),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SessionProgressPage(),
                  ),
                );
              },
              child: Text(
                state.tr('متابعة الجلسة', 'Continue Session'),
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    delayTimer?.cancel();
    stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text(state.tr('تمرين سرعة الاستجابة', 'Reaction Speed')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Text(
                info,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123B66),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _tap,
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    color: isReady ? Colors.green : Colors.grey.shade200,
                    shape: BoxShape.circle,
                    boxShadow: [
                      if (isReady)
                        BoxShadow(
                          color: Colors.green.withOpacity(0.4),
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                      ),
                    ],
                    border: Border.all(color: Colors.white, width: 8),
                  ),
                  child: Center(
                    child: Icon(
                      isReady ? Icons.touch_app : Icons.timer_outlined,
                      size: 100,
                      color: isReady ? Colors.white : Colors.grey.shade400,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                state.tr(
                  'هذا التمرين يقيس سرعة معالجة الدماغ للمثيرات البصرية.',
                  'This drill measures brain processing speed of visual stimuli.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
