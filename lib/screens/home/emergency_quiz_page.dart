import 'package:flutter/material.dart';

import '../../services/app_state.dart';

class EmergencyQuizPage extends StatefulWidget {
  const EmergencyQuizPage({super.key});

  @override
  State<EmergencyQuizPage> createState() => _EmergencyQuizPageState();
}

class _EmergencyQuizPageState extends State<EmergencyQuizPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<String> _questionsAr = [
    'هل تشعر بضعف مفاجئ أو تنميل في الوجه، خاصة في جانب واحد؟',
    'هل تجد صعوبة في رفع كلتا ذراعيك أو تشعر بضعف في أحدهما؟',
    'هل تجد صعوبة في التحدث أو فهم ما يقوله الآخرون؟',
    'هل تعاني من تشوش مفاجئ في الرؤية أو فقدانها في إحدى العينين أو كلتيهما؟',
    'هل تشعر بصداع شديد ومفاجئ بدون سبب معروف؟',
    'هل تعاني من فقدان التوازن أو دوار مفاجئ أو صعوبة في المشي؟',
  ];

  final List<String> _questionsEn = [
    'Do you feel sudden numbness or weakness in the face, especially on one side?',
    'Are you having trouble lifting both arms or feel weakness in one of them?',
    'Are you having trouble speaking or understanding what others are saying?',
    'Are you experiencing sudden blurred vision or loss of vision in one or both eyes?',
    'Do you have a sudden, severe headache with no known cause?',
    'Are you experiencing a sudden loss of balance, dizziness, or trouble walking?',
  ];

  final List<bool?> _answers = List.filled(6, null);

  void _next(bool answer) {
    setState(() {
      _answers[_currentPage] = answer;
    });

    if (_currentPage < 5) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _checkResult();
    }
  }

  void _checkResult() {
    bool hasSymptoms = _answers.contains(true);
    if (hasSymptoms) {
      _showEmergencyDialog();
      _sendReportToDoctor();
    } else {
      _showSafeDialog();
    }
  }

  void _sendReportToDoctor() {
    // محاكاة إرسال التقرير الفوري للطبيب عبر الـ API
    print(
      'URGENT: Sending emergency report to doctor for ${AppState.instance.patientName}...',
    );
  }

  void _showEmergencyDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.red[50],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.report_problem, color: Colors.red, size: 30),
            const SizedBox(width: 10),
            Text(
              AppState.instance.tr('تنبيه خطير!', 'Emergency Alert!'),
              style: const TextStyle(
                color: Colors.red,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          AppState.instance.tr(
            'بناءً على إجاباتك، تظهر عليك أعراض قد تشير إلى جلطة دماغية. يرجى التوجه إلى أقرب مستشفى فوراً أو الاتصال بالإسعاف.',
            'Based on your answers, you have symptoms of a stroke. Please go to the hospital immediately or call emergency services.',
          ),
          style: const TextStyle(
            fontSize: 22,
            height: 1.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text(
                AppState.instance.tr(
                  'فهمت، سأذهب فوراً',
                  'I understand, going now',
                ),
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
        ],
      ),
    ).then((_) => Navigator.pop(context));
  }

  void _showSafeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          AppState.instance.tr('لا توجد أعراض حرجة', 'No Critical Symptoms'),
        ),
        content: Text(
          AppState.instance.tr(
            'لم تظهر عليك أعراض الجلطة الشائعة حالياً. ومع ذلك، إذا شعرت بأي تعب مفاجئ مستقبلاً، لا تتردد في استخدام هذا التقييم أو التواصل مع طبيبك.',
            'You don\'t show common stroke symptoms right now. If you feel unwell, consult your doctor.',
          ),
          style: const TextStyle(fontSize: 20, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppState.instance.tr('إغلاق', 'Close'),
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
    ).then((_) => Navigator.pop(context));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final questions = state.locale.languageCode == 'ar'
        ? _questionsAr
        : _questionsEn;

    return Scaffold(
      appBar: AppBar(
        title: Text(state.tr('تقييم الأعراض', 'Symptom Assessment')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: (_currentPage + 1) / 6,
            backgroundColor: Colors.grey[200],
            color: const Color(0xFF159A9C),
            minHeight: 6,
          ),
        ),
      ),
      body: PageView.builder(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (page) => setState(() => _currentPage = page),
        itemCount: questions.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF159A9C),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  questions[index],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF123B66),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 60),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 70,
                        child: ElevatedButton(
                          onPressed: () => _next(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[400],
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: Text(
                            state.tr('نعم', 'Yes'),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: SizedBox(
                        height: 70,
                        child: ElevatedButton(
                          onPressed: () => _next(false),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[400],
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: Text(
                            state.tr('لا', 'No'),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
