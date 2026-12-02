import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

// سجل التمرين
class ExerciseRecord {
  final String exerciseId;
  final String domain;
  final int level;
  final int score;
  final double durationSeconds;
  final DateTime completedAt;

  ExerciseRecord({
    required this.exerciseId,
    required this.domain,
    required this.level,
    required this.score,
    required this.durationSeconds,
    required this.completedAt,
  });

  Map<String, dynamic> toJson() => {
        'exerciseId': exerciseId,
        'domain': domain,
        'level': level,
        'score': score,
        'durationSeconds': durationSeconds,
        'completedAt': completedAt.toIso8601String(),
      };

  factory ExerciseRecord.fromJson(Map<String, dynamic> json) => ExerciseRecord(
        exerciseId: json['exerciseId'],
        domain: json['domain'],
        level: json['level'],
        score: json['score'],
        durationSeconds: (json['durationSeconds'] as num).toDouble(),
        completedAt: DateTime.parse(json['completedAt']),
      );
}

// رسالة محادثة بين الطبيب والمريض
class ChatMessage {
  final String senderRole; // 'doctor' أو 'patient'
  final String senderName;
  final String text;
  final DateTime sentAt;
  bool readByDoctor;
  bool readByPatient;

  ChatMessage({
    required this.senderRole,
    required this.senderName,
    required this.text,
    required this.sentAt,
    this.readByDoctor = false,
    this.readByPatient = false,
  });

  bool get isFromDoctor => senderRole == 'doctor';

  Map<String, dynamic> toJson() => {
        'senderRole': senderRole,
        'senderName': senderName,
        'text': text,
        'sentAt': sentAt.toIso8601String(),
        'readByDoctor': readByDoctor,
        'readByPatient': readByPatient,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        senderRole: json['senderRole'] ?? 'patient',
        senderName: json['senderName'] ?? '',
        text: json['text'] ?? '',
        sentAt: DateTime.parse(json['sentAt']),
        readByDoctor: json['readByDoctor'] ?? true,
        readByPatient: json['readByPatient'] ?? true,
      );
}

// تمرين يضيفه الطبيب للمريض
class AssignedExercise {
  final String id;
  final String title;
  final String domain;
  final String instructions;
  final int targetRepetitions;
  int completedRepetitions;
  final DateTime assignedAt;
  final DateTime? dueDate;
  final String doctorName;

  AssignedExercise({
    required this.id,
    required this.title,
    required this.domain,
    required this.instructions,
    required this.targetRepetitions,
    this.completedRepetitions = 0,
    required this.assignedAt,
    this.dueDate,
    required this.doctorName,
  });

  bool get isCompleted =>
      targetRepetitions > 0 && completedRepetitions >= targetRepetitions;

  double get progress => targetRepetitions <= 0
      ? 0
      : (completedRepetitions / targetRepetitions).clamp(0.0, 1.0).toDouble();

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'domain': domain,
        'instructions': instructions,
        'targetRepetitions': targetRepetitions,
        'completedRepetitions': completedRepetitions,
        'assignedAt': assignedAt.toIso8601String(),
        'dueDate': dueDate?.toIso8601String(),
        'doctorName': doctorName,
      };

  factory AssignedExercise.fromJson(Map<String, dynamic> json) =>
      AssignedExercise(
        id: json['id'],
        title: json['title'] ?? '',
        domain: json['domain'] ?? '',
        instructions: json['instructions'] ?? '',
        targetRepetitions: json['targetRepetitions'] ?? 1,
        completedRepetitions: json['completedRepetitions'] ?? 0,
        assignedAt: DateTime.parse(json['assignedAt']),
        dueDate:
            json['dueDate'] == null ? null : DateTime.tryParse(json['dueDate']),
        doctorName: json['doctorName'] ?? '',
      );
}

// ملاحظة يكتبها الطبيب في ملف المريض
class DoctorNote {
  final String text;
  final DateTime createdAt;
  final String doctorName;

  DoctorNote({
    required this.text,
    required this.createdAt,
    required this.doctorName,
  });

  Map<String, dynamic> toJson() => {
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'doctorName': doctorName,
      };

  factory DoctorNote.fromJson(Map<String, dynamic> json) => DoctorNote(
        text: json['text'] ?? '',
        createdAt: DateTime.parse(json['createdAt']),
        doctorName: json['doctorName'] ?? '',
      );
}

// حساب الطبيب
class DoctorUser {
  String fullName;
  final String email;
  String password;
  String specialty;
  String hospital;
  String phone;

  DoctorUser({
    required this.fullName,
    required this.email,
    required this.password,
    required this.specialty,
    required this.hospital,
    required this.phone,
  });

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'password': password,
        'specialty': specialty,
        'hospital': hospital,
        'phone': phone,
      };

  factory DoctorUser.fromJson(Map<String, dynamic> json) => DoctorUser(
        fullName: json['fullName'] ?? '',
        email: json['email'] ?? '',
        password: json['password'] ?? '',
        specialty: json['specialty'] ?? '',
        hospital: json['hospital'] ?? '',
        phone: json['phone'] ?? '',
      );
}

// ملف المريض
class PatientUser {
  String fullName;
  final String email;
  final String password;
  final String patientCode;
  int currentLevel;
  int doctorAssignedSessions;
  List<ExerciseRecord> history;
  Map<String, bool> schedule;
  List<String> assignedDomains;
  List<Map<String, dynamic>> aiNotifications;
  List<AssignedExercise> assignedExercises;
  List<ChatMessage> chatMessages;
  List<DoctorNote> doctorNotes;

  // بيانات الملف الشخصي
  String phone;
  int age;
  String gender;
  String strokeDate;
  String diagnosis;
  String affectedSide;
  String emergencyContact;
  String address;
  String nextAppointment;
  String doctorName;

  PatientUser({
    required this.fullName,
    required this.email,
    required this.password,
    required this.patientCode,
    this.currentLevel = 1,
    this.doctorAssignedSessions = 24,
    List<ExerciseRecord>? history,
    Map<String, bool>? schedule,
    List<String>? assignedDomains,
    List<Map<String, dynamic>>? aiNotifications,
    List<AssignedExercise>? assignedExercises,
    List<ChatMessage>? chatMessages,
    List<DoctorNote>? doctorNotes,
    this.phone = '',
    this.age = 0,
    this.gender = '',
    this.strokeDate = '',
    this.diagnosis = '',
    this.affectedSide = '',
    this.emergencyContact = '',
    this.address = '',
    this.nextAppointment = '',
    this.doctorName = '',
  })  : history = history ?? [],
        schedule = schedule ?? {},
        assignedDomains = assignedDomains ?? [],
        aiNotifications = aiNotifications ?? [],
        assignedExercises = assignedExercises ?? [],
        chatMessages = chatMessages ?? [],
        doctorNotes = doctorNotes ?? [];

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'password': password,
        'patientCode': patientCode,
        'currentLevel': currentLevel,
        'doctorAssignedSessions': doctorAssignedSessions,
        'history': history.map((e) => e.toJson()).toList(),
        'schedule': schedule,
        'assignedDomains': assignedDomains,
        'aiNotifications': aiNotifications,
        'assignedExercises': assignedExercises.map((e) => e.toJson()).toList(),
        'chatMessages': chatMessages.map((e) => e.toJson()).toList(),
        'doctorNotes': doctorNotes.map((e) => e.toJson()).toList(),
        'phone': phone,
        'age': age,
        'gender': gender,
        'strokeDate': strokeDate,
        'diagnosis': diagnosis,
        'affectedSide': affectedSide,
        'emergencyContact': emergencyContact,
        'address': address,
        'nextAppointment': nextAppointment,
        'doctorName': doctorName,
      };

  factory PatientUser.fromJson(Map<String, dynamic> json) => PatientUser(
        fullName: json['fullName'] ?? '',
        email: json['email'] ?? '',
        password: json['password'] ?? '',
        patientCode: json['patientCode'] ?? '',
        currentLevel: json['currentLevel'] ?? 1,
        doctorAssignedSessions: json['doctorAssignedSessions'] ?? 24,
        history: ((json['history'] as List?) ?? [])
            .map((e) => ExerciseRecord.fromJson(e))
            .toList(),
        schedule: Map<String, bool>.from(json['schedule'] ?? {}),
        assignedDomains: List<String>.from(json['assignedDomains'] ?? []),
        aiNotifications: List<Map<String, dynamic>>.from(
          (json['aiNotifications'] as List?) ?? const [],
        ),
        assignedExercises: ((json['assignedExercises'] as List?) ?? [])
            .map((e) => AssignedExercise.fromJson(e))
            .toList(),
        chatMessages: ((json['chatMessages'] as List?) ?? [])
            .map((e) => ChatMessage.fromJson(e))
            .toList(),
        doctorNotes: ((json['doctorNotes'] as List?) ?? [])
            .map((e) => DoctorNote.fromJson(e))
            .toList(),
        phone: json['phone'] ?? '',
        age: json['age'] ?? 0,
        gender: json['gender'] ?? '',
        strokeDate: json['strokeDate'] ?? '',
        diagnosis: json['diagnosis'] ?? '',
        affectedSide: json['affectedSide'] ?? '',
        emergencyContact: json['emergencyContact'] ?? '',
        address: json['address'] ?? '',
        nextAppointment: json['nextAppointment'] ?? '',
        doctorName: json['doctorName'] ?? '',
      );
}

class AppState extends ChangeNotifier {
  static final AppState instance = AppState();

  static const String demoDoctorEmail = 'doctor@rehab.app';
  static const String demoDoctorPassword = '123456';

  static const List<String> cognitiveDomains = [
    'الذاكرة',
    'الانتباه',
    'سرعة الاستجابة',
    'حل المشكلات',
    'الإدراك البصري',
    'اللغة',
  ];

  ThemeMode themeMode = ThemeMode.light;
  Locale locale = const Locale('ar');
  Map<String, PatientUser> _registeredPatients = {};
  PatientUser? activeUser;
  DoctorUser? activeDoctor;

  Map<String, DoctorUser> _registeredDoctors = {
    demoDoctorEmail: DoctorUser(
      fullName: 'د. سارة العلي',
      email: demoDoctorEmail,
      password: demoDoctorPassword,
      specialty: 'أخصائية التأهيل المعرفي',
      hospital: 'مركز الأمل للتأهيل العصبي',
      phone: '0599000000',
    ),
  };

  bool get isLoggedIn => activeUser != null;
  bool get isDoctorLoggedIn => activeDoctor != null;
  bool get isArabic => locale.languageCode == 'ar';

  AppState() {
    _loadData();
  }

  String get clinicalDisclaimer => tr(
        'هذه المنصة أداة مساعدة للتأهيل والمتابعة المعرفية ولا تُعد بديلاً عن التشخيص الطبي أو تقييم الطبيب.',
        'This platform is a support tool for cognitive rehabilitation and does not replace medical diagnosis or professional evaluation.',
      );

  Future<File> _getStorageFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/patients_data_final_v10.json');
  }

  Future<File> _getDoctorsStorageFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/doctors_data_v1.json');
  }

  Future<void> _loadData() async {
    try {
      final file = await _getStorageFile();
      if (await file.exists()) {
        final data = await file.readAsString();
        final decoded = json.decode(data) as Map<String, dynamic>;
        _registeredPatients = decoded.map(
          (key, value) => MapEntry(key, PatientUser.fromJson(value)),
        );
      } else {
        // بيانات تجريبية عند أول تشغيل لتسهيل معاينة لوحة الطبيب
        _registeredPatients = _seedDemoPatients();
        await _saveData();
      }
    } catch (e) {
      debugPrint('Error loading patients: $e');
      _registeredPatients = _seedDemoPatients();
    }

    try {
      final doctorsFile = await _getDoctorsStorageFile();
      if (await doctorsFile.exists()) {
        final data = await doctorsFile.readAsString();
        final decoded = json.decode(data) as Map<String, dynamic>;
        _registeredDoctors.addAll(
          decoded
              .map((key, value) => MapEntry(key, DoctorUser.fromJson(value))),
        );
      }
    } catch (e) {
      debugPrint('Error loading doctors: $e');
    }

    notifyListeners();
  }

  Future<void> _saveData() async {
    try {
      final file = await _getStorageFile();
      final data = json.encode(
        _registeredPatients.map((key, value) => MapEntry(key, value.toJson())),
      );
      await file.writeAsString(data);
    } catch (e) {
      debugPrint('Error saving: $e');
    }
  }

  Future<void> _saveDoctors() async {
    try {
      final file = await _getDoctorsStorageFile();
      final data = json.encode(
        _registeredDoctors.map((key, value) => MapEntry(key, value.toJson())),
      );
      await file.writeAsString(data);
    } catch (e) {
      debugPrint('Error saving doctors: $e');
    }
  }

  bool createAccount({
    required String name,
    required String email,
    required String password,
  }) {
    final key = email.trim().toLowerCase();
    if (_registeredPatients.containsKey(key)) return false;
    final newUser = PatientUser(
      fullName: name.trim(),
      email: key,
      password: password,
      patientCode: 'P-${1000 + _registeredPatients.length + 1}',
      history: [],
      schedule: {
        'الأحد': true,
        'الإثنين': true,
        'الثلاثاء': false,
        'الأربعاء': true,
        'الخميس': false,
        'الجمعة': false,
        'السبت': false,
      },
      assignedDomains: List<String>.from(cognitiveDomains),
      doctorName: activeDoctor?.fullName ?? 'د. سارة العلي',
    );
    _registeredPatients[key] = newUser;
    activeDoctor = null;
    activeUser = newUser;
    _saveData();
    notifyListeners();
    return true;
  }

  bool loginUser(String email, String password) {
    final key = email.trim().toLowerCase();
    if (_registeredPatients.containsKey(key) &&
        _registeredPatients[key]!.password == password) {
      activeDoctor = null;
      activeUser = _registeredPatients[key];
      notifyListeners();
      return true;
    }
    return false;
  }

  bool loginDoctor(String email, String password) {
    final key = email.trim().toLowerCase();
    final doctor = _registeredDoctors[key];
    if (doctor != null && doctor.password == password) {
      activeUser = null;
      activeDoctor = doctor;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    activeUser = null;
    notifyListeners();
  }

  void logoutDoctor() {
    activeDoctor = null;
    notifyListeners();
  }

  void updateDoctorProfile({
    required String fullName,
    required String specialty,
    required String hospital,
    required String phone,
  }) {
    final doctor = activeDoctor;
    if (doctor == null) return;
    doctor.fullName = fullName;
    doctor.specialty = specialty;
    doctor.hospital = hospital;
    doctor.phone = phone;
    _saveDoctors();
    notifyListeners();
  }

  void setThemeMode(bool dark) {
    themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setLocale(String languageCode) {
    locale = Locale(languageCode);
    notifyListeners();
  }

  void logExerciseAttempt({
    required String exerciseId,
    required String domain,
    required int level,
    required int score,
    required double durationSeconds,
  }) {
    if (activeUser == null) return;
    activeUser!.history.add(
      ExerciseRecord(
        exerciseId: exerciseId,
        domain: domain,
        level: level,
        score: score,
        durationSeconds: durationSeconds,
        completedAt: DateTime.now(),
      ),
    );
    _runAIAdaptationEngine(domain);
    _saveData();
    notifyListeners();
  }

  void _runAIAdaptationEngine(String domain) {
    final history =
        activeUser!.history.where((r) => r.domain == domain).toList();
    if (history.length < 2) return;
    final last = history.last;
    final prev = history[history.length - 2];
    if (last.score >= 85 && prev.score >= 80 && activeUser!.currentLevel < 3) {
      activeUser!.currentLevel++;
      _addAIInsight(
        tr('تطور: تم رفع مستواك في $domain.', 'Level Up in $domain.'),
        false,
      );
    } else if (last.score < 50 &&
        prev.score < 50 &&
        activeUser!.currentLevel > 1) {
      activeUser!.currentLevel--;
      _addAIInsight(
        tr('تعديل: تم تقليل الصعوبة لتناسبك.', 'Difficulty reduced.'),
        false,
      );
    }
    if (last.score < prev.score - 25) {
      _addAIInsight(
        tr('تنبيه: تراجع في $domain.', 'Warning: decline in $domain.'),
        true,
      );
    }
  }

  void _addAIInsight(String msg, bool isAlert) {
    activeUser?.aiNotifications.insert(0, {
      'message': msg,
      'time': DateTime.now().toIso8601String(),
      'isAlert': isAlert,
    });
  }

  // ===================== المرضى والطبيب =====================

  List<PatientUser> get patients => _registeredPatients.values.toList();

  PatientUser? patientByEmail(String email) =>
      _registeredPatients[email.trim().toLowerCase()];

  int patientAverage(PatientUser patient) {
    if (patient.history.isEmpty) return 0;
    final total = patient.history.fold<int>(0, (acc, e) => acc + e.score);
    return (total / patient.history.length).round();
  }

  int patientDomainScore(PatientUser patient, String domain) {
    final records = patient.history.where((r) => r.domain == domain).toList();
    if (records.isEmpty) return 0;
    final total = records.fold<int>(0, (acc, e) => acc + e.score);
    return (total / records.length).round();
  }

  int patientCompletedSessions(PatientUser patient) =>
      (patient.history.length / 6).floor();

  DateTime? patientLastActivity(PatientUser patient) {
    if (patient.history.isEmpty) return null;
    return patient.history
        .map((e) => e.completedAt)
        .reduce((a, b) => a.isAfter(b) ? a : b);
  }

  int patientAdherence(PatientUser patient) {
    final now = DateTime.now();
    final activeDays = <String>{};
    for (final record in patient.history) {
      final diff = now.difference(record.completedAt).inDays;
      if (diff >= 0 && diff < 7) {
        activeDays.add(
            '${record.completedAt.year}-${record.completedAt.month}-${record.completedAt.day}');
      }
    }
    final scheduledDays = patient.schedule.values.where((v) => v).length;
    if (scheduledDays == 0) return activeDays.isEmpty ? 0 : 100;
    final percent = (activeDays.length / scheduledDays * 100).round();
    return percent > 100 ? 100 : percent;
  }

  int patientUnreadMessages(PatientUser patient) => patient.chatMessages
      .where((m) => m.isFromDoctor && !m.readByPatient)
      .length;

  int doctorUnreadMessages(PatientUser patient) => patient.chatMessages
      .where((m) => !m.isFromDoctor && !m.readByDoctor)
      .length;

  int get totalDoctorUnreadMessages =>
      patients.fold(0, (acc, p) => acc + doctorUnreadMessages(p));

  int get patientUnreadCount =>
      activeUser == null ? 0 : patientUnreadMessages(activeUser!);

  String chatPreview(PatientUser patient) {
    if (patient.chatMessages.isEmpty) {
      return tr('لا توجد رسائل بعد', 'No messages yet');
    }
    return patient.chatMessages.last.text;
  }

  void sendMessage({
    required PatientUser patient,
    required bool fromDoctor,
    required String text,
  }) {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;
    patient.chatMessages.add(
      ChatMessage(
        senderRole: fromDoctor ? 'doctor' : 'patient',
        senderName: fromDoctor
            ? (activeDoctor?.fullName ?? patient.doctorName)
            : patient.fullName,
        text: cleanText,
        sentAt: DateTime.now(),
        readByDoctor: fromDoctor,
        readByPatient: !fromDoctor,
      ),
    );
    _saveData();
    notifyListeners();
  }

  void markChatRead(PatientUser patient, {required bool asDoctor}) {
    var changed = false;
    for (final message in patient.chatMessages) {
      if (asDoctor && !message.isFromDoctor && !message.readByDoctor) {
        message.readByDoctor = true;
        changed = true;
      } else if (!asDoctor && message.isFromDoctor && !message.readByPatient) {
        message.readByPatient = true;
        changed = true;
      }
    }
    if (changed) {
      _saveData();
      notifyListeners();
    }
  }

  void assignExercise({
    required PatientUser patient,
    required String title,
    required String domain,
    required String instructions,
    required int targetRepetitions,
    DateTime? dueDate,
  }) {
    final doctorName = activeDoctor?.fullName ?? patient.doctorName;
    final now = DateTime.now();
    patient.doctorName = doctorName;
    patient.assignedExercises.insert(
      0,
      AssignedExercise(
        id: 'assigned_${now.millisecondsSinceEpoch}',
        title: title.trim(),
        domain: domain,
        instructions: instructions.trim(),
        targetRepetitions: targetRepetitions < 1 ? 1 : targetRepetitions,
        assignedAt: now,
        dueDate: dueDate,
        doctorName: doctorName,
      ),
    );
    patient.aiNotifications.insert(0, {
      'message': tr(
        'أضاف طبيبك تمريناً جديداً: $title',
        'Your doctor assigned a new exercise: $title',
      ),
      'time': now.toIso8601String(),
      'isAlert': false,
    });
    _saveData();
    notifyListeners();
  }

  void deleteAssignedExercise(PatientUser patient, String exerciseId) {
    patient.assignedExercises.removeWhere((e) => e.id == exerciseId);
    _saveData();
    notifyListeners();
  }

  bool completeAssignedExercise(PatientUser patient, String exerciseId) {
    AssignedExercise? exercise;
    for (final item in patient.assignedExercises) {
      if (item.id == exerciseId) {
        exercise = item;
        break;
      }
    }
    if (exercise == null || exercise.isCompleted) return false;

    exercise.completedRepetitions++;
    if (exercise.isCompleted) {
      patient.aiNotifications.insert(0, {
        'message': tr(
          'أكملت تمرين الطبيب: ${exercise.title}',
          'You completed the doctor exercise: ${exercise.title}',
        ),
        'time': DateTime.now().toIso8601String(),
        'isAlert': false,
      });
    }
    _saveData();
    notifyListeners();
    return true;
  }

  void addDoctorNote(PatientUser patient, String text) {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;
    patient.doctorNotes.insert(
      0,
      DoctorNote(
        text: cleanText,
        createdAt: DateTime.now(),
        doctorName: activeDoctor?.fullName ?? patient.doctorName,
      ),
    );
    _saveData();
    notifyListeners();
  }

  void updatePatientSchedule(PatientUser patient, Map<String, bool> schedule) {
    patient.schedule = Map<String, bool>.from(schedule);
    _saveData();
    notifyListeners();
  }

  void updateNextAppointment(PatientUser patient, String value) {
    patient.nextAppointment = value.trim();
    _saveData();
    notifyListeners();
  }

  void updatePatientProfile({
    required String fullName,
    required String phone,
    required int age,
    required String gender,
    required String strokeDate,
    required String diagnosis,
    required String affectedSide,
    required String emergencyContact,
    required String address,
  }) {
    final patient = activeUser;
    if (patient == null) return;
    patient.fullName = fullName.trim();
    patient.phone = phone.trim();
    patient.age = age;
    patient.gender = gender;
    patient.strokeDate = strokeDate;
    patient.diagnosis = diagnosis.trim();
    patient.affectedSide = affectedSide;
    patient.emergencyContact = emergencyContact.trim();
    patient.address = address.trim();
    _saveData();
    notifyListeners();
  }

  List<AssignedExercise> get assignedExercises =>
      activeUser?.assignedExercises ?? [];
  List<DoctorNote> get doctorNotes => activeUser?.doctorNotes ?? [];
  List<ChatMessage> get chatMessages => activeUser?.chatMessages ?? [];

  List<String> getAIRecommendations() {
    if (activeUser == null) return [];
    Map<String, int> s = {
      'الذاكرة': memoryScore,
      'الانتباه': attentionScore,
      'سرعة الاستجابة': reactionScore,
      'حل المشكلات': problemSolvingScore,
      'الإدراك البصري': visualScore,
      'اللغة': languageScore,
    };
    var sorted = s.entries.toList()..sort((a, b) => a.value.compareTo(b.value));
    return sorted.take(2).map((e) => e.key).toList();
  }

  String get patientName => activeUser?.fullName ?? '';
  String get patientId => activeUser?.patientCode ?? '';
  int get userLevel => activeUser?.currentLevel ?? 1;
  List<ExerciseRecord> get exerciseHistory => activeUser?.history ?? [];
  Map<String, bool> get trainingDays => activeUser?.schedule ?? {};
  List<Map<String, dynamic>> get aiNotifications =>
      activeUser?.aiNotifications ?? [];
  List<String> get assignedDomains => activeUser?.assignedDomains ?? [];

  List<ExerciseRecord> get todayRecords {
    final now = DateTime.now();
    return activeUser?.history
            .where((r) =>
                r.completedAt.year == now.year &&
                r.completedAt.month == now.month &&
                r.completedAt.day == now.day)
            .toList() ??
        [];
  }

  int get completedExercisesCount => activeUser?.history.length ?? 0;
  int get completedSessionsCount => (completedExercisesCount / 6).floor();

  int getDomainScore(String d) {
    final r = activeUser?.history.where((x) => x.domain == d).toList() ?? [];
    return r.isEmpty
        ? 0
        : (r.fold(0, (acc, val) => acc + val.score) / r.length).round();
  }

  int get memoryScore => getDomainScore('الذاكرة');
  int get attentionScore => getDomainScore('الانتباه');
  int get reactionScore => getDomainScore('سرعة الاستجابة');
  int get problemSolvingScore => getDomainScore('حل المشكلات');
  int get visualScore => getDomainScore('الإدراك البصري');
  int get languageScore => getDomainScore('اللغة');

  int get totalPercentage => completedExercisesCount == 0
      ? 0
      : (activeUser!.history.fold(0, (acc, val) => acc + val.score) /
              completedExercisesCount)
          .round();

  double get totalTimeSpentMinutes => completedExercisesCount == 0
      ? 0.0
      : activeUser!.history.fold(0.0, (acc, val) => acc + val.durationSeconds) /
          60.0;

  bool isDomainCompletedToday(String d) =>
      todayRecords.any((r) => r.domain == d);

  String tr(String ar, String en) => isArabic ? ar : en;

  // ===================== بيانات تجريبية =====================

  Map<String, PatientUser> _seedDemoPatients() {
    final now = DateTime.now();
    final first = PatientUser(
      fullName: 'أحمد محمد',
      email: 'demo@patient.app',
      password: '123456',
      patientCode: 'P-1001',
      currentLevel: 2,
      phone: '0599123456',
      age: 58,
      gender: 'ذكر',
      strokeDate: '2025/08/10',
      diagnosis: 'جلطة دماغية إقفارية',
      affectedSide: 'الجانب الأيسر',
      emergencyContact: 'سارة محمد - 0598765432',
      address: 'غزة - الرمال',
      nextAppointment: '2026/12/10 10:00',
      doctorName: 'د. سارة العلي',
      schedule: {
        'الأحد': true,
        'الإثنين': true,
        'الثلاثاء': false,
        'الأربعاء': true,
        'الخميس': false,
        'الجمعة': false,
        'السبت': false,
      },
      assignedDomains: List<String>.from(cognitiveDomains),
      history: [
        ExerciseRecord(
          exerciseId: 'demo_1',
          domain: 'الذاكرة',
          level: 2,
          score: 78,
          durationSeconds: 62,
          completedAt: now.subtract(const Duration(days: 1, hours: 2)),
        ),
        ExerciseRecord(
          exerciseId: 'demo_2',
          domain: 'الانتباه',
          level: 2,
          score: 85,
          durationSeconds: 54,
          completedAt: now.subtract(const Duration(days: 1, hours: 1)),
        ),
        ExerciseRecord(
          exerciseId: 'demo_3',
          domain: 'سرعة الاستجابة',
          level: 2,
          score: 71,
          durationSeconds: 43,
          completedAt: now.subtract(const Duration(days: 2)),
        ),
        ExerciseRecord(
          exerciseId: 'demo_4',
          domain: 'حل المشكلات',
          level: 2,
          score: 66,
          durationSeconds: 88,
          completedAt: now.subtract(const Duration(days: 3)),
        ),
        ExerciseRecord(
          exerciseId: 'demo_5',
          domain: 'الإدراك البصري',
          level: 2,
          score: 90,
          durationSeconds: 57,
          completedAt: now.subtract(const Duration(days: 4)),
        ),
        ExerciseRecord(
          exerciseId: 'demo_6',
          domain: 'اللغة',
          level: 2,
          score: 74,
          durationSeconds: 70,
          completedAt: now.subtract(const Duration(days: 5)),
        ),
      ],
      assignedExercises: [
        AssignedExercise(
          id: 'demo_ex_1',
          title: 'تمرين تذكر أسماء الأشياء',
          domain: 'الذاكرة',
          instructions: 'شاهد الصور لمدة 5 ثوانٍ ثم اختر الصور التي تذكرتها.',
          targetRepetitions: 3,
          completedRepetitions: 1,
          assignedAt: now.subtract(const Duration(days: 2)),
          dueDate: now.add(const Duration(days: 3)),
          doctorName: 'د. سارة العلي',
        ),
        AssignedExercise(
          id: 'demo_ex_2',
          title: 'تدريب سرعة الاستجابة',
          domain: 'سرعة الاستجابة',
          instructions: 'اضغط فور تحول الدائرة إلى اللون الأخضر.',
          targetRepetitions: 2,
          completedRepetitions: 0,
          assignedAt: now.subtract(const Duration(days: 1)),
          dueDate: now.add(const Duration(days: 5)),
          doctorName: 'د. سارة العلي',
        ),
      ],
      doctorNotes: [
        DoctorNote(
          text: 'تحسن واضح في الانتباه، ننصح بالاستمرار على نفس مستوى الذاكرة.',
          createdAt: now.subtract(const Duration(days: 2)),
          doctorName: 'د. سارة العلي',
        ),
      ],
      chatMessages: [
        ChatMessage(
          senderRole: 'doctor',
          senderName: 'د. سارة العلي',
          text: 'صباح الخير أحمد، كيف كان أداؤك في تمارين هذا الأسبوع؟',
          sentAt: now.subtract(const Duration(days: 1, hours: 5)),
          readByDoctor: true,
          readByPatient: true,
        ),
        ChatMessage(
          senderRole: 'patient',
          senderName: 'أحمد محمد',
          text: 'الحمد لله، التمارين كانت جيدة لكن تمرين الذاكرة صعب قليلاً.',
          sentAt: now.subtract(const Duration(days: 1, hours: 4)),
          readByDoctor: false,
          readByPatient: true,
        ),
      ],
      aiNotifications: [
        {
          'message': 'تم تعيين تمرين جديد من طبيبك: تمرين تذكر أسماء الأشياء',
          'time': now.subtract(const Duration(days: 2)).toIso8601String(),
          'isAlert': false,
        },
      ],
    );

    final second = PatientUser(
      fullName: 'سمر خالد',
      email: 'samar@patient.app',
      password: '123456',
      patientCode: 'P-1002',
      currentLevel: 1,
      phone: '0599555666',
      age: 49,
      gender: 'أنثى',
      strokeDate: '2025/11/02',
      diagnosis: 'جلطة دماغية',
      affectedSide: 'الجانب الأيمن',
      emergencyContact: 'محمد خالد - 0599777888',
      address: 'غزة - النصر',
      nextAppointment: '2026/12/12 09:30',
      doctorName: 'د. سارة العلي',
      schedule: {
        'الأحد': true,
        'الإثنين': false,
        'الثلاثاء': true,
        'الأربعاء': false,
        'الخميس': true,
        'الجمعة': false,
        'السبت': false,
      },
      assignedDomains: List<String>.from(cognitiveDomains),
      history: [
        ExerciseRecord(
          exerciseId: 'samar_1',
          domain: 'الذاكرة',
          level: 1,
          score: 60,
          durationSeconds: 72,
          completedAt: now.subtract(const Duration(days: 2)),
        ),
        ExerciseRecord(
          exerciseId: 'samar_2',
          domain: 'اللغة',
          level: 1,
          score: 55,
          durationSeconds: 80,
          completedAt: now.subtract(const Duration(days: 3)),
        ),
      ],
      assignedExercises: [
        AssignedExercise(
          id: 'samar_ex_1',
          title: 'تمرين مطابقة الكلمات بالصور',
          domain: 'اللغة',
          instructions: 'اختر الصورة الصحيحة التي تعبر عن الكلمة الظاهرة.',
          targetRepetitions: 2,
          completedRepetitions: 0,
          assignedAt: now.subtract(const Duration(days: 1)),
          dueDate: now.add(const Duration(days: 6)),
          doctorName: 'د. سارة العلي',
        ),
      ],
      chatMessages: [
        ChatMessage(
          senderRole: 'patient',
          senderName: 'سمر خالد',
          text: 'دكتورة، هل يمكن تخفيف عدد التمارين هذا الأسبوع؟',
          sentAt: now.subtract(const Duration(hours: 6)),
          readByDoctor: false,
          readByPatient: true,
        ),
      ],
    );

    return {
      first.email: first,
      second.email: second,
    };
  }
}
