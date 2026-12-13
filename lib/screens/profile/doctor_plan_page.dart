import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../services/app_state.dart';
import '../exercises/exercise_instructions_page.dart';
import 'weekly_plan_page.dart';
import 'contact_clinician_page.dart';

class DoctorPlanPage extends StatelessWidget {
  const DoctorPlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final patient = state.activeUser;

        if (patient == null) {
          return Scaffold(
            appBar: AppBar(title: Text(state.tr('خطة الطبيب', 'Doctor Plan'))),
            body: Center(
              child: Text(
                state.tr('سجل الدخول أولاً', 'Please login first'),
                style: const TextStyle(fontSize: 18),
              ),
            ),
          );
        }

        final exercises = patient.assignedExercises;
        final notes = patient.doctorNotes;
        final upcoming = patient.appointments
            .where((item) =>
                item.status == 'مجدولة' &&
                item.scheduledAt.isAfter(DateTime.now()))
            .toList()
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.tr('خطة الطبيب', 'Doctor Plan'),
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                tooltip: state.tr('التواصل مع المعالج', 'Contact clinician'),
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ContactClinicianPage())),
                icon: const Icon(Icons.support_agent_rounded),
              ),
              IconButton(
                tooltip: state.tr('تحديث الخطة', 'Refresh plan'),
                onPressed: () => state.refreshPatientPortalData(),
                icon: const Icon(Icons.sync_rounded),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                _doctorHeader(context, state, patient),
                const SizedBox(height: 14),
                _planSummary(context, state, patient),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _exerciseCounter(
                        context,
                        state.tr('تمارين معينة', 'Assigned'),
                        '${exercises.length}',
                        const Color(0xFF159A9C),
                        Icons.assignment_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _exerciseCounter(
                        context,
                        state.tr('تمارين مكتملة', 'Completed'),
                        '${exercises.where((e) => e.isCompleted).length}',
                        Colors.green,
                        Icons.check_circle_outline,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _exerciseCounter(
                        context,
                        state.tr('ملاحظات الطبيب', 'Doctor notes'),
                        '${notes.length}',
                        Colors.orange,
                        Icons.note_alt_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _sectionTitle(
                    state,
                    state.tr('المواعيد القادمة', 'Upcoming appointments'),
                    Icons.event_available_rounded),
                const SizedBox(height: 10),
                if (upcoming.isEmpty)
                  _emptyCard(
                      context,
                      state.tr('لا توجد مواعيد قادمة مسجلة.',
                          'There are no upcoming appointments.'))
                else
                  ...upcoming
                      .take(3)
                      .map((item) => _appointmentCard(context, state, item)),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const WeeklyPlanPage())),
                    icon: const Icon(Icons.calendar_month_rounded, size: 17),
                    label: Text(state.tr(
                        'عرض جدول المواعيد', 'View appointment schedule')),
                  ),
                ),
                const SizedBox(height: 24),
                _sectionTitle(
                  state,
                  state.tr('التمارين المعينة لك', 'Your Assigned Exercises'),
                  Icons.fitness_center,
                ),
                const SizedBox(height: 12),
                if (exercises.isEmpty)
                  _emptyCard(
                    context,
                    state.tr(
                      'لا توجد تمارين معينة حالياً. ستظهر هنا التمارين التي يضيفها المعالج إلى خطتك.',
                      'No exercises assigned yet. Exercises selected by your clinician will appear here.',
                    ),
                  )
                else
                  ...exercises.map(
                    (exercise) => _exerciseCard(context, state, exercise),
                  ),
                const SizedBox(height: 24),
                _sectionTitle(
                  state,
                  state.tr('ملاحظات طبيبك', 'Your Doctor Notes'),
                  Icons.note_alt_outlined,
                ),
                const SizedBox(height: 12),
                if (notes.isEmpty)
                  _emptyCard(
                    context,
                    state.tr(
                      'لا توجد ملاحظات من الطبيب.',
                      'No doctor notes yet.',
                    ),
                  )
                else
                  ...notes.map((note) => _noteCard(context, state, note)),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _planSummary(
      BuildContext context, AppState state, PatientUser patient) {
    final level = patient.planDifficultyLabel;
    final template = patient.planTemplateName;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE7ED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.layers_rounded, color: Color(0xFF119A9B)),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  state.tr('الخطة الحالية', 'Current plan'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF123B66),
                  ),
                ),
              ),
              if (patient.planAdaptive)
                const Icon(Icons.auto_awesome_rounded,
                    color: Color(0xFF1D7A4C), size: 18),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _planPill(
                state.tr('المستوى: $level', 'Level: $level'),
                const Color(0xFF119A9B),
              ),
              if (patient.planAdaptive)
                _planPill(
                  state.tr('صعوبة تكيفية', 'Adaptive difficulty'),
                  const Color(0xFF1D7A4C),
                ),
              _planPill(
                '${patient.planDurationWeeks} ${state.tr('أسابيع', 'weeks')}',
                const Color(0xFF123B66),
              ),
              _planPill(
                '${patient.doctorAssignedSessions} ${state.tr('جلسات/أسبوع', 'sessions/week')}',
                const Color(0xFFB57B18),
              ),
            ],
          ),
          if (template.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '${state.tr('القالب المطبّق', 'Applied template')}: $template',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF183B55),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            state.tr(
              'هذه الخطة مشتركة مع حساب المعالج على الويب، وتُحدَّث تلقائيًا عند تغيّرها.',
              'This plan is shared with your clinician on the web and updates automatically.',
            ),
            style: const TextStyle(
                fontSize: 10.5, color: Color(0xFF526A7C), height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _planPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  Widget _appointmentCard(
      BuildContext context, AppState state, ScheduledRehabSession item) {
    final locale = state.isArabic ? 'ar' : 'en';
    final date =
        intl.DateFormat('EEEE، d MMMM yyyy', locale).format(item.scheduledAt);
    final time = intl.DateFormat('jm', locale).format(item.scheduledAt);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFDCE7ED))),
      child: Row(children: [
        const Icon(Icons.event_available_rounded, color: Color(0xFF119A9B)),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.type,
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: Color(0xFF123B66))),
          Text('$date · $time',
              style: const TextStyle(fontSize: 12, color: Color(0xFF526A7C))),
        ])),
        Text('${item.durationMinutes} ${state.tr('دقيقة', 'min')}',
            style: const TextStyle(fontSize: 11, color: Color(0xFF526A7C))),
      ]),
    );
  }

  Widget _doctorHeader(
    BuildContext context,
    AppState state,
    PatientUser patient,
  ) {
    final activeDays = patient.schedule.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .join(' • ');
    final nextDate = DateTime.tryParse(patient.nextAppointment)?.toLocal();
    final nextLabel = nextDate == null
        ? ''
        : intl.DateFormat(
                'EEEE، d MMMM yyyy · jm', state.isArabic ? 'ar' : 'en')
            .format(nextDate);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF159A9C), Color(0xFF123B66)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 25,
                backgroundColor: Colors.white24,
                child: Icon(
                  Icons.medical_services,
                  color: Colors.white,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.tr('طبيبك المتابع', 'Your Doctor'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      patient.doctorName.isEmpty
                          ? state.tr('فريق التأهيل', 'Rehab Team')
                          : patient.doctorName,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.event_available,
                color: Colors.white70,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  patient.nextAppointment.isEmpty
                      ? state.tr(
                          'لا يوجد موعد قادم محدد',
                          'No upcoming appointment',
                        )
                      : '${state.tr('الموعد القادم', 'Next appointment')}: $nextLabel',
                  style: const TextStyle(fontSize: 14, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.calendar_month, color: Colors.white70, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  activeDays.isEmpty
                      ? state.tr(
                          'لم تحدد أيام الجلسات',
                          'No session days selected',
                        )
                      : '${state.tr('أيام الجلسات', 'Session days')}: $activeDays',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _exerciseCounter(
    BuildContext context,
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 23),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 9, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _exerciseCard(
    BuildContext context,
    AppState state,
    AssignedExercise exercise,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: (exercise.isCompleted ? Colors.green : const Color(0xFF159A9C))
              .withOpacity(0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: (exercise.isCompleted
                        ? Colors.green
                        : const Color(0xFF159A9C))
                    .withOpacity(0.12),
                child: Icon(
                  exercise.isCompleted ? Icons.check : Icons.fitness_center,
                  color: exercise.isCompleted
                      ? Colors.green
                      : const Color(0xFF159A9C),
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      exercise.domain,
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              if (exercise.isCompleted)
                Chip(
                  label: Text(
                    state.tr('مكتمل', 'Done'),
                    style: const TextStyle(fontSize: 11, color: Colors.green),
                  ),
                  backgroundColor: const Color(0xFFDCFCE7),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          if (exercise.instructions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              exercise.instructions,
              style: const TextStyle(
                fontSize: 15,
                height: 1.45,
                color: Color(0xFF526577),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${exercise.completedRepetitions}/${exercise.targetRepetitions} ${state.tr('مرات', 'reps')}',
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ),
              if (exercise.dueDate != null)
                Text(
                  '${state.tr('حتى', 'Due')}: ${intl.DateFormat('yyyy/MM/dd').format(exercise.dueDate!)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: exercise.progress,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              color:
                  exercise.isCompleted ? Colors.green : const Color(0xFF159A9C),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    state.setPendingAssignedExercise(exercise.id);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ExerciseInstructionsPage(domain: exercise.domain),
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow, size: 20),
                  label: Text(
                    state.tr('ابدأ التمرين', 'Start'),
                    style: const TextStyle(fontSize: 15),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF159A9C),
                    side: const BorderSide(color: Color(0xFF159A9C)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _noteCard(BuildContext context, AppState state, DoctorNote note) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            note.text,
            style: const TextStyle(
              fontSize: 15,
              height: 1.45,
              color: Color(0xFF78350F),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${note.doctorName} • ${intl.DateFormat('yyyy/MM/dd').format(note.createdAt)}',
            style: const TextStyle(fontSize: 11, color: Colors.brown),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard(BuildContext context, String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 15, color: Colors.grey, height: 1.5),
      ),
    );
  }

  Widget _sectionTitle(AppState state, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF159A9C), size: 24),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF123B66),
            ),
          ),
        ),
      ],
    );
  }
}
