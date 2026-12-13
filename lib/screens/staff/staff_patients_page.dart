import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import 'staff_common.dart';
import 'staff_patient_detail_page.dart';

class StaffPatientsPage extends StatefulWidget {
  const StaffPatientsPage({super.key, required this.isAdmin});

  final bool isAdmin;

  @override
  State<StaffPatientsPage> createState() => _StaffPatientsPageState();
}

class _StaffPatientsPageState extends State<StaffPatientsPage> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String _error = '';
  String _query = '';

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
      final data = await ApiClient.instance.get('/therapist/patients');
      final raw = data is Map && data['items'] is List ? data['items'] as List : const [];
      if (!mounted) return;
      setState(() {
        _items = raw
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

  List<Map<String, dynamic>> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _items;
    return _items.where((item) {
      final text =
          '${item['name'] ?? ''} ${item['patientCode'] ?? ''} ${item['condition'] ?? ''} ${item['status'] ?? ''}'
              .toLowerCase();
      return text.contains(q);
    }).toList();
  }

  Future<void> _openCreate() async {
    final created = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _CreatePatientDialog(),
    );
    if (created == true) {
      await _load();
      if (mounted) staffSnack(context, 'تم إنشاء ملف المريض بنجاح');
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ملفات المرضى',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: staffNavy,
                      ),
                    ),
                    Text(
                      '${_items.length} ملف متابعة · بيانات مشتركة مع الويب',
                      style: const TextStyle(fontSize: 11, color: staffMuted),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
                label: const Text('مريض جديد'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'ابحث بالاسم أو رمز المريض أو الحالة…',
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
          if (_loading)
            const StaffLoading(label: 'جارٍ تحميل المرضى…')
          else if (filtered.isEmpty)
            StaffPanel(
              child: StaffEmpty(
                _query.isEmpty
                    ? 'لا توجد ملفات مرضى بعد.'
                    : 'لا توجد نتائج مطابقة للبحث.',
                icon: Icons.people_outline_rounded,
              ),
            )
          else
            ...filtered.map(_patientCard),
        ],
      ),
    );
  }

  Widget _patientCard(Map<String, dynamic> item) {
    final name = '${item['name'] ?? '—'}';
    final code = '${item['patientCode'] ?? ''}';
    final status = '${item['status'] ?? ''}';
    final level = staffLevelCode(item['level'] ?? item['currentLevel']);
    final account = item['account'];
    final hasAccount = account is Map && account['email'] != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            final id = (item['id'] as num?)?.toInt();
            if (id == null) return;
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => StaffPatientDetailPage(
                  patientId: id,
                  initialName: name,
                ),
              ),
            );
            if (mounted) _load();
          },
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: staffLine),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: staffTeal.withOpacity(0.12),
                  child: Text(
                    name.trim().isEmpty ? '؟' : name.trim()[0],
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: staffTeal,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: staffInk,
                              ),
                            ),
                          ),
                          if (hasAccount) ...[
                            const SizedBox(width: 5),
                            const Icon(Icons.verified_user_outlined,
                                size: 14, color: staffTeal),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$code · ${item['condition'] ?? 'تأهيل معرفي'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 10.5, color: staffMuted),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children: [
                          StaffBadge('مستوى ${staffLevelLabel(level)}',
                              color: staffTeal),
                          StaffBadge(status.isEmpty ? 'مستقر' : status,
                              color: staffStatusColor(status)),
                          if (item['age'] != null)
                            StaffBadge('${item['age']} سنة',
                                color: staffMuted),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left_rounded, color: staffMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CreatePatientDialog extends StatefulWidget {
  const _CreatePatientDialog();

  @override
  State<_CreatePatientDialog> createState() => _CreatePatientDialogState();
}

class _CreatePatientDialogState extends State<_CreatePatientDialog> {
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _phone = TextEditingController();
  final _condition = TextEditingController(text: 'تأهيل معرفي');
  int _level = 2;
  bool _saving = false;
  String _error = '';

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _phone.dispose();
    _condition.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().length < 2) {
      setState(() => _error = 'اكتب اسم المريض (حرفان على الأقل).');
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      await ApiClient.instance.post('/therapist/patients', body: {
        'name': _name.text.trim(),
        'age': int.tryParse(_age.text.trim()),
        'phone': _phone.text.trim(),
        'condition': _condition.text.trim().isEmpty
            ? 'تأهيل معرفي'
            : _condition.text.trim(),
        'diagnosis': 'احتياج لبرنامج تأهيل معرفي',
        'level': staffLevelLabel(_level),
        'status': 'مستقر',
        'assignedDomains': staffDomainLabels.keys.toList(),
      });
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
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('ملف مريض جديد',
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: staffNavy)),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_error.isNotEmpty) StaffErrorBanner(_error),
              TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'الاسم الكامل'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _age,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'العمر'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'الهاتف'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _condition,
                decoration: const InputDecoration(labelText: 'الحالة'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                value: _level,
                decoration: const InputDecoration(labelText: 'المستوى'),
                items: staffLevelLabels.entries
                    .map((entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ))
                    .toList(),
                onChanged: (value) => setState(() => _level = value ?? 2),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : const Text('إنشاء الملف'),
        ),
      ],
    );
  }
}
