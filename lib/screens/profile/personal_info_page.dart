import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../services/app_state.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _ageController;
  late final TextEditingController _strokeDateController;
  late final TextEditingController _diagnosisController;
  late final TextEditingController _emergencyController;
  late final TextEditingController _addressController;
  String _gender = 'ذكر';
  String _affectedSide = 'لا يوجد';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final patient = AppState.instance.activeUser;
    _nameController = TextEditingController(text: patient?.fullName ?? '');
    _phoneController = TextEditingController(text: patient?.phone ?? '');
    _ageController = TextEditingController(
      text: (patient?.age ?? 0) > 0 ? '${patient!.age}' : '',
    );
    _strokeDateController = TextEditingController(
      text: patient?.strokeDate ?? '',
    );
    _diagnosisController = TextEditingController(
      text: patient?.diagnosis ?? '',
    );
    _emergencyController = TextEditingController(
      text: patient?.emergencyContact ?? '',
    );
    _addressController = TextEditingController(text: patient?.address ?? '');
    if (patient != null) {
      if (patient.gender == 'أنثى' || patient.gender == 'ذكر') {
        _gender = patient.gender;
      }
      if (const [
        'الجانب الأيسر',
        'الجانب الأيمن',
        'لا يوجد',
      ].contains(patient.affectedSide)) {
        _affectedSide = patient.affectedSide;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    _strokeDateController.dispose();
    _diagnosisController.dispose();
    _emergencyController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final state = AppState.instance;
    final age = int.tryParse(_ageController.text.trim()) ?? 0;
    setState(() => _saving = true);
    final synced = await state.updatePatientProfile(
      fullName: _nameController.text,
      phone: _phoneController.text,
      age: age,
      gender: _gender,
      strokeDate: _strokeDateController.text,
      diagnosis: _diagnosisController.text,
      affectedSide: _affectedSide,
      emergencyContact: _emergencyController.text,
      address: _addressController.text,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          synced
              ? state.tr('تم حفظ بياناتك ومزامنتها مع بوابة المعالج',
                  'Your profile was saved and synced with the therapist portal')
              : state.tr(
                  'حُفظت البيانات على الجهاز، لكن تعذرت مزامنتها مع بوابة المعالج',
                  'The profile was saved on this device but could not sync with the therapist portal'),
          style: const TextStyle(fontSize: 17),
        ),
        backgroundColor: synced ? const Color(0xFF159A9C) : Colors.deepOrange,
      ),
    );
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _pickStrokeDate() async {
    DateTime initialDate = DateTime.now().subtract(const Duration(days: 90));
    try {
      if (_strokeDateController.text.isNotEmpty) {
        initialDate =
            intl.DateFormat('yyyy/MM/dd').parse(_strokeDateController.text);
      }
    } catch (_) {
      // نستخدم التاريخ الافتراضي إذا كانت الصيغة غير صحيحة.
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
      helpText: AppState.instance.tr('تاريخ الجلطة', 'Stroke date'),
    );
    if (picked != null) {
      setState(() {
        _strokeDateController.text =
            intl.DateFormat('yyyy/MM/dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final patient = state.activeUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.tr('الملف الشخصي', 'Personal Profile'),
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor:
                          const Color(0xFF159A9C).withOpacity(0.12),
                      child: Text(
                        (patient == null || patient.fullName.isEmpty)
                            ? 'م'
                            : patient.fullName.substring(0, 1),
                        style: const TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF159A9C),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: const Color(0xFF159A9C),
                        child: const Icon(
                          Icons.badge_outlined,
                          color: Colors.white,
                          size: 17,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                patient?.patientCode ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              _sectionTitle(
                state.tr('المعلومات الأساسية', 'Basic information'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _nameController,
                style: const TextStyle(fontSize: 18),
                decoration: _decoration(
                  state.tr('الاسم الكامل', 'Full name'),
                  Icons.person_outline,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? state.tr('أدخل الاسم الكامل', 'Enter full name')
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                initialValue: patient?.email ?? '',
                readOnly: true,
                style: const TextStyle(fontSize: 17, color: Colors.grey),
                decoration: _decoration(
                  state.tr('البريد الإلكتروني', 'Email'),
                  Icons.email_outlined,
                ).copyWith(
                  helperText: state.tr(
                    'البريد الإلكتروني غير قابل للتعديل',
                    'Email cannot be changed',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(fontSize: 18),
                decoration: _decoration(
                  state.tr('رقم الهاتف', 'Phone number'),
                  Icons.phone_outlined,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 18),
                      decoration: _decoration(
                        state.tr('العمر', 'Age'),
                        Icons.cake_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return null;
                        final age = int.tryParse(value.trim());
                        if (age == null || age < 1 || age > 120) {
                          return state.tr('عمر غير صالح', 'Invalid age');
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _gender,
                      decoration: _decoration(
                        state.tr('الجنس', 'Gender'),
                        Icons.wc_outlined,
                      ),
                      items: ['ذكر', 'أنثى']
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(
                                value,
                                style: const TextStyle(fontSize: 17),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _gender = value);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _sectionTitle(
                state.tr('المعلومات الطبية', 'Medical information'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _strokeDateController,
                readOnly: true,
                onTap: _pickStrokeDate,
                style: const TextStyle(fontSize: 18),
                decoration: _decoration(
                  state.tr('تاريخ الجلطة', 'Stroke date'),
                  Icons.event_outlined,
                ).copyWith(
                  suffixIcon: const Icon(
                    Icons.calendar_month,
                    color: Color(0xFF159A9C),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _diagnosisController,
                maxLines: 2,
                style: const TextStyle(fontSize: 17),
                decoration: _decoration(
                  state.tr('التشخيص', 'Diagnosis'),
                  Icons.medical_information_outlined,
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _affectedSide,
                decoration: _decoration(
                  state.tr('الجانب المصاب', 'Affected side'),
                  Icons.accessibility_new,
                ),
                items: ['الجانب الأيسر', 'الجانب الأيمن', 'لا يوجد']
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(
                          value,
                          style: const TextStyle(fontSize: 17),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _affectedSide = value);
                },
              ),
              const SizedBox(height: 24),
              _sectionTitle(
                state.tr('معلومات التواصل والطوارئ', 'Contact & emergency'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _emergencyController,
                style: const TextStyle(fontSize: 17),
                decoration: _decoration(
                  state.tr('جهة الاتصال في الطوارئ', 'Emergency contact'),
                  Icons.emergency_outlined,
                ).copyWith(
                  helperText: state.tr(
                    'مثال: الاسم - رقم الهاتف',
                    'Example: Name - phone number',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                style: const TextStyle(fontSize: 17),
                decoration: _decoration(
                  state.tr('العنوان', 'Address'),
                  Icons.location_on_outlined,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.save_outlined, size: 25),
                  label: Text(
                    _saving
                        ? state.tr(
                            'جارٍ الحفظ والمزامنة…', 'Saving and syncing…')
                        : state.tr('حفظ البيانات', 'Save Profile'),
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
              const SizedBox(height: 18),
              Text(
                state.clinicalDisclaimer,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: const Color(0xFF159A9C),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: Color(0xFF123B66),
          ),
        ),
      ],
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 16),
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}
