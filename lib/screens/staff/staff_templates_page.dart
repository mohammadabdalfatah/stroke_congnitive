import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import 'staff_common.dart';
import 'staff_template_editor_page.dart';

class StaffTemplatesPage extends StatefulWidget {
  const StaffTemplatesPage({super.key});

  @override
  State<StaffTemplatesPage> createState() => _StaffTemplatesPageState();
}

class _StaffTemplatesPageState extends State<StaffTemplatesPage> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _templates = [];
  List<Map<String, dynamic>> _library = [];
  List<Map<String, dynamic>> _patients = [];
  Map<String, dynamic> _stats = {};
  bool _loading = true;
  String _error = '';
  String _query = '';
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final results = await Future.wait<dynamic>([
        ApiClient.instance.get('/therapist/plan-templates',
            query: {'include_inactive': 'true'}),
        ApiClient.instance.get('/therapist/exercises'),
        ApiClient.instance.get('/therapist/patients'),
      ]);
      if (!mounted) return;
      setState(() {
        _templates = _items(results[0]);
        _stats = results[0] is Map
            ? Map<String, dynamic>.from(
                (results[0]['stats'] as Map?) ?? const {})
            : {};
        _library = _items(results[1]);
        _patients = _items(results[2]);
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

  List<Map<String, dynamic>> _items(dynamic value) {
    if (value is Map && value['items'] is List) {
      return (value['items'] as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    }
    return [];
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _templates;
    return _templates.where((template) {
      final domains = ((template['domains'] as List?) ?? const [])
          .map((domain) => staffDomainLabel('$domain'))
          .join(' ');
      final text =
          '${template['name'] ?? ''} ${template['description'] ?? ''} $domains'
              .toLowerCase();
      return text.contains(q);
    }).toList();
  }

  Future<void> _openEditor([Map<String, dynamic>? template]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => StaffTemplateEditorPage(
          template: template,
          library: _library,
        ),
      ),
    );
    if (saved == true) {
      await _load();
      if (mounted) {
        staffSnack(context,
            template == null ? 'تم إنشاء قالب الخطة' : 'تم تحديث قالب الخطة');
      }
    }
  }

  Future<void> _apply(Map<String, dynamic> template) async {
    if (_patients.isEmpty) {
      staffSnack(context, 'لا يوجد مرضى لتطبيق القالب عليهم.', error: true);
      return;
    }
    final patientId = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                    color: staffLine, borderRadius: BorderRadius.circular(4)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تطبيق «${template['name'] ?? ''}»',
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: staffNavy),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'اختر المريض الذي تريد تطبيق هذا القالب على خطته.',
                      style: TextStyle(fontSize: 11.5, color: staffMuted),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _patients.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final patient = _patients[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: staffTeal.withOpacity(0.12),
                        child: Text(
                          '${patient['name'] ?? '؟'}'.trim().isEmpty
                              ? '؟'
                              : '${patient['name']}'.trim()[0],
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, color: staffTeal),
                        ),
                      ),
                      title: Text(
                        '${patient['name'] ?? ''}',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${patient['patientCode'] ?? ''} · ${patient['condition'] ?? ''}',
                        style: const TextStyle(fontSize: 10.5),
                      ),
                      trailing: const Icon(Icons.chevron_left_rounded),
                      onTap: () => Navigator.pop(
                          sheetContext, (patient['id'] as num?)?.toInt()),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (patientId == null) return;
    setState(() => _applying = true);
    try {
      await ApiClient.instance.post(
          '/therapist/patients/$patientId/plan/apply-template/${template['id']}');
      if (!mounted) return;
      setState(() => _applying = false);
      staffSnack(context, 'تم تطبيق القالب على خطة المريض');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _applying = false;
        _error = error.message;
      });
    }
  }

  Future<void> _deactivate(Map<String, dynamic> template) async {
    final confirmed = await staffConfirm(
      context,
      title: 'تعطيل القالب',
      message:
          'سيتم تعطيل «${template['name'] ?? ''}» ولن يظهر للتطبيق على المرضى. هل تريد المتابعة؟',
      confirmLabel: 'تعطيل',
      danger: true,
    );
    if (!confirmed) return;
    try {
      await ApiClient.instance
          .delete('/therapist/plan-templates/${template['id']}');
      await _load();
      if (mounted) staffSnack(context, 'تم تعطيل القالب');
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'قوالب الخطط العلاجية',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: staffNavy,
                      ),
                    ),
                    Text(
                      'أنشئ قالبًا جاهزًا وطبّقه على أي مريض بضغطة واحدة.',
                      style: TextStyle(fontSize: 11, color: staffMuted),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () => _openEditor(),
                icon: const Icon(Icons.add_rounded, size: 19),
                label: const Text('قالب جديد'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 9,
            crossAxisSpacing: 9,
            childAspectRatio: 1.8,
            children: [
              StaffStatCard(
                label: 'قوالب نشطة',
                value: '${_stats['active'] ?? _templates.where((t) => t['isActive'] != false).length}',
                hint: 'جاهزة للتطبيق',
                icon: Icons.check_circle_outline_rounded,
              ),
              StaffStatCard(
                label: 'إجمالي القوالب',
                value: '${_templates.length}',
                hint: 'نشطة ومعطلة',
                icon: Icons.layers_outlined,
                color: const Color(0xFF1769AA),
              ),
              StaffStatCard(
                label: 'مجالات مغطاة',
                value: '${_stats['domains'] ?? '—'}',
                hint: 'مجالات معرفية',
                icon: Icons.category_outlined,
                color: staffGold,
              ),
              StaffStatCard(
                label: 'متوسط المدة',
                value: '${_stats['averageWeeks'] ?? '—'}',
                hint: 'أسبوعًا للقالب',
                icon: Icons.calendar_month_outlined,
                color: const Color(0xFF1D7A4C),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'ابحث باسم القالب أو المجال…',
              prefixIcon: const Icon(Icons.search_rounded, size: 21),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded, size: 19),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 12),
          if (_error.isNotEmpty) StaffErrorBanner(_error),
          if (_applying) const LinearProgressIndicator(minHeight: 2),
          if (_loading)
            const StaffLoading(label: 'جارٍ تحميل قوالب الخطط…')
          else if (filtered.isEmpty)
            StaffPanel(
              child: StaffEmpty(
                _query.isEmpty
                    ? 'لا توجد قوالب بعد. أنشئ أول قالب خطة.'
                    : 'لا توجد قوالب مطابقة للبحث.',
                icon: Icons.layers_outlined,
              ),
            )
          else
            ...filtered.map(_templateCard),
        ],
      ),
    );
  }

  Widget _templateCard(Map<String, dynamic> template) {
    final active = template['isActive'] != false;
    final domains = (template['domains'] as List?) ?? const [];
    final exercises = (template['exercises'] as List?) ?? const [];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: StaffPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: staffTeal.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.layers_rounded,
                      color: staffTeal, size: 20),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${template['name'] ?? ''}',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: staffNavy,
                        ),
                      ),
                      Text(
                        '${template['description'] ?? 'لا يوجد وصف لهذا القالب.'}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 10.5, color: staffMuted, height: 1.6),
                      ),
                    ],
                  ),
                ),
                StaffBadge(
                  active ? 'نشط' : 'معطل',
                  color: active ? const Color(0xFF1D7A4C) : staffMuted,
                ),
              ],
            ),
            const SizedBox(height: 9),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                StaffBadge(
                    'صعوبة ${template['difficultyLabel'] ?? staffLevelLabel(staffLevelCode(template['difficultyLevel']))}',
                    color: staffTeal),
                StaffBadge('${template['durationWeeks'] ?? 8} أسابيع',
                    color: staffMuted),
                StaffBadge('${template['sessionsPerWeek'] ?? 3} جلسات/أسبوع',
                    color: const Color(0xFF1769AA)),
                StaffBadge('${template['exerciseCount'] ?? exercises.length} تمارين',
                    color: staffGold),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 5,
              runSpacing: 4,
              children: domains
                  .map((domain) => StaffBadge(
                        staffDomainLabel('$domain'),
                        color: const Color(0xFF6B4FA0),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 8),
            ...exercises.take(3).map((raw) {
              final item = raw is Map ? Map<String, dynamic>.from(raw) : {};
              return Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(
                  children: [
                    const Icon(Icons.check_rounded,
                        size: 14, color: staffTeal),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '${item['title'] ?? item['slug'] ?? ''}',
                        style: const TextStyle(
                            fontSize: 10.5, color: staffInk),
                      ),
                    ),
                    Text(
                      '${item['levelLabel'] ?? staffLevelLabel(staffLevelCode(item['level']))}',
                      style: const TextStyle(fontSize: 9.5, color: staffMuted),
                    ),
                  ],
                ),
              );
            }),
            if (exercises.length > 3)
              Text('+ ${exercises.length - 3} تمارين أخرى',
                  style:
                      const TextStyle(fontSize: 9.5, color: staffMuted)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: active && !_applying
                        ? () => _apply(template)
                        : null,
                    icon: const Icon(Icons.send_rounded, size: 15),
                    label: const Text('تطبيق على مريض',
                        style: TextStyle(fontSize: 11.5)),
                  ),
                ),
                const SizedBox(width: 7),
                IconButton(
                  onPressed: () => _openEditor(template),
                  tooltip: 'تعديل',
                  icon: const Icon(Icons.edit_outlined, size: 19),
                ),
                if (active)
                  IconButton(
                    onPressed: () => _deactivate(template),
                    tooltip: 'تعطيل',
                    icon: const Icon(Icons.power_settings_new_rounded,
                        size: 19, color: Color(0xFFB3261E)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
