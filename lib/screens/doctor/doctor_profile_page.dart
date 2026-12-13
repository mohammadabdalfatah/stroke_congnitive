import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import '../login/login_page.dart';

class DoctorProfilePage extends StatelessWidget {
  const DoctorProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final doctor = state.activeDoctor;
        if (doctor == null) {
          return Scaffold(
            body: Center(
              child: Text(
                state.tr('لا يوجد حساب طبيب نشط', 'No active doctor account'),
                style: const TextStyle(fontSize: 18),
              ),
            ),
          );
        }

        final totalPatients = state.patients.length;
        final totalSessions = state.patients.fold<int>(
          0,
          (acc, patient) => acc + patient.history.length,
        );
        final totalAssigned = state.patients.fold<int>(
          0,
          (acc, patient) => acc + patient.assignedExercises.length,
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.tr('حساب الطبيب', 'Doctor Account'),
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: state.tr('تعديل البيانات', 'Edit profile'),
                onPressed: () => _editProfile(context, state),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 52,
                    backgroundColor: const Color(0xFF123B66),
                    child: Text(
                      doctor.fullName.replaceAll('د.', '').trim().isEmpty
                          ? 'ط'
                          : doctor.fullName
                                .replaceAll('د.', '')
                                .trim()
                                .substring(0, 1),
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  doctor.fullName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF123B66),
                  ),
                ),
                Text(
                  doctor.specialty,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF526577),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  doctor.email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF159A9C), Color(0xFF123B66)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _doctorStat(
                          state.tr('المرضى', 'Patients'),
                          '$totalPatients',
                        ),
                      ),
                      Container(width: 1, height: 45, color: Colors.white24),
                      Expanded(
                        child: _doctorStat(
                          state.tr('التمارين المنجزة', 'Completed'),
                          '$totalSessions',
                        ),
                      ),
                      Container(width: 1, height: 45, color: Colors.white24),
                      Expanded(
                        child: _doctorStat(
                          state.tr('تمارين معينة', 'Assigned'),
                          '$totalAssigned',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _infoTile(
                  context,
                  Icons.local_hospital_outlined,
                  state.tr('جهة العمل', 'Hospital'),
                  doctor.hospital,
                ),
                const SizedBox(height: 10),
                _infoTile(
                  context,
                  Icons.phone_outlined,
                  state.tr('الهاتف', 'Phone'),
                  doctor.phone,
                ),
                const SizedBox(height: 10),
                _infoTile(
                  context,
                  Icons.verified_user_outlined,
                  state.tr('الصلاحيات', 'Permissions'),
                  state.tr(
                    'متابعة المرضى وإضافة التمارين والخطط',
                    'Patient follow-up, exercise and plan management',
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      state.logoutDoctor();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginPage()),
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.logout, color: Colors.red),
                    label: Text(
                      state.tr('تسجيل خروج الطبيب', 'Doctor Logout'),
                      style: const TextStyle(fontSize: 18, color: Colors.red),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _doctorStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _infoTile(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF159A9C), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  value.isEmpty ? '—' : value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _editProfile(BuildContext context, AppState state) {
    final doctor = state.activeDoctor;
    if (doctor == null) return;
    final nameController = TextEditingController(text: doctor.fullName);
    final specialtyController = TextEditingController(text: doctor.specialty);
    final hospitalController = TextEditingController(text: doctor.hospital);
    final phoneController = TextEditingController(text: doctor.phone);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          state.tr('تعديل بيانات الطبيب', 'Edit doctor profile'),
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogField(nameController, state.tr('الاسم', 'Name')),
              const SizedBox(height: 10),
              _dialogField(
                specialtyController,
                state.tr('التخصص', 'Specialty'),
              ),
              const SizedBox(height: 10),
              _dialogField(
                hospitalController,
                state.tr('جهة العمل', 'Hospital'),
              ),
              const SizedBox(height: 10),
              _dialogField(phoneController, state.tr('الهاتف', 'Phone')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(state.tr('إلغاء', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              state.updateDoctorProfile(
                fullName: nameController.text,
                specialty: specialtyController.text,
                hospital: hospitalController.text,
                phone: phoneController.text,
              );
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

  Widget _dialogField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        isDense: true,
      ),
    );
  }
}
