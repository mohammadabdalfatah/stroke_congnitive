import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import 'staff_common.dart';

class StaffPatientDetailPage extends StatefulWidget {
  const StaffPatientDetailPage({
    super.key,
    required this.patientId,
    this.initialName = '',
  });

  final int patientId;
  final String initialName;

  @override
  State<StaffPatientDetailPage> createState() => _StaffPatientDetailPageState();
}

class _StaffPatientDetailPageState extends State<StaffPatientDetailPage> {
  bool _loading = true;
  String _error = '';
  Map<String, dynamic> _patient = {};
  Map<String, dynamic> _adaptive = {};
  List<Map<String, dynamic>> _templates = [];
  String? _selectedTemplate;
  bool _applyingTemplate = false;
  bool _applyingAdaptive = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final results = await Future.wait<dynamic>([
        ApiClient.instance.get('/therapist/patients/${widget.patientId}'),
        ApiClient.instance
            .get('/therapist/patients/${widget.patientId}/plan/adaptive'),
        ApiClient.instance.get('/therapist/plan-templates',
            query: {'include_inactive': 'false'}),
      ]);
      if (!mounted) return;
      final templatesRaw = results[2] is Map && results[2]['items'] is List
          ? results[2]['items'] as List
          : const [];
      setState(() {
        _patient = _map(results[0]);
        _adaptive = _map(results[1]);
        _templates = templatesRaw
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  Map<String, dynamic> _map(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  List<dynamic> _list(dynamic value) => value is List ? value : const [];

  String get _name {
    final name = '${_patient['name'] ?? ''}';
    return name.isEmpty ? widget.initialName : name;
  }

  Future<void> _applyTemplate() async {
    final templateId = int.tryParse(_selectedTemplate ?? '');
    if (templateId == null) {
      staffSnack(context, 'اختر قالبًا أولًا.', error: true);
      return;
    }
    setState(() => _applyingTemplate = true);
    try {
      await ApiClient.instance.post(
          '/therapist/patients/${widget.patientId}/plan/apply-template/$templateId');
      if (!mounted) return;
      setState(() => _applyingTemplate = false);
      staffSnack(context, 'تم تطبيق القالب على خطة المريض');
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _applyingTemplate = false;
        _error = error.message;
      });
    }
  }

  Future<void> _applyAdaptive() async {
    setState(() => _applyingAdaptive = true);
    try {
      final result = await ApiClient.instance
          .post('/therapist/patients/${widget.patientId}/plan/adaptive/apply');
      if (!mounted) return;
      setState(() => _applyingAdaptive = false);
      final level = _map(_map(result)['adaptive'])['currentLevelLabel'];
      staffSnack(context,
          'تم تحديث مستوى الصعوبة إلى «${level ?? 'المستوى المقترح'}»');
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _applyingAdaptive = false;
        _error = error.message;
      });
    }
  }

  Future<void> _createAccount() async {
    final controllerEmail = TextEditingController();
    final controllerPassword = TextEditingController();
    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('إنشاء حساب دخول للمريض',
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.bold, color: staffNavy)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'سيستخدم المريض هذا البريد وكلمة المرور للدخول إلى التطبيق والويب بنفس البيانات.',
              style: TextStyle(fontSize: 12, height: 1.6, color: staffMuted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controllerEmail,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controllerPassword,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'كلمة المرور'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () async {
              final email = controllerEmail.text.trim();
              final password = controllerPassword.text;
              if (email.isEmpty || password.length < 6) {
                staffSnack(dialogContext,
                    'أدخل بريدًا صحيحًا وكلمة مرور من 6 أحرف على الأقل.',
                    error: true);
                return;
              }
              try {
                await ApiClient.instance.post(
                  '/therapist/patients/${widget.patientId}/account',
                  body: {'email': email, 'password': password},
                );
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext, true);
                }
              } on ApiException catch (error) {
                staffSnack(dialogContext, error.message, error: true);
              }
            },
            child: const Text('إنشاء الحساب'),
          ),
        ],
      ),
    );
    controllerEmail.dispose();
    controllerPassword.dispose();
    if (created == true) {
      staffSnack(context, 'تم إنشاء حساب الدخول للمريض');
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _name.isEmpty ? 'ملف المريض' : _name,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _loading ? null : _load,
            tooltip: 'تحديث',
            icon: const Icon(Icons.sync_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const StaffLoading(label: 'جارٍ تحميل ملف المريض…')
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                  children: [
                    if (_error.isNotEmpty) StaffErrorBanner(_error),
                    _header(),
                    const SizedBox(height: 14),
                    _infoPanel(),
                    const SizedBox(height: 14),
                    _planPanel(),
                    const SizedBox(height: 14),
                    _adaptivePanel(),
                    const SizedBox(height: 14),
                    _sessionsPanel(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _header() {
    final status = '${_patient['status'] ?? ''}';
    final level = staffLevelCode(_patient['level']);
    return Container(
      padding: const EdgeInsets.all(17),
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
                child: Icon(Icons.person_rounded, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${_patient['patientCode'] ?? ''} · ${_patient['condition'] ?? 'تأهيل معرفي'}',
                      style: const TextStyle(
                          color: Color(0xFFD2E7F5), fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              StaffBadge('مستوى ${staffLevelLabel(level)}',
                  color: const Color(0xFF8FE0DC), solid: true),
              StaffBadge(status.isEmpty ? 'مستقر' : status,
                  color: const Color(0xFFFFF0C7), solid: true),
              if (_patient['age'] != null)
                StaffBadge('${_patient['age']} سنة',
                    color: const Color(0xFFD2E7F5), solid: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoPanel() {
    final account = _patient['account'];
    final accountEmail =
        account is Map ? '${account['email'] ?? ''}' : '';
    return StaffPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StaffSectionTitle(
            'بيانات الملف',
            icon: Icons.badge_outlined,
            trailing: accountEmail.isEmpty
                ? TextButton(
                    onPressed: _createAccount,
                    child: const Text('إنشاء حساب دخول'),
                  )
                : const StaffBadge('حساب مرتبط', color: staffTeal),
          ),
          const SizedBox(height: 6),
          StaffInfoRow('الهاتف', '${_patient['phone'] ?? ''}',
              icon: Icons.phone_outlined),
          StaffInfoRow('التشخيص', '${_patient['diagnosis'] ?? ''}',
              icon: Icons.assignment_outlined),
          StaffInfoRow('الجانب المتأثر', '${_patient['affectedSide'] ?? ''}',
              icon: Icons.accessibility_new_rounded),
          StaffInfoRow('تاريخ الجلطة', '${_patient['strokeDate'] ?? ''}',
              icon: Icons.event_note_outlined),
          if (accountEmail.isNotEmpty)
            StaffInfoRow('بريد الدخول', accountEmail,
                icon: Icons.alternate_email_rounded),
          StaffInfoRow('نسبة الالتزام',
              '${_map(_patient['adherence'])['compliance'] ?? 0}%',
              icon: Icons.task_alt_rounded),
        ],
      ),
    );
  }

  Widget _planPanel() {
    final plan = _patient['plan'];
    final planMap = _map(plan);
    final exercises = _list(planMap['exercises']);
    final templateName = '${planMap['templateName'] ?? ''}';
    final difficulty = staffLevelCode(planMap['difficultyLevel']);
    final adaptive = planMap['adaptive'] != false;
    return StaffPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StaffSectionTitle(
            'الخطة العلاجية الحالية',
            icon: Icons.layers_outlined,
          ),
          const SizedBox(height: 8),
          if (plan == null)
            const StaffEmpty('لا توجد خطة نشطة لهذا المريض بعد.',
                icon: Icons.layers_clear_outlined)
          else ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3FAFA),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFCDE9E7)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    templateName.isEmpty
                        ? '${planMap['title'] ?? 'خطة التأهيل المعرفي'}'
                        : templateName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: staffNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 5,
                    children: [
                      StaffBadge('صعوبة ${staffLevelLabel(difficulty)}',
                          color: staffTeal),
                      StaffBadge(
                          '${planMap['durationWeeks'] ?? 8} أسابيع',
                          color: staffMuted),
                      StaffBadge(
                          '${planMap['sessionsPerWeek'] ?? 3} جلسات/أسبوع',
                          color: const Color(0xFF1769AA)),
                      StaffBadge(
                        adaptive ? 'تكيّف تلقائي' : 'مستوى ثابت',
                        color: adaptive ? const Color(0xFF1D7A4C) : staffMuted,
                        icon: adaptive
                            ? Icons.auto_awesome_rounded
                            : Icons.lock_outline_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'تمارين الخطة',
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: staffNavy),
            ),
            const SizedBox(height: 4),
            if (exercises.isEmpty)
              const Text('لا توجد تمارين مضافة.',
                  style: TextStyle(fontSize: 11.5, color: staffMuted))
            else
              ...exercises.map((raw) {
                final item = _map(raw);
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: staffLine),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.fitness_center_rounded,
                          size: 15, color: staffTeal),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          '${item['title'] ?? item['slug'] ?? ''}',
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: staffInk),
                        ),
                      ),
                      StaffBadge(
                        staffLevelLabel(staffLevelCode(item['level'])),
                        color: staffMuted,
                      ),
                    ],
                  ),
                );
              }),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          const Text(
            'تطبيق قالب جاهز',
            style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: staffNavy),
          ),
          const SizedBox(height: 7),
          if (_templates.isEmpty)
            const Text('لا توجد قوالب نشطة. أنشئ قالبًا من صفحة القوالب.',
                style: TextStyle(fontSize: 11.5, color: staffMuted))
          else
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedTemplate,
                    isExpanded: true,
                    decoration:
                        const InputDecoration(labelText: 'اختر القالب'),
                    items: _templates
                        .map((template) => DropdownMenuItem(
                              value: '${template['id']}',
                              child: Text(
                                '${template['name'] ?? ''}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ))
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _selectedTemplate = value),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _applyingTemplate ? null : _applyTemplate,
                  child: _applyingTemplate
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('تطبيق'),
                ),
              ],
            ),
          const SizedBox(height: 6),
          const Text(
            'عند تطبيق القالب تُستبدل تمارين الخطة النشطة ويُحدّث المستوى المستهدف.',
            style: TextStyle(fontSize: 10, color: staffMuted, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _adaptivePanel() {
    if (_adaptive.isEmpty) {
      return const SizedBox.shrink();
    }
    final domains = _list(_adaptive['domains']);
    final hasChange = _adaptive['changed'] == true ||
        domains.any((item) => _map(item)['action'] != 'keep');
    final overall = _adaptive['overallAverage'];
    return StaffPanel(
      color: const Color(0xFFF7FBFE),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StaffSectionTitle(
            'الصعوبة التكيفية',
            icon: Icons.auto_awesome_rounded,
            trailing: StaffBadge(
              _adaptive['hasPlan'] == true ? 'خطة نشطة' : 'بدون خطة',
              color: _adaptive['hasPlan'] == true ? staffTeal : staffMuted,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: staffLine),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _metric(
                    'متوسط النتائج',
                    overall == null ? '—' : '$overall%',
                    Icons.analytics_outlined,
                    staffTeal,
                  ),
                ),
                Expanded(
                  child: _metric(
                    'حجم العينة',
                    '${_adaptive['sampleSize'] ?? 0}',
                    Icons.science_outlined,
                    const Color(0xFF1769AA),
                  ),
                ),
                Expanded(
                  child: _metric(
                    'المستوى الحالي',
                    '${_adaptive['currentLevelLabel'] ?? ''}',
                    Icons.tune_rounded,
                    staffGold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${_adaptive['reason'] ?? ''}',
            style: const TextStyle(
                fontSize: 11.5, color: staffMuted, height: 1.7),
          ),
          const SizedBox(height: 8),
          ...domains.map((raw) {
            final item = _map(raw);
            final action = '${item['action'] ?? 'keep'}';
            final color = action == 'raise'
                ? const Color(0xFF1D7A4C)
                : action == 'lower'
                    ? const Color(0xFFB3261E)
                    : staffMuted;
            final icon = action == 'raise'
                ? Icons.trending_up_rounded
                : action == 'lower'
                    ? Icons.trending_down_rounded
                    : Icons.horizontal_rule_rounded;
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: staffLine),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${item['label'] ?? staffDomainLabel('${item['domain'] ?? ''}')}',
                      style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: staffInk),
                    ),
                  ),
                  Text(
                    item['average'] == null ? '—' : '${item['average']}%',
                    style: TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w800, color: color),
                  ),
                  const SizedBox(width: 7),
                  StaffBadge(
                    staffLevelLabel(staffLevelCode(item['suggestedLevel'])),
                    color: color,
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: hasChange && !_applyingAdaptive ? _applyAdaptive : null,
              icon: _applyingAdaptive
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.check_circle_outline_rounded, size: 17),
              label: Text(hasChange
                  ? 'تطبيق المستوى المقترح'
                  : 'الأداء مستقر — لا حاجة لتغيير المستوى'),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'الحد الأدنى 3 نتائج، رفع عند 85% أو أكثر وخفض عند أقل من 55%.',
            style: TextStyle(fontSize: 9.5, color: staffMuted),
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w800, color: color),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 9, color: staffMuted),
        ),
      ],
    );
  }

  Widget _sessionsPanel() {
    final sessions = _list(_patient['sessions']);
    final assessments = _list(_patient['assessments']);
    return StaffPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StaffSectionTitle(
            'آخر الجلسات والتقييمات',
            icon: Icons.history_rounded,
          ),
          const SizedBox(height: 8),
          if (sessions.isEmpty && assessments.isEmpty)
            const StaffEmpty('لا توجد جلسات أو تقييمات مسجلة.',
                icon: Icons.history_toggle_off_rounded)
          else ...[
            ...sessions.take(5).map((raw) {
              final item = _map(raw);
              final status = '${item['status'] ?? ''}';
              return _historyRow(
                icon: Icons.event_note_outlined,
                title: '${item['type'] ?? 'جلسة'}',
                subtitle: staffDateLabel(item['scheduledAt']),
                badge: status,
                color: staffStatusColor(status),
              );
            }),
            ...assessments.take(3).map((raw) {
              final item = _map(raw);
              final status = '${item['status'] ?? ''}';
              return _historyRow(
                icon: Icons.fact_check_outlined,
                title: 'تقييم ${item['type'] ?? ''}',
                subtitle:
                    '${staffDateLabel(item['assessedAt'])} · النتيجة ${item['score'] ?? '—'}',
                badge: status,
                color: staffStatusColor(status),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _historyRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required String badge,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Icon(icon, size: 17, color: staffTeal),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: staffInk),
                ),
                Text(subtitle,
                    style: const TextStyle(fontSize: 10, color: staffMuted)),
              ],
            ),
          ),
          if (badge.isNotEmpty) StaffBadge(badge, color: color),
        ],
      ),
    );
  }
}
