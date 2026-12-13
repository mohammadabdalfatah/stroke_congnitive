import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../services/app_state.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});
  static const _navy = Color(0xFF123B66);
  static const _teal = Color(0xFF119A9B);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;
          final records = state.exerciseHistory
              .where((r) => !r.exerciseId.startsWith('init_eval_'))
              .toList();
          final assessments = state.activeUser?.assessments ?? [];
          return Scaffold(
            appBar: AppBar(
                title: Text(state.tr('متابعة تقدمي', 'My progress')),
                actions: [
                  IconButton(
                      onPressed: state.refreshPatientPortalData,
                      tooltip: state.tr('تحديث النتائج', 'Refresh results'),
                      icon: const Icon(Icons.refresh_rounded))
                ]),
            body: RefreshIndicator(
              onRefresh: () async {
                await state.refreshPatientPortalData();
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
                children: [
                  _scoreCard(context, state, records.length),
                  const SizedBox(height: 20),
                  _heading(state.tr(
                      'نشاط آخر 7 أيام', 'Activity over the last 7 days')),
                  const SizedBox(height: 10),
                  _weeklyChart(context, state, records),
                  if (assessments.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _heading(state.tr('سجل التقييمات', 'Assessment history')),
                    const SizedBox(height: 10),
                    ...assessments.map((item) => _assessmentCard(state, item)),
                  ],
                  const SizedBox(height: 22),
                  _heading(
                      state.tr('الأداء حسب المجال', 'Performance by domain')),
                  const SizedBox(height: 5),
                  Text(
                      state.tr(
                          'متوسط نتائج المحاولات المسجلة، أو درجة التقييم الأولي قبل بدء التدريب.',
                          'Average recorded exercise results, or initial assessment score before training.'),
                      style: TextStyle(
                          color: Colors.blueGrey.shade600,
                          fontSize: 12,
                          height: 1.45)),
                  const SizedBox(height: 14),
                  _skill(
                      context,
                      state.tr('الذاكرة', 'Memory'),
                      state.memoryScore,
                      records.any((r) => r.domain == 'الذاكرة')),
                  _skill(
                      context,
                      state.tr('الانتباه', 'Attention'),
                      state.attentionScore,
                      records.any((r) => r.domain == 'الانتباه')),
                  _skill(
                      context,
                      state.tr('سرعة الاستجابة', 'Reaction speed'),
                      state.reactionScore,
                      records.any((r) => r.domain == 'سرعة الاستجابة')),
                  _skill(
                      context,
                      state.tr('حل المشكلات', 'Problem solving'),
                      state.problemSolvingScore,
                      records.any((r) => r.domain == 'حل المشكلات')),
                  _skill(
                      context,
                      state.tr('الإدراك البصري', 'Visual perception'),
                      state.visualScore,
                      records.any((r) => r.domain == 'الإدراك البصري')),
                  const SizedBox(height: 12),
                  Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: const Color(0xFFEAF3FA),
                          borderRadius: BorderRadius.circular(14)),
                      child: Text(
                          state.tr(
                              'هذه المؤشرات لمتابعة الأداء فقط، ويقوم المعالج بتفسيرها ومراجعة الخطة.',
                              'These are progress indicators only. Your clinician interprets them and reviews your plan.'),
                          style: const TextStyle(
                              color: _navy, fontSize: 12, height: 1.5))),
                ],
              ),
            ),
          );
        },
      );

  Widget _scoreCard(BuildContext context, AppState state, int attempts) =>
      Container(
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [_navy, Color(0xFF117F8C)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft),
              borderRadius: BorderRadius.circular(20)),
          child: Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(state.tr('متوسط الأداء', 'Average performance'),
                      style: const TextStyle(
                          color: Color(0xFFD3EFF0),
                          fontSize: 13,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 5),
                  Text('${state.totalPercentage}%',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 33,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 3),
                  Text(
                      attempts == 0
                          ? state.tr(
                              'من التقييم الأولي', 'From initial assessment')
                          : state.tr('$attempts محاولة تدريب مسجلة',
                              '$attempts exercise attempt(s) recorded'),
                      style: const TextStyle(color: Colors.white, fontSize: 12))
                ])),
            const Icon(Icons.insights_rounded, color: Colors.white, size: 42)
          ]));

  Widget _heading(String text) => Text(text,
      style: const TextStyle(
          color: _navy, fontSize: 17, fontWeight: FontWeight.w800));

  Widget _assessmentCard(AppState state, PatientAssessmentSnapshot item) {
    final date = intl.DateFormat('d MMM yyyy', state.isArabic ? 'ar' : 'en')
        .format(item.assessedAt);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFDCE7ED)),
      ),
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
              color: const Color(0xFFEAF3FA),
              borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.assignment_turned_in_outlined,
              color: Color(0xFF1769AA)),
        ),
        const SizedBox(width: 11),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.type,
                style: const TextStyle(
                    color: _navy, fontSize: 13, fontWeight: FontWeight.w800)),
            Text(
                '$date · ${item.durationMinutes} ${state.tr('دقيقة', 'min')} · ${item.status}',
                style: const TextStyle(color: Color(0xFF607789), fontSize: 11)),
          ]),
        ),
        Text('${item.score}%',
            style: const TextStyle(
                color: _teal, fontSize: 17, fontWeight: FontWeight.w900)),
      ]),
    );
  }

  Widget _weeklyChart(
      BuildContext context, AppState state, List<ExerciseRecord> records) {
    final now = DateUtils.dateOnly(DateTime.now());
    final values = List<double?>.generate(7, (index) {
      final day = now.subtract(Duration(days: 6 - index));
      final dayRecords = records
          .where((r) => DateUtils.isSameDay(r.completedAt, day))
          .toList();
      if (dayRecords.isEmpty) return null;
      return dayRecords.fold<double>(0, (sum, r) => sum + r.score) /
          dayRecords.length;
    });
    final hasData = values.any((v) => v != null);
    final locale = state.isArabic ? 'ar' : 'en';
    return Container(
        padding: const EdgeInsets.fromLTRB(15, 16, 15, 12),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFDCE7ED))),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(
                state.tr('متوسط نتيجة التمارين لكل يوم',
                    'Average exercise score by day'),
                style: const TextStyle(
                    color: _navy, fontSize: 12, fontWeight: FontWeight.w700)),
            if (hasData)
              Text(state.tr('من 100', 'out of 100'),
                  style:
                      const TextStyle(color: Color(0xFF607789), fontSize: 11))
          ]),
          const SizedBox(height: 18),
          if (!hasData)
            SizedBox(
                height: 118,
                child: Center(
                    child: Text(
                        state.tr('ستظهر النتائج هنا بعد تنفيذ التمارين.',
                            'Results will appear here after you complete exercises.'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Color(0xFF607789), fontSize: 13))))
          else
            SizedBox(
                height: 118,
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (index) {
                      final value = values[index];
                      final date = now.subtract(Duration(days: 6 - index));
                      return Expanded(
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                            if (value != null)
                              Text('${value.round()}%',
                                  style: const TextStyle(
                                      color: _navy,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700))
                            else
                              const SizedBox(height: 13),
                            const SizedBox(height: 4),
                            Container(
                                width: 18,
                                height:
                                    value == null ? 5 : 12 + (value / 100 * 68),
                                decoration: BoxDecoration(
                                    color: value == null
                                        ? const Color(0xFFE4ECEF)
                                        : _teal
                                            .withOpacity(index == 6 ? 1 : .62),
                                    borderRadius: BorderRadius.circular(8))),
                            const SizedBox(height: 7),
                            Text(intl.DateFormat('EEE', locale).format(date),
                                style: TextStyle(
                                    color: Colors.blueGrey.shade600,
                                    fontSize: 10)),
                          ]));
                    }))),
        ]));
  }

  Widget _skill(
          BuildContext context, String title, int score, bool hasTraining) =>
      Container(
          margin: const EdgeInsets.only(bottom: 9),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFDCE7ED))),
          child: Column(children: [
            Row(children: [
              Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          color: _navy,
                          fontSize: 14,
                          fontWeight: FontWeight.w700))),
              Text('$score%',
                  style: const TextStyle(
                      color: _teal, fontSize: 15, fontWeight: FontWeight.w800))
            ]),
            const SizedBox(height: 5),
            Row(children: [
              Expanded(
                  child: Text(hasTraining ? 'نتائج التمارين' : 'التقييم الأولي',
                      style: TextStyle(
                          color: Colors.blueGrey.shade500, fontSize: 10))),
              Text('100%',
                  style:
                      TextStyle(color: Colors.blueGrey.shade500, fontSize: 10))
            ]),
            const SizedBox(height: 8),
            ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: LinearProgressIndicator(
                    value: (score.clamp(0, 100)) / 100,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE7EEF1),
                    color: _teal))
          ]));
}
