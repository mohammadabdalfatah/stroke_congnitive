import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../services/app_state.dart';
import 'doctor_plan_page.dart';

class WeeklyPlanPage extends StatelessWidget {
  const WeeklyPlanPage({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;
          final sessions = state.activeUser?.appointments ?? [];
          final upcoming = sessions
              .where((s) =>
                  s.status == 'مجدولة' && s.scheduledAt.isAfter(DateTime.now()))
              .toList()
            ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
          final history = sessions
              .where((s) =>
                  s.status != 'مجدولة' ||
                  !s.scheduledAt.isAfter(DateTime.now()))
              .toList()
            ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
          return Scaffold(
            appBar: AppBar(
                title: Text(state.tr('المواعيد وخطتي', 'Appointments & Plan')),
                actions: [
                  IconButton(
                      tooltip: state.tr('تحديث', 'Refresh'),
                      onPressed: () => state.refreshPatientPortalData(),
                      icon: const Icon(Icons.refresh_rounded))
                ]),
            body: RefreshIndicator(
              onRefresh: state.refreshPatientPortalData,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 26),
                children: [
                  _intro(state, upcoming.length),
                  const SizedBox(height: 22),
                  _heading(
                      state.tr('المواعيد القادمة', 'Upcoming appointments'),
                      Icons.event_available_rounded),
                  const SizedBox(height: 10),
                  if (upcoming.isEmpty)
                    _empty(state.tr(
                        'لا توجد مواعيد قادمة. سيظهر الموعد هنا بعد أن يحدده المعالج من بوابة الويب.',
                        'No upcoming appointments. Your clinician will add them from the web portal.'))
                  else
                    ...upcoming.map(
                        (s) => _sessionCard(context, state, s, upcoming: true)),
                  const SizedBox(height: 22),
                  _heading(state.tr('التمارين المعتمدة', 'Assigned exercises'),
                      Icons.fitness_center_rounded,
                      trailing: TextButton(
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const DoctorPlanPage())),
                          child: Text(state.tr('فتح الخطة', 'Open plan')))),
                  const SizedBox(height: 10),
                  if (state.assignedExercises.isEmpty)
                    _empty(state.tr(
                        'لا توجد تمارين معتمدة بعد. ستظهر هنا التمارين التي يضيفها المعالج إلى خطتك.',
                        'No exercises have been assigned yet. Exercises added by your clinician will appear here.'))
                  else
                    _exerciseSummary(context, state),
                  if (history.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    _heading(state.tr('سجل الجلسات', 'Session history'),
                        Icons.history_rounded),
                    const SizedBox(height: 10),
                    ...history.map((s) =>
                        _sessionCard(context, state, s, upcoming: false)),
                  ],
                  const SizedBox(height: 12),
                  Text(
                      state.tr(
                          'تُحدّث المواعيد والتمارين من قبل المعالج، ويمكنك سحب الشاشة للأسفل لمزامنة آخر تحديث.',
                          'Appointments and exercises are managed by your clinician. Pull down to sync the latest updates.'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.blueGrey.shade600,
                          fontSize: 12,
                          height: 1.55)),
                ],
              ),
            ),
          );
        },
      );

  Widget _intro(AppState state, int count) => Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF123B66), Color(0xFF117F8C)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft),
          borderRadius: BorderRadius.circular(21)),
      child: Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(state.tr('جدول تأهيلك', 'Your rehabilitation schedule'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text(state.tr('$count موعد قادم', '$count upcoming appointment(s)'),
              style: const TextStyle(color: Color(0xFFE3F6F7), fontSize: 13))
        ])),
        const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 37)
      ]));

  Widget _heading(String title, IconData icon, {Widget? trailing}) =>
      Row(children: [
        Icon(icon, color: const Color(0xFF119A9B), size: 21),
        const SizedBox(width: 8),
        Expanded(
            child: Text(title,
                style: const TextStyle(
                    color: Color(0xFF123B66),
                    fontSize: 16,
                    fontWeight: FontWeight.w800))),
        if (trailing != null) trailing
      ]);

  Widget _sessionCard(
      BuildContext context, AppState state, ScheduledRehabSession session,
      {required bool upcoming}) {
    final locale = state.isArabic ? 'ar' : 'en';
    final day = intl.DateFormat('EEEE، d MMMM yyyy', locale)
        .format(session.scheduledAt);
    final time = intl.DateFormat('jm', locale).format(session.scheduledAt);
    final color = upcoming ? const Color(0xFF119A9B) : const Color(0xFF708394);
    return Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFDCE7ED))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: color.withOpacity(.1),
                  borderRadius: BorderRadius.circular(14)),
              child: Icon(
                  upcoming
                      ? Icons.event_available_rounded
                      : Icons.event_note_rounded,
                  color: color)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(session.type,
                    style: const TextStyle(
                        color: Color(0xFF123B66),
                        fontSize: 14,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text('$day · $time',
                    style: const TextStyle(
                        color: Color(0xFF526A7C), fontSize: 12)),
                const SizedBox(height: 3),
                Text(
                    '${session.durationMinutes} ${state.tr('دقيقة', 'minutes')} · ${session.status}',
                    style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w700))
              ]))
        ]));
  }

  Widget _exerciseSummary(BuildContext context, AppState state) => Column(
      children: state.assignedExercises
          .map((item) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: const Color(0xFFDCE7ED))),
              child: Row(children: [
                Container(
                    width: 39,
                    height: 39,
                    decoration: BoxDecoration(
                        color: item.isCompleted
                            ? const Color(0xFFEAF7F0)
                            : const Color(0xFFEAF3FA),
                        borderRadius: BorderRadius.circular(12)),
                    child: Icon(
                        item.isCompleted
                            ? Icons.check_rounded
                            : Icons.extension_rounded,
                        color: item.isCompleted
                            ? const Color(0xFF26855B)
                            : const Color(0xFF1769AA))),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Color(0xFF123B66),
                              fontWeight: FontWeight.w700,
                              fontSize: 13)),
                      Text(item.domain,
                          style: const TextStyle(
                              color: Color(0xFF62798A), fontSize: 11))
                    ])),
                Text(
                    item.isCompleted
                        ? state.tr('مكتمل', 'Done')
                        : state.tr('قيد التنفيذ', 'In progress'),
                    style: TextStyle(
                        color: item.isCompleted
                            ? const Color(0xFF26855B)
                            : const Color(0xFF1769AA),
                        fontSize: 11,
                        fontWeight: FontWeight.w700))
              ])))
          .toList());

  Widget _empty(String text) => Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDCE7ED))),
      child: Row(children: [
        const Icon(Icons.info_outline_rounded, color: Color(0xFF119A9B)),
        const SizedBox(width: 10),
        Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: Color(0xFF526A7C), fontSize: 13, height: 1.5)))
      ]));
}
