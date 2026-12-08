import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import '../../services/app_state.dart';
import 'doctor_chats_page.dart';
import 'doctor_profile_page.dart';
import 'patient_followup_page.dart';

class DoctorHomePage extends StatefulWidget {
  const DoctorHomePage({super.key});

  @override
  State<DoctorHomePage> createState() => _DoctorHomePageState();
}

class _DoctorHomePageState extends State<DoctorHomePage> {
  int _currentIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final pages = [
          _patientsTab(context, state),
          const DoctorChatsPage(),
          const DoctorProfilePage(),
        ];
        final unread = state.totalDoctorUnreadMessages;

        return Scaffold(
          body: pages[_currentIndex],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: const Color(0xFF123B66),
            unselectedItemColor: Colors.grey,
            selectedFontSize: 15,
            unselectedFontSize: 13,
            onTap: (index) => setState(() => _currentIndex = index),
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.groups_outlined, size: 28),
                activeIcon: const Icon(Icons.groups, size: 28),
                label: state.tr('المرضى', 'Patients'),
              ),
              BottomNavigationBarItem(
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.forum_outlined, size: 28),
                    if (unread > 0)
                      Positioned(
                        right: -8,
                        top: -6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$unread',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                activeIcon: const Icon(Icons.forum, size: 28),
                label: state.tr('المحادثات', 'Messages'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.medical_services_outlined, size: 28),
                activeIcon: const Icon(Icons.medical_services, size: 28),
                label: state.tr('حسابي', 'Account'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _patientsTab(BuildContext context, AppState state) {
    final doctor = state.activeDoctor;
    final today = DateTime.now();
    final todayExercises = state.patients.fold<int>(
      0,
      (acc, patient) =>
          acc +
          patient.history
              .where((record) =>
                  record.completedAt.year == today.year &&
                  record.completedAt.month == today.month &&
                  record.completedAt.day == today.day)
              .length,
    );

    var patients = List<PatientUser>.from(state.patients);
    if (_query.trim().isNotEmpty) {
      final query = _query.trim().toLowerCase();
      patients = patients.where((patient) {
        return patient.fullName.toLowerCase().contains(query) ||
            patient.patientCode.toLowerCase().contains(query) ||
            patient.email.toLowerCase().contains(query);
      }).toList();
    }
    patients.sort((a, b) {
      final aLast = state.patientLastActivity(a);
      final bLast = state.patientLastActivity(b);
      if (aLast == null && bLast == null)
        return a.fullName.compareTo(b.fullName);
      if (aLast == null) return 1;
      if (bLast == null) return -1;
      return bLast.compareTo(aLast);
    });

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.tr('مرحباً،', 'Welcome,'),
                        style: const TextStyle(
                            fontSize: 17, color: Color(0xFF526577)),
                      ),
                      Text(
                        doctor?.fullName ?? state.tr('الطبيب', 'Doctor'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF123B66),
                        ),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  radius: 27,
                  backgroundColor: const Color(0xFF123B66),
                  child: Text(
                    (doctor == null ||
                            doctor.fullName.replaceAll('د.', '').trim().isEmpty)
                        ? 'ط'
                        : doctor.fullName
                            .replaceAll('د.', '')
                            .trim()
                            .substring(0, 1),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _summaryCard(
                    context,
                    state.tr('المرضى', 'Patients'),
                    '${state.patients.length}',
                    Icons.groups,
                    const Color(0xFF159A9C),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _summaryCard(
                    context,
                    state.tr('رسائل جديدة', 'New messages'),
                    '${totalUnread(state)}',
                    Icons.mark_chat_unread,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _summaryCard(
                    context,
                    state.tr('تمارين اليوم', 'Today'),
                    '$todayExercises',
                    Icons.fitness_center,
                    Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              style: const TextStyle(fontSize: 17),
              decoration: InputDecoration(
                hintText: state.tr('ابحث باسم المريض أو الكود...',
                    'Search by name or code...'),
                hintStyle: const TextStyle(fontSize: 15),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF159A9C)),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    state.tr('قائمة المرضى', 'Patients List'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF123B66),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${patients.length}',
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (patients.isEmpty)
              _emptyState(context, state)
            else
              ...patients
                  .map((patient) => _patientCard(context, state, patient)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  int totalUnread(AppState state) => state.totalDoctorUnreadMessages;

  Widget _summaryCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 5),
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
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _patientCard(
      BuildContext context, AppState state, PatientUser patient) {
    final average = state.patientAverage(patient);
    final adherence = state.patientAdherence(patient);
    final lastActivity = state.patientLastActivity(patient);
    final unread = state.doctorUnreadMessages(patient);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: unread > 0
              ? const Color(0xFF159A9C).withOpacity(0.5)
              : Colors.grey.shade200,
          width: unread > 0 ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PatientFollowupPage(patientEmail: patient.email),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor:
                            const Color(0xFF159A9C).withOpacity(0.12),
                        child: Text(
                          patient.fullName.isEmpty
                              ? 'م'
                              : patient.fullName.substring(0, 1),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF159A9C),
                          ),
                        ),
                      ),
                      if (unread > 0)
                        Positioned(
                          right: -6,
                          top: -6,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$unread',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patient.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${patient.patientCode} • ${patient.age > 0 ? "${patient.age} ${state.tr("سنة", "yrs")}" : state.tr("العمر غير محدد", "Age not set")}',
                          style:
                              const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios,
                      size: 16, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _miniStat(
                      state.tr('المتوسط', 'Average'),
                      '$average%',
                      const Color(0xFF159A9C),
                    ),
                  ),
                  Expanded(
                    child: _miniStat(
                      state.tr('الالتزام', 'Adherence'),
                      '$adherence%',
                      Colors.green,
                    ),
                  ),
                  Expanded(
                    child: _miniStat(
                      state.tr('آخر نشاط', 'Last activity'),
                      lastActivity == null
                          ? '—'
                          : intl.DateFormat('MM/dd').format(lastActivity),
                      Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(
                  value: average / 100,
                  minHeight: 6,
                  backgroundColor: Colors.grey.shade200,
                  color: average >= 75
                      ? Colors.green
                      : (average >= 50
                          ? const Color(0xFF159A9C)
                          : Colors.orange),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniStat(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontSize: 15, fontWeight: FontWeight.bold, color: color),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _emptyState(BuildContext context, AppState state) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.groups_outlined, size: 60, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            _query.isEmpty
                ? state.tr(
                    'لا يوجد مرضى مسجلون بعد', 'No registered patients yet')
                : state.tr('لا توجد نتائج مطابقة', 'No matching results'),
            style: const TextStyle(fontSize: 17, color: Colors.grey),
          ),
          if (_query.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              state.tr(
                'اطلب من المريض إنشاء حساب من شاشة "تسجيل مريض جديد" ليظهر هنا.',
                'Have the patient register from the patient registration screen.',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 13, color: Colors.grey, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}
