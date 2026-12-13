import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import 'assessment_pending_page.dart';

class TodaysSessionPage extends StatefulWidget {
  const TodaysSessionPage({super.key});

  @override
  State<TodaysSessionPage> createState() => _TodaysSessionPageState();
}

class _TodaysSessionPageState extends State<TodaysSessionPage> {
  int currentStep = 1;
  final Map<String, int> assessmentScores = {};

  final List<Map<String, dynamic>> assessmentSteps = [
    {
      'domain': 'الذاكرة',
      'title': 'اختبار الذاكرة الفورية',
      'desc': 'تذكر الأرقام التالية بالترتيب: 4 - 8 - 1',
      'options': ['4 - 8 - 1', '1 - 8 - 4', '4 - 1 - 8'],
      'correct': '4 - 8 - 1',
    },
    {
      'domain': 'الانتباه',
      'title': 'اختبار الانتباه البصري',
      'desc': 'حدد الحرف المختلف بين المجموعة التالية: ب ب ت ب',
      'options': ['ب', 'ت'],
      'correct': 'ت',
    },
    {
      'domain': 'سرعة الاستجابة',
      'title': 'اختبار سرعة رد الفعل',
      'desc': 'اضغط على الزر فور أن يتحول للون الأزرق',
      'options': ['استجابة سريعة (< 1 ث)', 'استجابة متأخرة (> 2 ث)'],
      'correct': 'استجابة سريعة (< 1 ث)',
    },
    {
      'domain': 'حل المشكلات',
      'title': 'اختبار التسلسل المنطقي',
      'desc': 'ما هو الشيء الذي نفعله أولاً عند الاستيقاظ؟',
      'options': ['فتح العينين والنهوض', 'الخروج للعمل', 'تناول العشاء'],
      'correct': 'فتح العينين والنهوض',
    },
    {
      'domain': 'الإدراك البصري',
      'title': 'اختبار تمييز الأشكال',
      'desc': 'أي شكل هندسي له ثلاثة أضلاع وزوايا؟',
      'options': ['المثلث', 'المربع', 'الدائرة'],
      'correct': 'المثلث',
    },
  ];

  void _answer(String selected) {
    final stepData = assessmentSteps[currentStep - 1];
    bool isCorrect = selected == stepData['correct'];
    assessmentScores[stepData['domain']] = isCorrect ? 85 : 45;

    if (currentStep < 5) {
      setState(() => currentStep++);
    } else {
      _finishAssessment();
    }
  }

  void _finishAssessment() {
    AppState.instance.saveInitialAssessment(assessmentScores);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AssessmentPendingPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final current = assessmentSteps[currentStep - 1];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.tr('الاختبار المعرفي الأولي', 'Initial Cognitive Assessment'),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${state.tr("المرحلة", "Step")} $currentStep ${state.tr("من 5", "of 5")}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF159A9C),
                    ),
                  ),
                  Text(
                    current['domain'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF123B66),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: currentStep / 5.0,
                color: const Color(0xFF159A9C),
                backgroundColor: Colors.grey.shade200,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 10),
              Text(
                state.tr(
                  'بعد إكمال الاختبار، يراجع المعالج نتائجك ويحدد خطة التدريب.',
                  'After the assessment, your therapist reviews the results and prepares your plan.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: Color(0xFF526577)),
              ),
              const SizedBox(height: 35),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.psychology,
                      size: 65,
                      color: Color(0xFF159A9C),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      current['title'],
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF123B66),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      current['desc'],
                      style: const TextStyle(
                        fontSize: 18,
                        color: Color(0xFF526577),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              ...((current['options'] as List<String>).map((opt) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: SizedBox(
                    height: 56,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFF159A9C),
                          width: 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => _answer(opt),
                      child: Text(
                        opt,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF123B66),
                        ),
                      ),
                    ),
                  ),
                );
              })),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
