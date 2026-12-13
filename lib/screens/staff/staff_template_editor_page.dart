import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import 'staff_common.dart';

class StaffTemplateEditorPage extends StatefulWidget {
  const StaffTemplateEditorPage({
    super.key,
    required this.library,
    this.template,
  });

  final List<Map<String, dynamic>> library;
  final Map<String, dynamic>? template;

  @override
  State<StaffTemplateEditorPage> createState() =>
      _StaffTemplateEditorPageState();
}

class _StaffTemplateEditorPageState extends State<StaffTemplateEditorPage> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _duration = TextEditingController(text: '8');
  final _sessions = TextEditingController(text: '3');

  int _difficulty = 2;
  String _targetLevel = 'متوسط';
  bool _isActive = true;
  final Set<String> _domains = {};
  final Map<String, int> _exercises = {};
  bool _saving = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    final template = widget.template;
    if (template != null) {
      _name.text = '${template['name'] ?? ''}';
      _description.text = '${template['description'] ?? ''}';
      _duration.text = '${template['durationWeeks'] ?? 8}';
      _sessions.text = '${template['sessionsPerWeek'] ?? 3}';
      _difficulty = staffLevelCode(template['difficultyLevel']);
      _targetLevel = '${template['targetLevel'] ?? staffLevelLabel(_difficulty)}';
      _isActive = template['isActive'] != false;
      for (final domain in (template['domains'] as List?) ?? const []) {
        _domains.add('$domain');
      }
      for (final raw in (template['exercises'] as List?) ?? const []) {
        if (raw is Map) {
          final slug = '${raw['slug'] ?? ''}';
          if (slug.isNotEmpty) {
            _exercises[slug] = staffLevelCode(raw['level'], _difficulty);
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _duration.dispose();
    _sessions.dispose();
    super.dispose();
  }

  Map<String, List<Map<String, dynamic>>> get _grouped {
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final item in widget.library) {
      final domain = '${item['domain'] ?? ''}';
      groups.putIfAbsent(domain, () => []).add(item);
    }
    return groups;
  }

  void _toggleExercise(Map<String, dynamic> exercise) {
    final slug = '${exercise['slug'] ?? ''}';
    if (slug.isEmpty) return;
    setState(() {
      if (_exercises.containsKey(slug)) {
        _exercises.remove(slug);
      } else {
        _exercises[slug] = _difficulty;
        final domain = '${exercise['domain'] ?? ''}';
        if (domain.isNotEmpty) _domains.add(domain);
      }
    });
  }

  Future<void> _save() async {
    if (_name.text.trim().length < 2) {
      setState(() => _error = 'اكتب اسم القالب (حرفان على الأقل).');
      return;
    }
    if (_domains.isEmpty) {
      setState(() => _error = 'اختر مجالًا معرفيًا واحدًا على الأقل.');
      return;
    }
    if (_exercises.isEmpty) {
      setState(() => _error = 'اختر تمرينًا واحدًا على الأقل.');
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    final payload = {
      'name': _name.text.trim(),
      'description': _description.text.trim(),
      'targetLevel': _targetLevel,
      'difficultyLevel': _difficulty,
      'durationWeeks': int.tryParse(_duration.text.trim()) ?? 8,
      'sessionsPerWeek': int.tryParse(_sessions.text.trim()) ?? 3,
      'domains': _domains.toList(),
      'exercises': _exercises.entries
          .map((entry) => {'slug': entry.key, 'level': entry.value})
          .toList(),
      'isActive': _isActive,
    };
    try {
      final id = widget.template == null
          ? null
          : (widget.template!['id'] as num?)?.toInt();
      if (id == null) {
        await ApiClient.instance.post('/therapist/plan-templates', body: payload);
      } else {
        await ApiClient.instance
            .put('/therapist/plan-templates/$id', body: payload);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.template != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          editing ? 'تعديل قالب الخطة' : 'قالب خطة جديد',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined, size: 19),
            label: Text(_saving ? 'جارٍ الحفظ…' : 'حفظ'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
          children: [
            if (_error.isNotEmpty) StaffErrorBanner(_error),
            StaffPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const StaffSectionTitle(
                    'بيانات القالب',
                    icon: Icons.description_outlined,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'اسم القالب',
                      hintText: 'مثال: خطة تأهيل الذاكرة الأساسية',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _description,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'وصف القالب',
                      hintText: 'لمن يصلح هذا القالب وما هدفه؟',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _difficulty,
                          decoration:
                              const InputDecoration(labelText: 'درجة الصعوبة'),
                          items: staffLevelLabels.entries
                              .map((entry) => DropdownMenuItem(
                                    value: entry.key,
                                    child: Text(entry.value),
                                  ))
                              .toList(),
                          onChanged: (value) => setState(() {
                            _difficulty = value ?? 2;
                            _targetLevel = staffLevelLabel(_difficulty);
                          }),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: staffLevelLabels.containsValue(_targetLevel)
                              ? _targetLevel
                              : staffLevelLabel(_difficulty),
                          decoration:
                              const InputDecoration(labelText: 'المستوى المستهدف'),
                          items: staffLevelLabels.values
                              .map((label) => DropdownMenuItem(
                                    value: label,
                                    child: Text(label),
                                  ))
                              .toList(),
                          onChanged: (value) => setState(
                              () => _targetLevel = value ?? 'متوسط'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _duration,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'المدة (أسابيع)'),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: TextField(
                          controller: _sessions,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'جلسات أسبوعيًا'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: staffTeal,
                    value: _isActive,
                    onChanged: (value) => setState(() => _isActive = value),
                    title: const Text(
                      'قالب نشط ومتاح للتطبيق',
                      style: TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            StaffPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StaffSectionTitle(
                    'المجالات المعرفية',
                    icon: Icons.category_outlined,
                    trailing: StaffBadge('${_domains.length} مختار'),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: staffDomainLabels.entries.map((entry) {
                      final selected = _domains.contains(entry.key);
                      return FilterChip(
                        selected: selected,
                        showCheckmark: true,
                        selectedColor: const Color(0xFFDDF4F1),
                        checkmarkColor: staffTeal,
                        label: Text(entry.value),
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: selected ? staffTeal : staffMuted,
                        ),
                        onSelected: (value) => setState(() {
                          if (value) {
                            _domains.add(entry.key);
                          } else {
                            _domains.remove(entry.key);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            StaffPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StaffSectionTitle(
                    'تمارين القالب',
                    icon: Icons.fitness_center_rounded,
                    trailing: StaffBadge('${_exercises.length} مختار'),
                  ),
                  const SizedBox(height: 4),
                  ..._grouped.entries.map((group) {
                    final domain = group.key;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Text(
                          staffDomainLabel(domain),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: staffNavy,
                          ),
                        ),
                        ...group.value.map((exercise) {
                          final slug = '${exercise['slug'] ?? ''}';
                          final selected = _exercises.containsKey(slug);
                          return Container(
                            margin: const EdgeInsets.only(top: 6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFFF2FBF9)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color:
                                    selected ? const Color(0xFFBEE6E1) : staffLine,
                              ),
                            ),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: selected,
                                  activeColor: staffTeal,
                                  onChanged: (_) => _toggleExercise(exercise),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${exercise['title'] ?? slug}',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: staffInk,
                                        ),
                                      ),
                                      Text(
                                        '${exercise['durationMinutes'] ?? 5} دقائق',
                                        style: const TextStyle(
                                            fontSize: 9.5, color: staffMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                if (selected)
                                  DropdownButton<int>(
                                    value: _exercises[slug] ?? _difficulty,
                                    isDense: true,
                                    underline: const SizedBox.shrink(),
                                    style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: staffTeal),
                                    items: staffLevelLabels.entries
                                        .map((entry) => DropdownMenuItem(
                                              value: entry.key,
                                              child: Text(entry.value,
                                                  style: const TextStyle(
                                                      fontSize: 11)),
                                            ))
                                        .toList(),
                                    onChanged: (value) => setState(() {
                                      _exercises[slug] = value ?? _difficulty;
                                    }),
                                  ),
                              ],
                            ),
                          );
                        }),
                      ],
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save_rounded, size: 19),
                label: Text(editing ? 'حفظ التعديلات' : 'إنشاء القالب'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
