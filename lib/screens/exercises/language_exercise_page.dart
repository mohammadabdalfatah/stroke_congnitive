import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import 'session_progress_page.dart';

class LanguageExercisePage extends StatefulWidget {
  const LanguageExercisePage({super.key});

  @override
  State<LanguageExercisePage> createState() => _LanguageExercisePageState();
}

class _LanguageExercisePageState extends State<LanguageExercisePage> {
  late Stopwatch stopwatch;
  late String targetWord;
  late String targetWordEn;
  late IconData targetIcon;
  late List<Map<String, dynamic>> options;
  int? selectedIndex;
  bool? isCorrect;

  @override
  void initState() {
    super.initState();
    stopwatch = Stopwatch()..start();
    _setupLevel();
  }

  void _setupLevel() {
    final library = [
      {
        'nameAr': 'تفاحة',
        'nameEn': 'Apple',
        'icon': Icons.apple,
        'color': Colors.red,
      },
      {
        'nameAr': 'سيارة',
        'nameEn': 'Car',
        'icon': Icons.directions_car,
        'color': Colors.blue,
      },
      {
        'nameAr': 'منزل',
        'nameEn': 'House',
        'icon': Icons.home,
        'color': Colors.brown,
      },
      {
        'nameAr': 'كتاب',
        'nameEn': 'Book',
        'icon': Icons.menu_book,
        'color': Colors.deepPurple,
      },
      {
        'nameAr': 'ساعة',
        'nameEn': 'Clock',
        'icon': Icons.access_time,
        'color': Colors.blueGrey,
      },
      {
        'nameAr': 'شجرة',
        'nameEn': 'Tree',
        'icon': Icons.park,
        'color': Colors.green,
      },
    ];

    library.shuffle();
    final target = library.first;
    targetWord = target['nameAr'] as String;
    targetWordEn = target['nameEn'] as String;
    targetIcon = target['icon'] as IconData;

    int level = AppState.instance.userLevel;
    int optionCount = level == 1 ? 2 : (level == 2 ? 4 : 6);

    options = library.take(optionCount).toList()..shuffle();
  }

  void _onOptionTap(int index) {
    if (selectedIndex != null) return;

    setState(() {
      selectedIndex = index;
      isCorrect = options[index]['icon'] == targetIcon;
    });

    stopwatch.stop();
    double timeSpent = stopwatch.elapsedMilliseconds / 1000.0;
    int score = isCorrect! ? 95 : 45;

    AppState.instance.logExerciseAttempt(
      exerciseId: 'language_${DateTime.now().millisecondsSinceEpoch}',
      domain: 'اللغة',
      level: AppState.instance.userLevel,
      score: score,
      durationSeconds: timeSpent,
    );

    Future.delayed(const Duration(milliseconds: 1000), () {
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
        title: Text(state.tr('تمرين اللغة والفهم', 'Language Exercise')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                state.tr(
                  'اختر الصورة التي تعبر عن الكلمة التالية:',
                  'Select the picture for the word:',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, color: Color(0xFF526577)),
              ),
              const SizedBox(height: 30),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF159A9C).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF159A9C),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    state.tr(targetWord, targetWordEn),
                    style: const TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF123B66),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                itemCount: options.length,
                itemBuilder: (context, index) {
                  bool isThisSelected = selectedIndex == index;
                  Color borderColor = Colors.grey.shade300;
                  if (isThisSelected) {
                    borderColor = isCorrect! ? Colors.green : Colors.red;
                  }

                  return GestureDetector(
                    onTap: () => _onOptionTap(index),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: borderColor,
                          width: isThisSelected ? 5 : 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            options[index]['icon'],
                            size: 80,
                            color: options[index]['color'],
                          ),
                          if (isThisSelected)
                            Icon(
                              isCorrect! ? Icons.check_circle : Icons.cancel,
                              color: isCorrect! ? Colors.green : Colors.red,
                              size: 40,
                            ),
                        ],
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
