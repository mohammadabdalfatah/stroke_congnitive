import 'package:flutter/material.dart';

import '../../services/app_state.dart';

class AssessmentReviewPage extends StatefulWidget {
  final PatientUser patient;
  const AssessmentReviewPage({super.key, required this.patient});

  @override
  State<AssessmentReviewPage> createState() => _AssessmentReviewPageState();
}

class _AssessmentReviewPageState extends State<AssessmentReviewPage> {
  int? _level;
  late Set<String> _selectedDomains;
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _level = widget.patient.assessmentStatus == 'reviewed'
        ? (widget.patient.currentLevel < 1
              ? 1
              : (widget.patient.currentLevel > 3
                    ? 3
                    : widget.patient.currentLevel))
        : null;
    _selectedDomains = Set<String>.from(widget.patient.assignedDomains);
    if (_selectedDomains.isEmpty && widget.patient.baselineScores.isNotEmpty) {
      final weakest = widget.patient.baselineScores.entries.toList()
        ..sort((a, b) => a.value.compareTo(b.value));
      _selectedDomains.addAll(weakest.take(2).map((entry) => entry.key));
    }
    _noteController.text = widget.patient.clinicianPlanNote;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final patient = widget.patient;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.tr('مراجعة التقييم الأولي', 'Review initial assessment'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            patient.fullName,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Color(0xFF123B66),
            ),
          ),
          const SizedBox(height: 4),
          Text(patient.patientCode, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          _sectionTitle(
            state.tr('نتائج الاختبار الأولي', 'Initial assessment results'),
          ),
          ...AppState.cognitiveDomains.take(5).map((domain) {
            final score = patient.baselineScores[domain];
            return Card(
              elevation: 0,
              margin: const EdgeInsets.symmetric(vertical: 5),
              child: ListTile(
                title: Text(domain),
                trailing: Text(
                  score == null ? '—' : '$score%',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF123B66),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 18),
          _sectionTitle(state.tr('المستوى التدريبي', 'Training level')),
          DropdownButtonFormField<int>(
            value: _level,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            hint: Text(
              state.tr(
                'اختر المستوى بعد مراجعة النتائج',
                'Choose after reviewing the results',
              ),
            ),
            items: [1, 2, 3]
                .map(
                  (level) => DropdownMenuItem(
                    value: level,
                    child: Text(state.tr('المستوى $level', 'Level $level')),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _level = value ?? 1),
          ),
          const SizedBox(height: 18),
          _sectionTitle(
            state.tr('المجالات التي ستتضمنها الخطة', 'Domains for the plan'),
          ),
          ...AppState.cognitiveDomains
              .take(5)
              .map(
                (domain) => CheckboxListTile(
                  value: _selectedDomains.contains(domain),
                  title: Text(domain),
                  activeColor: const Color(0xFF159A9C),
                  contentPadding: EdgeInsets.zero,
                  onChanged: (selected) => setState(() {
                    if (selected == true) {
                      _selectedDomains.add(domain);
                    } else {
                      _selectedDomains.remove(domain);
                    }
                  }),
                ),
              ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            minLines: 3,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: state.tr('ملاحظة أو توجيه للخطة', 'Plan note'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 58,
            child: ElevatedButton.icon(
              onPressed: _selectedDomains.isEmpty || _level == null
                  ? null
                  : () {
                      state.approveInitialAssessment(
                        patient: patient,
                        level: _level!,
                        domains: _selectedDomains.toList(),
                        planNote: _noteController.text,
                      );
                      Navigator.pop(context);
                    },
              icon: const Icon(Icons.check_circle_outline, color: Colors.white),
              label: Text(
                state.tr('اعتماد المستوى والخطة', 'Approve level and plan'),
                style: const TextStyle(
                  fontSize: 18,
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
    );
  }

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF123B66),
      ),
    ),
  );
}
