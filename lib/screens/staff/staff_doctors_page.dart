import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import 'staff_common.dart';

class StaffDoctorsPage extends StatefulWidget {
  const StaffDoctorsPage({super.key});

  @override
  State<StaffDoctorsPage> createState() => _StaffDoctorsPageState();
}

class _StaffDoctorsPageState extends State<StaffDoctorsPage> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String _error = '';
  final Set<int> _busy = {};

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
      final data = await ApiClient.instance.get('/admin/doctors');
      if (!mounted) return;
      setState(() {
        _items = (data is Map && data['items'] is List)
            ? (data['items'] as List)
                .map((item) => Map<String, dynamic>.from(item as Map))
                .toList()
            : [];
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

  Future<void> _patch(Map<String, dynamic> doctor, Map<String, dynamic> body) async {
    final id = (doctor['id'] as num?)?.toInt();
    if (id == null) return;
    setState(() => _busy.add(id));
    try {
      final updated = await ApiClient.instance
          .patch('/admin/doctors/$id', body: body);
      if (!mounted) return;
      setState(() {
        _busy.remove(id);
        if (updated is Map) {
          final index = _items.indexWhere((item) => item['id'] == id);
          if (index >= 0) {
            _items[index] = {..._items[index], ...Map<String, dynamic>.from(updated)};
          }
        }
      });
      staffSnack(context,
          body.containsKey('otpEnabled')
              ? (body['otpEnabled'] == true
                  ? 'تم تفعيل التحقق بخطوتين'
                  : 'تم إيقاف التحقق بخطوتين')
              : 'تم تحديث حساب الطبيب');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy.remove(id);
        _error = error.message;
      });
    }
  }

  Future<void> _addDoctor() async {
    final name = TextEditingController();
    final email = TextEditingController();
    final password = TextEditingController();
    final phone = TextEditingController();
    var otpEnabled = false;
    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('إضافة طبيب جديد',
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold, color: staffNavy)),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'اسم الطبيب'),
                  ),
                  const SizedBox(height: 9),
                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration:
                        const InputDecoration(labelText: 'البريد الإلكتروني'),
                  ),
                  const SizedBox(height: 9),
                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'كلمة المرور'),
                  ),
                  const SizedBox(height: 9),
                  TextField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'الهاتف (اختياري)'),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: staffTeal,
                    value: otpEnabled,
                    onChanged: (value) =>
                        setDialogState(() => otpEnabled = value),
                    title: const Text(
                      'تفعيل التحقق بخطوتين (OTP)',
                      style: TextStyle(fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () async {
                if (name.text.trim().length < 2 ||
                    !email.text.contains('@') ||
                    password.text.length < 6) {
                  staffSnack(dialogContext,
                      'أدخل اسمًا وبريدًا صحيحًا وكلمة مرور من 6 أحرف على الأقل.',
                      error: true);
                  return;
                }
                try {
                  await ApiClient.instance.post('/admin/doctors', body: {
                    'name': name.text.trim(),
                    'email': email.text.trim(),
                    'password': password.text,
                    'phone': phone.text.trim(),
                    'otpEnabled': otpEnabled,
                  });
                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext, true);
                  }
                } on ApiException catch (error) {
                  staffSnack(dialogContext, error.message, error: true);
                }
              },
              child: const Text('إضافة الطبيب'),
            ),
          ],
        ),
      ),
    );
    name.dispose();
    email.dispose();
    password.dispose();
    phone.dispose();
    if (created == true) {
      await _load();
      if (mounted) staffSnack(context, 'تم إضافة الطبيب بنجاح');
    }
  }

  Future<void> _resetPassword(Map<String, dynamic> doctor) async {
    final password = TextEditingController();
    final done = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('تعيين كلمة مرور — ${doctor['name'] ?? ''}',
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold, color: staffNavy)),
        content: TextField(
          controller: password,
          obscureText: true,
          decoration: const InputDecoration(
              labelText: 'كلمة المرور الجديدة (6 أحرف على الأقل)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () async {
              if (password.text.length < 6) {
                staffSnack(dialogContext, 'كلمة المرور قصيرة جدًا.',
                    error: true);
                return;
              }
              try {
                await ApiClient.instance.post(
                  '/admin/doctors/${doctor['id']}/reset-password',
                  body: {'password': password.text},
                );
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext, true);
                }
              } on ApiException catch (error) {
                staffSnack(dialogContext, error.message, error: true);
              }
            },
            child: const Text('حفظ كلمة المرور'),
          ),
        ],
      ),
    );
    password.dispose();
    if (done == true && mounted) {
      staffSnack(context, 'تم تعيين كلمة المرور الجديدة');
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      'إدارة الأطباء',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: staffNavy,
                      ),
                    ),
                    Text(
                      '${_items.length} حساب طبيب · تحكم في OTP والتفعيل',
                      style:
                          const TextStyle(fontSize: 11, color: staffMuted),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _addDoctor,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('طبيب جديد'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_error.isNotEmpty) StaffErrorBanner(_error),
          if (_loading)
            const StaffLoading(label: 'جارٍ تحميل حسابات الأطباء…')
          else if (_items.isEmpty)
            const StaffPanel(
              child: StaffEmpty('لا توجد حسابات أطباء بعد.',
                  icon: Icons.medical_services_outlined),
            )
          else
            ..._items.map(_doctorCard),
        ],
      ),
    );
  }

  Widget _doctorCard(Map<String, dynamic> doctor) {
    final id = (doctor['id'] as num?)?.toInt();
    final active = doctor['isActive'] != false;
    final otp = doctor['otpEnabled'] == true;
    final busy = id != null && _busy.contains(id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: StaffPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 21,
                  backgroundColor: active
                      ? staffTeal.withOpacity(0.12)
                      : staffMuted.withOpacity(0.12),
                  child: Icon(
                    Icons.medical_services_rounded,
                    size: 21,
                    color: active ? staffTeal : staffMuted,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${doctor['name'] ?? ''}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: staffInk,
                        ),
                      ),
                      Text(
                        '${doctor['email'] ?? ''}${'${doctor['phone'] ?? ''}'.isEmpty ? '' : ' · ${doctor['phone']}'}',
                        style: const TextStyle(
                            fontSize: 10.5, color: staffMuted),
                      ),
                    ],
                  ),
                ),
                StaffBadge(
                  active ? 'نشط' : 'موقوف',
                  color: active ? const Color(0xFF1D7A4C) : staffMuted,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: otp ? const Color(0xFFF1FAF5) : const Color(0xFFFAFBFD),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: otp ? const Color(0xFFCDE9D9) : staffLine),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 17,
                    color: otp ? const Color(0xFF1D7A4C) : staffMuted,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'التحقق بخطوتين (OTP)',
                          style: TextStyle(
                              fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          otp
                              ? 'مفعّل — يُطلب رمز عند الدخول'
                              : 'غير مفعّل — الدخول بكلمة المرور فقط',
                          style: const TextStyle(
                              fontSize: 9.5, color: staffMuted),
                        ),
                      ],
                    ),
                  ),
                  if (busy)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Switch(
                      value: otp,
                      activeColor: staffTeal,
                      onChanged: (value) =>
                          _patch(doctor, {'otpEnabled': value}),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                TextButton.icon(
                  onPressed: busy
                      ? null
                      : () => _patch(doctor, {'isActive': !active}),
                  icon: Icon(
                    active
                        ? Icons.pause_circle_outline_rounded
                        : Icons.play_circle_outline_rounded,
                    size: 17,
                  ),
                  label: Text(active ? 'إيقاف الحساب' : 'تفعيل الحساب',
                      style: const TextStyle(fontSize: 11.5)),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: busy ? null : () => _resetPassword(doctor),
                  icon: const Icon(Icons.lock_reset_rounded, size: 17),
                  label: const Text('إعادة تعيين كلمة المرور',
                      style: TextStyle(fontSize: 11.5)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
