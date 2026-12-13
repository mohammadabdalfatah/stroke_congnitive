import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import 'staff_common.dart';

class StaffAuditPage extends StatefulWidget {
  const StaffAuditPage({super.key});

  @override
  State<StaffAuditPage> createState() => _StaffAuditPageState();
}

class _StaffAuditPageState extends State<StaffAuditPage> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _items = [];
  Map<String, dynamic> _stats = {};
  bool _loading = true;
  String _error = '';
  String _role = '';
  String _method = '';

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
      final data = await ApiClient.instance.get('/admin/audit', query: {
        'limit': '300',
        'q': _searchController.text.trim(),
        'role': _role,
        'method': _method,
      });
      if (!mounted) return;
      setState(() {
        _items = (data is Map && data['items'] is List)
            ? (data['items'] as List)
                .map((item) => Map<String, dynamic>.from(item as Map))
                .toList()
            : [];
        _stats = data is Map
            ? Map<String, dynamic>.from((data['stats'] as Map?) ?? const {})
            : {};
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

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _role = '';
      _method = '';
    });
    _load();
  }

  bool get _hasFilters =>
      _searchController.text.trim().isNotEmpty ||
      _role.isNotEmpty ||
      _method.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'سجل التدقيق',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: staffNavy,
                      ),
                    ),
                    Text(
                      'تتبّع العمليات الحساسة على المنصة تلقائيًا.',
                      style: TextStyle(fontSize: 11, color: staffMuted),
                    ),
                  ],
                ),
              ),
              StaffBadge(
                'تسجيل تلقائي',
                color: staffTeal,
                icon: Icons.shield_outlined,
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
                label: 'إجمالي السجلات',
                value: '${_stats['total'] ?? 0}',
                hint: 'كل العمليات المسجلة',
                icon: Icons.receipt_long_outlined,
              ),
              StaffStatCard(
                label: 'عمليات اليوم',
                value: '${_stats['today'] ?? 0}',
                hint: 'منذ بداية اليوم',
                icon: Icons.today_rounded,
                color: const Color(0xFF1769AA),
              ),
              StaffStatCard(
                label: 'حسابات نشطة',
                value: '${_stats['uniqueAccounts'] ?? 0}',
                hint: 'ظهرت في السجل',
                icon: Icons.manage_accounts_outlined,
                color: staffGold,
              ),
              StaffStatCard(
                label: 'محاولات فاشلة',
                value: '${_stats['failed'] ?? 0}',
                hint: 'استجابات 4xx و5xx',
                icon: Icons.warning_amber_rounded,
                color: const Color(0xFFB3261E),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _load(),
            decoration: InputDecoration(
              hintText: 'ابحث في الإجراء أو الحساب أو المسار…',
              prefixIcon: const Icon(Icons.search_rounded, size: 21),
              suffixIcon: IconButton(
                tooltip: 'بحث',
                icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                onPressed: _load,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _role,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'الدور',
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 11, vertical: 12),
                  ),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('كل الأدوار')),
                    ...staffRoleLabels.entries.map((entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        )),
                  ],
                  onChanged: (value) {
                    setState(() => _role = value ?? '');
                    _load();
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _method,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'نوع الطلب',
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 11, vertical: 12),
                  ),
                  items: const [
                    DropdownMenuItem(value: '', child: Text('كل الطلبات')),
                    DropdownMenuItem(value: 'POST', child: Text('POST')),
                    DropdownMenuItem(value: 'PUT', child: Text('PUT')),
                    DropdownMenuItem(value: 'PATCH', child: Text('PATCH')),
                    DropdownMenuItem(value: 'DELETE', child: Text('DELETE')),
                  ],
                  onChanged: (value) {
                    setState(() => _method = value ?? '');
                    _load();
                  },
                ),
              ),
            ],
          ),
          if (_hasFilters)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _clearFilters,
                icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                label: const Text('مسح الفلاتر'),
              ),
            ),
          const SizedBox(height: 4),
          if (_error.isNotEmpty) StaffErrorBanner(_error),
          if (_loading)
            const StaffLoading(label: 'جارٍ تحميل سجل التدقيق…')
          else if (_items.isEmpty)
            StaffPanel(
              child: StaffEmpty(
                _hasFilters
                    ? 'لا توجد سجلات مطابقة للفلاتر.'
                    : 'لا توجد عمليات مسجلة بعد.',
                icon: Icons.receipt_long_outlined,
              ),
            )
          else
            ..._items.map(_auditCard),
        ],
      ),
    );
  }

  String _initial(String value) {
    final text = value.trim();
    return text.isEmpty ? '؟' : text.substring(0, 1);
  }

  Widget _auditCard(Map<String, dynamic> item) {
    final role = '${item['accountRole'] ?? 'guest'}';
    final statusCode = (item['statusCode'] as num?)?.toInt() ?? 0;
    final success = statusCode < 400;
    final method = '${item['method'] ?? ''}';
    final color = success ? const Color(0xFF1D7A4C) : const Color(0xFFB3261E);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: StaffPanel(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: staffTeal.withOpacity(0.12),
                  child: Text(
                    _initial('${item['accountName'] ?? staffRoleLabels[role] ?? '؟'}'),
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: staffTeal),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item['action'] ?? '—'}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: staffInk,
                        ),
                      ),
                      Text(
                        '${item['accountName'] ?? staffRoleLabels[role] ?? 'غير معروف'} · ${staffRoleLabels[role] ?? role}',
                        style: const TextStyle(
                            fontSize: 10, color: staffMuted),
                      ),
                    ],
                  ),
                ),
                StaffBadge(
                  '$statusCode',
                  color: color,
                  icon: success
                      ? Icons.check_circle_outline_rounded
                      : Icons.warning_amber_rounded,
                ),
              ],
            ),
            if ('${item['detail'] ?? ''}'.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  '${item['detail']}',
                  style: const TextStyle(fontSize: 10.5, color: staffMuted),
                ),
              ),
            const SizedBox(height: 6),
            Row(
              children: [
                StaffBadge(method, color: staffTeal),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${item['path'] ?? ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: staffMuted,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                Text(
                  staffDateLabel(item['createdAt']),
                  style: const TextStyle(fontSize: 9, color: staffMuted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
