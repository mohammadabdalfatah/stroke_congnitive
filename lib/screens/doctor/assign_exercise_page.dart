import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import '../../services/app_state.dart';
import '../chat/chat_page.dart';

class AssignExercisePage extends StatefulWidget {
  final PatientUser patient;

  const AssignExercisePage({super.key, required this.patient});

  @override
  State<AssignExercisePage> createState() => _AssignExercisePageState();
}

class _AssignExercisePageState extends State<AssignExercisePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _instructionsController = TextEditingController();
  final _repetitionsController = TextEditingController(text: '1');
  String _domain = AppState.cognitiveDomains.first;
  DateTime? _dueDate;

  @override
  void dispose() {
    _titleController.dispose();
    _instructionsController.dispose();
    _repetitionsController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final repetitions = int.tryParse(_repetitionsController.text.trim()) ?? 1;

    AppState.instance.assignExercise(
      patient: widget.patient,
      title: _titleController.text,
      domain: _domain,
      instructions: _instructionsController.text,
      targetRepetitions: repetitions,
      dueDate: _dueDate,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppState.instance.tr(
            'تم إضافة التمرين إلى خطة المريض',
            'Exercise added to the patient plan',
          ),
          style: const TextStyle(fontSize: 17),
        ),
        backgroundColor: const Color(0xFF159A9C),
      ),
    );
    Navigator.pop(context);
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now.add(const Duration(days: 3)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: AppState.instance.tr('اختر موعد التسليم', 'Select due date'),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.tr('إضافة تمرين للمريض', 'Assign Patient Exercise'),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDFA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF159A9C).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 25,
                      backgroundColor: Color(0xFF159A9C),
                      child: Icon(Icons.person, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.patient.fullName,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF123B66),
                            ),
                          ),
                          Text(
                            widget.patient.patientCode,
                            style: const TextStyle(
                                fontSize: 15, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chat_bubble_outline,
                          color: Color(0xFF159A9C)),
                      tooltip: state.tr('مراسلة المريض', 'Message patient'),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatPage(
                            patientEmail: widget.patient.email,
                            asDoctor: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                state.tr('بيانات التمرين', 'Exercise Details'),
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123B66),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _domain,
                isExpanded: true,
                decoration: _inputDecoration(
                  state.tr('المجال المعرفي', 'Cognitive Domain'),
                  Icons.psychology_outlined,
                ),
                items: AppState.cognitiveDomains
                    .map(
                      (domain) => DropdownMenuItem(
                        value: domain,
                        child:
                            Text(domain, style: const TextStyle(fontSize: 18)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _domain = value);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                style: const TextStyle(fontSize: 18),
                decoration: _inputDecoration(
                  state.tr('عنوان التمرين', 'Exercise Title'),
                  Icons.title,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? state.tr('أدخل عنوان التمرين', 'Enter exercise title')
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _instructionsController,
                maxLines: 4,
                style: const TextStyle(fontSize: 17),
                decoration: _inputDecoration(
                  state.tr(
                      'تعليمات التمرين للمريض', 'Instructions for the patient'),
                  Icons.assignment_outlined,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? state.tr(
                        'أدخل تعليمات التمرين', 'Enter exercise instructions')
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _repetitionsController,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 18),
                decoration: _inputDecoration(
                  state.tr('عدد مرات التكرار', 'Target repetitions'),
                  Icons.repeat,
                ),
                validator: (value) {
                  final number = int.tryParse(value?.trim() ?? '');
                  if (number == null || number < 1 || number > 20) {
                    return state.tr(
                      'أدخل رقماً بين 1 و 20',
                      'Enter a number between 1 and 20',
                    );
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDueDate,
                borderRadius: BorderRadius.circular(16),
                child: InputDecorator(
                  decoration: _inputDecoration(
                    state.tr('تاريخ التسليم (اختياري)', 'Due date (optional)'),
                    Icons.event_outlined,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _dueDate == null
                              ? state.tr('بدون تاريخ محدد', 'No due date')
                              : intl.DateFormat('yyyy/MM/dd').format(_dueDate!),
                          style: TextStyle(
                            fontSize: 18,
                            color: _dueDate == null ? Colors.grey : null,
                          ),
                        ),
                      ),
                      if (_dueDate != null)
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => setState(() => _dueDate = null),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                height: 62,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.add_task, size: 26),
                  label: Text(
                    state.tr('إضافة التمرين للخطة', 'Add to Plan'),
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF159A9C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                state.tr(
                  'سيظهر التمرين فوراً في صفحة "خطة الطبيب" لدى المريض مع إشعار.',
                  'The exercise will appear instantly in the patient\'s doctor plan with a notification.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 14, color: Colors.grey, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 17),
      prefixIcon: Icon(icon, color: const Color(0xFF159A9C)),
      filled: true,
      fillColor: Theme.of(context).cardColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    );
  }
}
