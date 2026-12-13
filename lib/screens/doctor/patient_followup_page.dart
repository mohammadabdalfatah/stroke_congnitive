import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../services/app_state.dart';
import 'assign_exercise_page.dart';
import 'assessment_review_page.dart';

class PatientFollowupPage extends StatelessWidget {
  final String patientEmail;

  const PatientFollowupPage({super.key, required this.patientEmail});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final patient = state.patientByEmail(patientEmail);

        if (patient == null) {
          return Scaffold(
            appBar: AppBar(
              title: Text(state.tr('متابعة المريض', 'Patient Follow-up')),
            ),
            body: Center(
              child: Text(
                state.tr('لم يتم العثور على المريض', 'Patient not found'),
                style: const TextStyle(fontSize: 20),
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.tr('متابعة المريض', 'Patient Follow-up'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                _headerCard(context, state, patient),
                const SizedBox(height: 16),
                if (patient.assessmentStatus == 'pending_review') ...[
                  _card(
                    context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          state.tr(
                            'الاختبار الأولي بانتظار المراجعة',
                            'Initial assessment needs review',
                          ),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF123B66),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...AppState.cognitiveDomains
                            .take(5)
                            .map(
                              (domain) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        domain,
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                    ),
                                    Text(
                                      '${patient.baselineScores[domain] ?? 0}%',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AssessmentReviewPage(patient: patient),
                              ),
                            ),
                            icon: const Icon(
                              Icons.fact_check_outlined,
                              color: Colors.white,
                            ),
                            label: Text(
                              state.tr(
                                'مراجعة النتائج وتحديد الخطة',
                                'Review results and set plan',
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF159A9C),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (patient.assessmentStatus == 'reviewed' &&
                    patient.baselineScores.isNotEmpty) ...[
                  _sectionHeader(
                    state,
                    state.tr(
                      'نتائج التقييم الأولي',
                      'Initial assessment results',
                    ),
                    Icons.fact_check_outlined,
                  ),
                  const SizedBox(height: 10),
                  _card(
                    context,
                    child: Column(
                      children: AppState.cognitiveDomains
                          .map(
                            (domain) => _domainRow(
                              state,
                              domain,
                              patient.baselineScores[domain] ?? 0,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed: patient.assessmentStatus != 'reviewed'
                              ? null
                              : () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AssignExercisePage(patient: patient),
                                  ),
                                ),
                          icon: const Icon(Icons.add_task, size: 23),
                          label: Text(
                            state.tr('إضافة تمرين', 'Assign Exercise'),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF159A9C),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _statsGrid(context, state, patient),
                const SizedBox(height: 26),
                _sectionHeader(
                  state,
                  state.tr('الأداء المعرفي', 'Cognitive Performance'),
                  Icons.insights,
                ),
                const SizedBox(height: 12),
                _card(
                  context,
                  child: Column(
                    children: AppState.cognitiveDomains
                        .map(
                          (domain) => _domainRow(
                            state,
                            domain,
                            state.patientDomainScore(patient, domain),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 26),
                _sectionHeader(
                  state,
                  state.tr('خطة الجلسات الأسبوعية', 'Weekly Session Plan'),
                  Icons.calendar_month_outlined,
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.edit_calendar,
                      color: Color(0xFF159A9C),
                    ),
                    tooltip: state.tr('تعديل الأيام', 'Edit days'),
                    onPressed: () => _editSchedule(context, state, patient),
                  ),
                ),
                const SizedBox(height: 12),
                _card(
                  context,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: patient.schedule.entries.map((entry) {
                      final active = entry.value;
                      return Chip(
                        backgroundColor: active
                            ? const Color(0xFF159A9C).withOpacity(0.12)
                            : Colors.grey.withOpacity(0.1),
                        side: BorderSide(
                          color: active
                              ? const Color(0xFF159A9C)
                              : Colors.grey.shade300,
                        ),
                        avatar: Icon(
                          active
                              ? Icons.check_circle
                              : Icons.remove_circle_outline,
                          size: 18,
                          color: active ? const Color(0xFF159A9C) : Colors.grey,
                        ),
                        label: Text(
                          entry.key,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: active
                                ? const Color(0xFF159A9C)
                                : Colors.grey,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 26),
                _sectionHeader(
                  state,
                  state.tr('التمارين المعينة', 'Assigned Exercises'),
                  Icons.assignment_outlined,
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.add_circle,
                      color: Color(0xFF159A9C),
                    ),
                    tooltip: state.tr('إضافة تمرين', 'Add exercise'),
                    onPressed: patient.assessmentStatus != 'reviewed'
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  AssignExercisePage(patient: patient),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                if (patient.assignedExercises.isEmpty)
                  _emptyCard(
                    context,
                    state.tr(
                      'لم تقم بإضافة تمارين لهذا المريض بعد.',
                      'You have not assigned exercises to this patient yet.',
                    ),
                    Icons.assignment_outlined,
                  )
                else
                  ...patient.assignedExercises.map(
                    (exercise) => _assignedExerciseCard(
                      context,
                      state,
                      patient,
                      exercise,
                    ),
                  ),
                const SizedBox(height: 26),
                _sectionHeader(
                  state,
                  state.tr('ملاحظات الطبيب', 'Doctor Notes'),
                  Icons.note_alt_outlined,
                  trailing: IconButton(
                    icon: const Icon(Icons.add, color: Color(0xFF159A9C)),
                    tooltip: state.tr('إضافة ملاحظة', 'Add note'),
                    onPressed: () => _addNoteDialog(context, state, patient),
                  ),
                ),
                const SizedBox(height: 12),
                if (patient.doctorNotes.isEmpty)
                  _emptyCard(
                    context,
                    state.tr(
                      'لا توجد ملاحظات طبية بعد.',
                      'No clinical notes yet.',
                    ),
                    Icons.note_alt_outlined,
                  )
                else
                  ...patient.doctorNotes.map(
                    (note) => _noteCard(context, state, note),
                  ),
                const SizedBox(height: 26),
                _sectionHeader(
                  state,
                  state.tr('آخر نشاطات المريض', 'Recent Patient Activity'),
                  Icons.history,
                ),
                const SizedBox(height: 12),
                _recentActivity(context, state, patient),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _headerCard(
    BuildContext context,
    AppState state,
    PatientUser patient,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF159A9C), Color(0xFF123B66)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 37,
                backgroundColor: Colors.white24,
                child: Text(
                  patient.fullName.isEmpty
                      ? 'م'
                      : patient.fullName.substring(0, 1),
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${patient.patientCode} • ${patient.gender.isEmpty ? state.tr("غير محدد", "Not set") : patient.gender}${patient.age > 0 ? " • ${patient.age} ${state.tr("سنة", "yrs")}" : ""}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      patient.diagnosis.isEmpty
                          ? state.tr('التشخيص غير محدد', 'Diagnosis not set')
                          : patient.diagnosis,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _headerInfo(
                  state.tr('الهاتف', 'Phone'),
                  patient.phone.isEmpty ? '—' : patient.phone,
                ),
              ),
              Expanded(
                child: _headerInfo(
                  state.tr('تاريخ الجلطة', 'Stroke date'),
                  patient.strokeDate.isEmpty ? '—' : patient.strokeDate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _headerInfo(
                  state.tr('الجانب المصاب', 'Affected side'),
                  patient.affectedSide.isEmpty ? '—' : patient.affectedSide,
                ),
              ),
              Expanded(
                child: _headerInfo(
                  state.tr('حالة الطوارئ', 'Emergency contact'),
                  patient.emergencyContact.isEmpty
                      ? '—'
                      : patient.emergencyContact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: () => _editAppointment(context, state, patient),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.event_available,
                    color: Colors.white,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.tr('الموعد القادم', 'Next appointment'),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                        Text(
                          patient.nextAppointment.isEmpty
                              ? state.tr(
                                  'غير محدد - اضغط للتحديد',
                                  'Not set - tap to set',
                                )
                              : patient.nextAppointment,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.edit, color: Colors.white70, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsGrid(BuildContext context, AppState state, PatientUser patient) {
    final lastActivity = state.patientLastActivity(patient);
    final items = [
      _statItem(
        context,
        state.tr('الالتزام هذا الأسبوع', 'Weekly adherence'),
        '${state.patientAdherence(patient)}%',
        Icons.event_available,
        Colors.green,
      ),
      _statItem(
        context,
        state.tr('متوسط الأداء', 'Average score'),
        '${state.patientAverage(patient)}%',
        Icons.trending_up,
        const Color(0xFF159A9C),
      ),
      _statItem(
        context,
        state.tr('الجلسات المكتملة', 'Completed sessions'),
        '${state.patientCompletedSessions(patient)}',
        Icons.task_alt,
        Colors.blue,
      ),
      _statItem(
        context,
        state.tr('آخر نشاط', 'Last activity'),
        lastActivity == null
            ? state.tr('لا يوجد', 'None')
            : intl.DateFormat('MM/dd').format(lastActivity),
        Icons.schedule,
        Colors.orange,
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.15,
      children: items,
    );
  }

  Widget _statItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(
    AppState state,
    String title,
    IconData icon, {
    Widget? trailing,
  }) {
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
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _card(BuildContext context, {required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _domainRow(AppState state, String domain, int score) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  domain,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$score%',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF159A9C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: score / 100,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              color: score >= 75
                  ? Colors.green
                  : (score >= 50 ? const Color(0xFF159A9C) : Colors.orange),
            ),
          ),
        ],
      ),
    );
  }

  Widget _assignedExerciseCard(
    BuildContext context,
    AppState state,
    PatientUser patient,
    AssignedExercise exercise,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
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
                radius: 18,
                backgroundColor:
                    (exercise.isCompleted
                            ? Colors.green
                            : const Color(0xFF159A9C))
                        .withOpacity(0.12),
                child: Icon(
                  exercise.isCompleted ? Icons.check : Icons.assignment,
                  color: exercise.isCompleted
                      ? Colors.green
                      : const Color(0xFF159A9C),
                  size: 20,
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
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${exercise.domain} • ${exercise.completedRepetitions}/${exercise.targetRepetitions}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              if (exercise.isCompleted)
                const Chip(
                  label: Text('مكتمل', style: TextStyle(fontSize: 11)),
                  backgroundColor: Color(0xFFDCFCE7),
                  visualDensity: VisualDensity.compact,
                ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                  size: 21,
                ),
                tooltip: state.tr('حذف', 'Delete'),
                onPressed: () =>
                    _confirmDeleteExercise(context, state, patient, exercise),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: exercise.progress,
              minHeight: 7,
              backgroundColor: Colors.grey.shade200,
              color: exercise.isCompleted
                  ? Colors.green
                  : const Color(0xFF159A9C),
            ),
          ),
          if (exercise.dueDate != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${state.tr('موعد التسليم', 'Due')}: ${intl.DateFormat('yyyy/MM/dd').format(exercise.dueDate!)}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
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
              height: 1.4,
              color: Color(0xFF78350F),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${note.doctorName} • ${intl.DateFormat('yyyy/MM/dd hh:mm a').format(note.createdAt)}',
            style: const TextStyle(fontSize: 11, color: Colors.brown),
          ),
        ],
      ),
    );
  }

  Widget _recentActivity(
    BuildContext context,
    AppState state,
    PatientUser patient,
  ) {
    final records = List<ExerciseRecord>.from(patient.history)
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    if (records.isEmpty) {
      return _emptyCard(
        context,
        state.tr('لا يوجد نشاط مسجل بعد.', 'No activity recorded yet.'),
        Icons.history,
      );
    }

    return _card(
      context,
      child: Column(
        children: records.take(5).map((record) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFF159A9C).withOpacity(0.1),
                  child: const Icon(
                    Icons.fitness_center,
                    color: Color(0xFF159A9C),
                    size: 17,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    record.domain,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${record.score}%',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF159A9C),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  intl.DateFormat('MM/dd').format(record.completedAt),
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _emptyCard(BuildContext context, String text, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: Colors.grey),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _editSchedule(
    BuildContext context,
    AppState state,
    PatientUser patient,
  ) {
    final draft = Map<String, bool>.from(patient.schedule);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                18,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.tr('تعديل أيام الجلسات', 'Edit session days'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...draft.keys.map(
                    (day) => SwitchListTile(
                      value: draft[day] ?? false,
                      onChanged: (value) =>
                          setSheetState(() => draft[day] = value),
                      title: Text(day, style: const TextStyle(fontSize: 17)),
                      activeColor: const Color(0xFF159A9C),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        state.updatePatientSchedule(patient, draft);
                        Navigator.pop(sheetContext);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF159A9C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        state.tr('حفظ الخطة', 'Save plan'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _addNoteDialog(
    BuildContext context,
    AppState state,
    PatientUser patient,
  ) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          state.tr('إضافة ملاحظة طبية', 'Add clinical note'),
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          maxLines: 4,
          autofocus: true,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: state.tr(
              'اكتب ملاحظتك عن حالة المريض...',
              'Write your note...',
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(state.tr('إلغاء', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              state.addDoctorNote(patient, controller.text);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF159A9C),
            ),
            child: Text(state.tr('حفظ', 'Save')),
          ),
        ],
      ),
    );
  }

  void _editAppointment(
    BuildContext context,
    AppState state,
    PatientUser patient,
  ) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: state.tr('موعد المتابعة القادم', 'Next follow-up date'),
    );
    if (pickedDate == null || !context.mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
      helpText: state.tr('وقت الموعد', 'Appointment time'),
    );
    if (pickedTime == null) return;

    final value =
        '${intl.DateFormat('yyyy/MM/dd').format(pickedDate)} ${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
    state.updateNextAppointment(patient, value);
  }

  void _confirmDeleteExercise(
    BuildContext context,
    AppState state,
    PatientUser patient,
    AssignedExercise exercise,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(state.tr('حذف التمرين', 'Delete exercise')),
        content: Text(
          state.tr(
            'هل تريد حذف "${exercise.title}" من خطة المريض؟',
            'Remove "${exercise.title}" from the patient plan?',
          ),
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(state.tr('إلغاء', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              state.deleteAssignedExercise(patient, exercise.id);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(state.tr('حذف', 'Delete')),
          ),
        ],
      ),
    );
  }
}
