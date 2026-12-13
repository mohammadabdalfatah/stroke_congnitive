import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../services/app_state.dart';
import '../profile/progress_page.dart';
import '../profile/weekly_plan_page.dart';
import '../profile/profile_page.dart';
import '../profile/notifications_page.dart';
import '../profile/doctor_plan_page.dart';
import '../exercises/todays_session_page.dart';

const _navy = Color(0xFF123B66);
const _teal = Color(0xFF119A9B);

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  @override
  void initState() {
    super.initState();
    AppState.instance.refreshPatientPortalData();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;
          final pages = [
            _HomeDashboard(
                onSchedule: () => _select(2), onProfile: () => _select(3)),
            const ProgressPage(),
            const WeeklyPlanPage(),
            const ProfilePage(),
          ];
          return Scaffold(
            body: IndexedStack(index: _currentIndex, children: pages),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: _select,
              destinations: [
                NavigationDestination(
                    icon: const Icon(Icons.grid_view_rounded),
                    label: state.tr('الرئيسية', 'Home')),
                NavigationDestination(
                    icon: const Icon(Icons.insights_rounded),
                    label: state.tr('تقدمي', 'Progress')),
                NavigationDestination(
                    icon: const Icon(Icons.calendar_month_rounded),
                    label: state.tr('المواعيد', 'Schedule')),
                NavigationDestination(
                    icon: const Icon(Icons.person_rounded),
                    label: state.tr('حسابي', 'Profile')),
              ],
            ),
          );
        },
      );

  void _select(int index) {
    setState(() => _currentIndex = index);
    if (index == 2) AppState.instance.refreshPatientPortalData();
  }
}

class _HomeDashboard extends StatelessWidget {
  final VoidCallback onSchedule;
  final VoidCallback onProfile;
  const _HomeDashboard({required this.onSchedule, required this.onProfile});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;
          final patient = state.activeUser;
          final exercises = state.assignedExercises;
          final upcoming = patient?.appointments
                  .where((a) =>
                      a.status == 'مجدولة' &&
                      a.scheduledAt.isAfter(DateTime.now()))
                  .toList() ??
              [];
          upcoming.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
          final next = upcoming.isEmpty ? null : upcoming.first;
          return SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                await state.refreshPatientPortalData();
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
                children: [
                  Row(children: [
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(
                              state.tr(
                                  'مسارك التأهيلي', 'Your recovery journey'),
                              style: const TextStyle(
                                  color: _teal,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(height: 3),
                          Text(
                              '${state.tr('أهلاً،', 'Hello,')} ${state.patientName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: _navy,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800)),
                        ])),
                    IconButton.filledTonal(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const NotificationsPage())),
                        icon: const Icon(Icons.notifications_none_rounded)),
                    const SizedBox(width: 8),
                    InkWell(
                        onTap: onProfile,
                        borderRadius: BorderRadius.circular(30),
                        child: const CircleAvatar(
                            radius: 23,
                            backgroundColor: _navy,
                            child: Icon(Icons.person_rounded,
                                color: Colors.white))),
                  ]),
                  const SizedBox(height: 20),
                  _welcomeCard(state),
                  const SizedBox(height: 15),
                  _sectionHeader(state.tr('موعدك القادم', 'Next appointment'),
                      state.tr('عرض الجدول', 'View schedule'), onSchedule),
                  const SizedBox(height: 10),
                  if (next == null)
                    _emptyAppointment(context, state, onSchedule)
                  else
                    _appointmentCard(context, state, next),
                  const SizedBox(height: 22),
                  _sectionHeader(
                      state.tr('خطة التمارين', 'Your exercise plan'),
                      state.tr('عرض الخطة', 'Open plan'),
                      () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const DoctorPlanPage()))),
                  const SizedBox(height: 10),
                  if (exercises.isEmpty)
                    _emptyExercises(context, state)
                  else ...[
                    _exerciseProgress(
                        context,
                        state,
                        exercises.where((e) => e.isCompleted).length,
                        exercises.length),
                    const SizedBox(height: 10),
                    ...exercises
                        .take(3)
                        .map((item) => _exerciseTile(context, state, item)),
                    if (exercises.length > 3)
                      TextButton(
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const DoctorPlanPage())),
                          child: Text(state.tr(
                              'عرض كل التمارين (${exercises.length})',
                              'View all ${exercises.length} exercises'))),
                  ],
                  const SizedBox(height: 22),
                  _sectionHeader(
                      state.tr('خطوات سريعة', 'Quick actions'), '', () {}),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                        child: _quickAction(
                            context,
                            state.tr('ابدأ التقييم', 'Start assessment'),
                            Icons.psychology_alt_rounded,
                            const Color(0xFF7555C7),
                            () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const TodaysSessionPage())))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _quickAction(
                            context,
                            state.tr('مواعيدي', 'My appointments'),
                            Icons.event_available_rounded,
                            _teal,
                            onSchedule)),
                  ]),
                  if ((patient?.clinicianPlanNote ?? '').isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _noteCard(context, state),
                  ],
                  const SizedBox(height: 12),
                  Text(state.clinicalDisclaimer,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.blueGrey.shade600,
                          fontSize: 11,
                          height: 1.5)),
                ],
              ),
            ),
          );
        },
      );

  Widget _welcomeCard(AppState state) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [_navy, Color(0xFF127D8B)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                  color: _navy.withOpacity(.16),
                  blurRadius: 18,
                  offset: const Offset(0, 9))
            ]),
        child: Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(
                    state.tr(
                        'كل خطوة صغيرة تصنع فرقاً', 'Every small step matters'),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(
                    (state.activeUser?.assessmentStatus == 'approved' ||
                            state.activeUser?.assessmentStatus == 'reviewed')
                        ? state.tr(
                            'مستواك التدريبي: ${_levelName(state.userLevel, true)}',
                            'Training level: ${_levelName(state.userLevel, false)}')
                        : state.tr('أكمل التقييم الأولي ليراجع المختص نتيجتك',
                            'Complete your first assessment for clinician review'),
                    style: const TextStyle(
                        color: Color(0xFFE3F6F7), fontSize: 13, height: 1.45)),
              ])),
          const SizedBox(width: 12),
          Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.14),
                  borderRadius: BorderRadius.circular(18)),
              child: const Icon(Icons.psychology_alt_rounded,
                  color: Colors.white, size: 32)),
        ]),
      );

  Widget _sectionHeader(String title, String action, VoidCallback onTap) =>
      Row(children: [
        Expanded(
            child: Text(title,
                style: const TextStyle(
                    color: _navy, fontSize: 17, fontWeight: FontWeight.w800))),
        if (action.isNotEmpty)
          TextButton(
              onPressed: onTap,
              child: Text(action,
                  style: const TextStyle(
                      color: _teal, fontWeight: FontWeight.w700)))
      ]);

  Widget _appointmentCard(
      BuildContext context, AppState state, ScheduledRehabSession item) {
    final date = intl.DateFormat('EEEE، d MMMM', state.isArabic ? 'ar' : 'en')
        .format(item.scheduledAt);
    final time = intl.DateFormat('jm', state.isArabic ? 'ar' : 'en')
        .format(item.scheduledAt);
    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFD9E7ED)),
            boxShadow: [
              BoxShadow(
                  color: _navy.withOpacity(.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4))
            ]),
        child: Row(children: [
          Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                  color: const Color(0xFFE6F7F5),
                  borderRadius: BorderRadius.circular(15)),
              child: const Icon(Icons.calendar_month_rounded, color: _teal)),
          const SizedBox(width: 13),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(item.type,
                    style: const TextStyle(
                        color: _navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('$date · $time',
                    style: const TextStyle(
                        color: Color(0xFF526A7C), fontSize: 13)),
                Text(
                    '${item.durationMinutes} ${state.tr('دقيقة', 'min')} · ${state.tr('موعد مع فريق التأهيل', 'Rehab team appointment')}',
                    style: TextStyle(
                        color: Colors.blueGrey.shade500, fontSize: 11))
              ]))
        ]));
  }

  Widget _emptyAppointment(
          BuildContext context, AppState state, VoidCallback onSchedule) =>
      _surface(context,
          child: Row(children: [
            const Icon(Icons.event_busy_rounded, color: Color(0xFF7890A0)),
            const SizedBox(width: 12),
            Expanded(
                child: Text(
                    state.tr(
                        'لا يوجد موعد قادم حالياً. سيظهر هنا عندما يحدده المعالج.',
                        'No upcoming appointment. Your clinician will add it here.'),
                    style: const TextStyle(
                        color: Color(0xFF536B7D), fontSize: 13, height: 1.45))),
            TextButton(
                onPressed: onSchedule,
                child: Text(state.tr('الجدول', 'Schedule')))
          ]));

  Widget _exerciseProgress(
          BuildContext context, AppState state, int done, int total) =>
      _surface(context,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(state.tr('إنجاز الخطة', 'Plan completion'),
                  style: const TextStyle(
                      color: _navy, fontSize: 13, fontWeight: FontWeight.w700)),
              Text('$done/$total',
                  style: const TextStyle(
                      color: _teal, fontWeight: FontWeight.w800))
            ]),
            const SizedBox(height: 9),
            ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE7EEF1),
                    color: _teal))
          ]));

  Widget _exerciseTile(
          BuildContext context, AppState state, AssignedExercise item) =>
      Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              child: InkWell(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const DoctorPlanPage())),
                  borderRadius: BorderRadius.circular(15),
                  child: Padding(
                      padding: const EdgeInsets.all(13),
                      child: Row(children: [
                        Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                                color: item.isCompleted
                                    ? const Color(0xFFEAF7F0)
                                    : const Color(0xFFEAF3FA),
                                borderRadius: BorderRadius.circular(13)),
                            child: Icon(
                                item.isCompleted
                                    ? Icons.check_rounded
                                    : Icons.extension_rounded,
                                color: item.isCompleted
                                    ? const Color(0xFF238C60)
                                    : _navy)),
                        const SizedBox(width: 11),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: _navy,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text(item.domain,
                                  style: const TextStyle(
                                      color: Color(0xFF62798A), fontSize: 12))
                            ])),
                        Icon(
                            item.isCompleted
                                ? Icons.check_circle
                                : Icons.chevron_left_rounded,
                            color: item.isCompleted
                                ? const Color(0xFF238C60)
                                : _teal)
                      ])))));

  Widget _emptyExercises(BuildContext context, AppState state) =>
      _surface(context,
          child: Row(children: [
            const Icon(Icons.assignment_outlined, color: _teal, size: 28),
            const SizedBox(width: 12),
            Expanded(
                child: Text(
                    state.tr(
                        'بانتظار اعتماد خطتك من المعالج. ستظهر تمارينك هنا بعد اعتمادها.',
                        'Your clinician is preparing your plan. Assigned exercises will appear here.'),
                    style: const TextStyle(
                        color: Color(0xFF536B7D), fontSize: 13, height: 1.45)))
          ]));

  Widget _quickAction(BuildContext context, String label, IconData icon,
          Color color, VoidCallback onTap) =>
      Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
                  child: Row(children: [
                    Icon(icon, color: color, size: 23),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(label,
                            style: const TextStyle(
                                color: _navy,
                                fontWeight: FontWeight.w700,
                                fontSize: 13)))
                  ]))));

  Widget _noteCard(BuildContext context, AppState state) => _surface(context,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.sticky_note_2_outlined, color: Color(0xFFB97812)),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(state.tr('ملاحظة المعالج', 'Clinician note'),
              style:
                  const TextStyle(color: _navy, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(state.activeUser?.clinicianPlanNote ?? '',
              style: const TextStyle(color: Color(0xFF526A7C), height: 1.5))
        ]))
      ]));

  Widget _surface(BuildContext context, {required Widget child}) => Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFDCE7ED))),
      child: child);

  String _levelName(int level, bool arabic) => arabic
      ? level <= 1
          ? 'مبتدئ'
          : level == 2
              ? 'متوسط'
              : 'متقدم'
      : level <= 1
          ? 'Beginner'
          : level == 2
              ? 'Intermediate'
              : 'Advanced';
}
