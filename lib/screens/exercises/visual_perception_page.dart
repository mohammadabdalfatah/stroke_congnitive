import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import 'session_progress_page.dart';

class VisualPerceptionPage extends StatefulWidget {
  const VisualPerceptionPage({super.key});

  @override
  State<VisualPerceptionPage> createState() => _VisualPerceptionPageState();
}

class _VisualPerceptionPageState extends State<VisualPerceptionPage> {
  late Stopwatch stopwatch;
  late IconData targetIcon;
  late List<IconData> options;

  @override
  void initState() {
    super.initState();
    stopwatch = Stopwatch()..start();
    _setupLevel();
  }

  void _setupLevel() {
    int level = AppState.instance.userLevel;

    final allIcons = [
      Icons.change_history,
      Icons.square_outlined,
      Icons.circle_outlined,
      Icons.pentagon_outlined,
      Icons.star_border,
      Icons.hexagon_outlined,
      Icons.crop_7_5,
      Icons.diamond_outlined,
    ];

    targetIcon = allIcons[0]; // المثلث كمثال أساسي

    if (level == 1) {
      options = [
        Icons.square_outlined,
        Icons.change_history,
        Icons.circle_outlined,
      ]..shuffle();
    } else if (level == 2) {
      options = [
        Icons.square_outlined,
        Icons.change_history,
        Icons.circle_outlined,
        Icons.star_border,
        Icons.pentagon_outlined,
      ]..shuffle();
    } else {
      options = List.from(allIcons)..shuffle();
    }
  }

  void _choose(IconData selectedIcon) {
    stopwatch.stop();
    double timeSpent = stopwatch.elapsedMilliseconds / 1000.0;

    bool isCorrect = selectedIcon == targetIcon;
    int score = isCorrect ? 95 : 40;

    AppState.instance.logExerciseAttempt(
      exerciseId: 'visual_${DateTime.now().millisecondsSinceEpoch}',
      domain: 'الإدراك البصري',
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
        title: Text(
          state.tr('تمرين الإدراك البصري', 'Visual Perception'),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                state.tr(
                  'أي شكل يطابق الشكل الأساسي؟',
                  'Which shape matches the base?',
                ),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123B66),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // الشكل الأساسي
              Center(
                child: Container(
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF159A9C),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 15,
                      ),
                    ],
                  ),
                  child: Icon(
                    targetIcon,
                    size: 100,
                    color: const Color(0xFF159A9C),
                  ),
                ),
              ),

              const Spacer(),

              // الخيارات
              Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: options.map((icon) {
                  return GestureDetector(
                    onTap: () => _choose(icon),
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Icon(
                        icon,
                        size: 60,
                        color: const Color(0xFF123B66),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
