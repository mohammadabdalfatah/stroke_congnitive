import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import 'session_progress_page.dart';

class MemoryExercisePage extends StatefulWidget {
  const MemoryExercisePage({super.key});

  @override
  State<MemoryExercisePage> createState() => _MemoryExercisePageState();
}

class _MemoryExercisePageState extends State<MemoryExercisePage> {
  int secondsRemaining = 5;
  Timer? timer;
  bool isMemorizing = true;
  late List<Map<String, dynamic>> targetItems;
  late List<Map<String, dynamic>> allChoices;
  Set<int> selectedIndices = {};
  late Stopwatch stopwatch;

  @override
  void initState() {
    super.initState();
    stopwatch = Stopwatch();
    _startExercise();
  }

  void _startExercise() {
    int level = AppState.instance.userLevel;

    // مكتبة الصور والألوان للتمرين - مراعاة التباين والوضوح لمرضى الجلطات
    final library = [
      {'name': 'تفاحة', 'icon': Icons.apple, 'color': Colors.red},
      {'name': 'سيارة', 'icon': Icons.directions_car, 'color': Colors.blue},
      {'name': 'شجرة', 'icon': Icons.park, 'color': Colors.green},
      {'name': 'مفتاح', 'icon': Icons.vpn_key, 'color': Colors.amber},
      {'name': 'منزل', 'icon': Icons.home, 'color': Colors.brown},
      {'name': 'كرة', 'icon': Icons.sports_soccer, 'color': Colors.black87},
      {'name': 'كتاب', 'icon': Icons.menu_book, 'color': Colors.deepPurple},
      {'name': 'ساعة', 'icon': Icons.access_time, 'color': Colors.blueGrey},
    ];

    // تحديد عدد العناصر بناءً على مستوى المريض (التدرج في الصعوبة)
    int targetCount = level == 1 ? 3 : (level == 2 ? 4 : 6);

    final shuffledLibrary = List<Map<String, dynamic>>.from(library)..shuffle();
    targetItems = shuffledLibrary.take(targetCount).toList();

    allChoices = List<Map<String, dynamic>>.from(library)..shuffle();

    secondsRemaining = 5;
    isMemorizing = true;
    selectedIndices.clear();

    // مؤقت الحفظ
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsRemaining > 1) {
        if (mounted) setState(() => secondsRemaining--);
      } else {
        t.cancel();
        if (mounted) {
          setState(() {
            isMemorizing = false;
            stopwatch.reset();
            stopwatch.start();
          });
        }
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    stopwatch.stop();
    super.dispose();
  }

  void _finish() {
    stopwatch.stop();
    double timeSpent = stopwatch.elapsedMilliseconds / 1000.0;

    int correct = 0;
    for (var idx in selectedIndices) {
      if (targetItems.any((item) => item['name'] == allChoices[idx]['name'])) {
        correct++;
      }
    }

    // حساب النتيجة بناءً على الدقة
    int score = ((correct / targetItems.length) * 100).round();

    // تسجيل المحاولة الحقيقية والوقت المستغرق في ملف المريض (متطلب الطبيب)
    AppState.instance.logExerciseAttempt(
      exerciseId: 'memory_${DateTime.now().millisecondsSinceEpoch}',
      domain: 'الذاكرة',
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
          state.tr('تمرين الذاكرة', 'Memory Exercise'),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                state.tr(
                  isMemorizing
                      ? 'تذكر الصور التالية جيداً:'
                      : 'اختر الصور التي ظهرت سابقاً:',
                  isMemorizing
                      ? 'Memorize these images:'
                      : 'Select images you saw earlier:',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123B66),
                ),
              ),
              const SizedBox(height: 30),
              if (isMemorizing) ...[
                _buildTimerView(),
                const SizedBox(height: 40),
                Expanded(
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                        ),
                    itemCount: targetItems.length,
                    itemBuilder: (context, index) =>
                        _imageCard(targetItems[index], false),
                  ),
                ),
              ] else ...[
                Expanded(
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                        ),
                    itemCount: allChoices.length,
                    itemBuilder: (context, index) {
                      bool isSelected = selectedIndices.contains(index);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              selectedIndices.remove(index);
                            } else {
                              selectedIndices.add(index);
                            }
                          });
                        },
                        child: _imageCard(allChoices[index], isSelected),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 65,
                  child: ElevatedButton(
                    onPressed: selectedIndices.isEmpty ? null : _finish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF159A9C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 5,
                    ),
                    child: Text(
                      state.tr('تأكيد الإجابة', 'Confirm Answer'),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimerView() {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 110,
          height: 110,
          child: CircularProgressIndicator(
            value: secondsRemaining / 5,
            strokeWidth: 10,
            color: const Color(0xFF159A9C),
            backgroundColor: Colors.grey[200],
          ),
        ),
        Text(
          '0$secondsRemaining',
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Color(0xFF159A9C),
          ),
        ),
      ],
    );
  }

  Widget _imageCard(Map<String, dynamic> item, bool isSelected) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isSelected ? const Color(0xFF159A9C) : Colors.grey.shade200,
          width: isSelected ? 5 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Center(child: Icon(item['icon'], size: 65, color: item['color'])),
    );
  }
}
