import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import 'staff_common.dart';

class StaffDashboardPage extends StatefulWidget {
  const StaffDashboardPage({super.key, required this.account});

  final AuthAccount account;

  @override
  State<StaffDashboardPage> createState() => _StaffDashboardPageState();
}

class _StaffDashboardPageState extends State<StaffDashboardPage> {
  bool _loading = true;
  String _error = '';
  Map<String, dynamic> _dashboard = {};
  Map<String, dynamic> _admin = {};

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
      final dashboard = await ApiClient.instance.get('/therapist/dashboard');
      Map<String, dynamic> admin = {};
      if (widget.account.isAdmin) {
        admin = _map(await ApiClient.instance.get('/admin/overview'));
      }
      if (!mounted) return;
      setState(() {
        _dashboard = _map(dashboard);
        _admin = admin;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'تعذر تحميل لوحة المتابعة.';
        _loading = false;
      });
    }
  }

  Map<String, dynamic> _map(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  List<dynamic> _list(dynamic value) => value is List ? value : const [];

  @override
  Widget build(BuildContext context) {
    if (_loading && _dashboard.isEmpty && _admin.isEmpty) {
      return const StaffLoading(label: 'جارٍ تحميل لوحة المتابعة…');
    }

    final stats = _map(_dashboard['stats']);
    final todaySessions = _list(_dashboard['todaySessions']);
    final upcoming = _list(_dashboard['upcomingAppointments']);
    final recommendations = _list(_dashboard['aiRecommendations']);

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          if (_error.isNotEmpty) StaffErrorBanner(_error),
          _hero(),
          const SizedBox(height: 16),
          if (widget.account.isAdmin) ...[
            _adminStats(),
            const SizedBox(height: 16),
            _statsGrid(stats),
          ] else
            _statsGrid(stats),
          const SizedBox(height: 18),
          StaffPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StaffSectionTitle(
                  'جلسات اليوم',
                  icon: Icons.today_rounded,
                  trailing: StaffBadge('${todaySessions.length} جلسة'),
                ),
                const SizedBox(height: 8),
                if (todaySessions.isEmpty)
                  const StaffEmpty('لا توجد جلسات مجدولة اليوم.',
                      icon: Icons.event_available_outlined)
                else
                  ...todaySessions.map((raw) {
                    final item = _map(raw);
                    final status = '${item['status'] ?? ''}';
                    final color = staffStatusColor(status);
                    return _sessionRow(
                      title: '${item['patient'] ?? '—'}',
                      subtitle:
                          '${item['type'] ?? ''} · ${item['time'] ?? ''} · ${item['duration'] ?? 30} دقيقة',
                      badge: status.isEmpty ? 'مجدولة' : status,
                      color: color,
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: 16),
          StaffPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StaffSectionTitle(
                  'المواعيد القادمة',
                  icon: Icons.upcoming_rounded,
                ),
                const SizedBox(height: 8),
                if (upcoming.isEmpty)
                  const StaffEmpty('لا توجد مواعيد قادمة.',
                      icon: Icons.event_busy_outlined)
                else
                  ...upcoming.map((raw) {
                    final item = _map(raw);
                    return _sessionRow(
                      title: '${item['patient'] ?? '—'}',
                      subtitle:
                          '${item['date'] ?? ''} · ${item['time'] ?? ''} · ${item['type'] ?? ''}',
                      badge: '${item['duration'] ?? 30} د',
                      color: staffTeal,
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: 16),
          StaffPanel(
            color: const Color(0xFFFFFBF2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StaffSectionTitle(
                  'توصيات المتابعة',
                  icon: Icons.auto_awesome_rounded,
                ),
                const SizedBox(height: 8),
                if (recommendations.isEmpty)
                  const StaffEmpty('لا توجد حالات تحتاج مراجعة عاجلة.',
                      icon: Icons.verified_outlined)
                else
                  ...recommendations.map((raw) {
                    final item = _map(raw);
                    final high = item['priority'] == 'high';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: high
                                ? const Color(0xFFF0C9C5)
                                : const Color(0xFFEFE0C2)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            high
                                ? Icons.priority_high_rounded
                                : Icons.info_outline_rounded,
                            size: 18,
                            color: high
                                ? const Color(0xFFB3261E)
                                : staffGold,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${item['patient'] ?? '—'}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: staffNavy,
                                  ),
                                ),
                                Text(
                                  '${item['reason'] ?? ''}',
                                  style: const TextStyle(
                                      fontSize: 11, color: staffMuted),
                                ),
                              ],
                            ),
                          ),
                          StaffBadge(
                            high ? 'أولوية عالية' : 'متابعة',
                            color: high
                                ? const Color(0xFFB3261E)
                                : staffGold,
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero() {
    final now = DateTime.now();
    String dateLabel;
    try {
      dateLabel = intl.DateFormat('EEEE، d MMMM yyyy', 'ar').format(now);
    } catch (_) {
      dateLabel = '${now.year}/${now.month}/${now.day}';
    }
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F3157), Color(0xFF123A67), Color(0xFF155E75)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: staffNavy.withOpacity(0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 23,
                backgroundColor: Colors.white24,
                child: Icon(Icons.health_and_safety_rounded,
                    color: Colors.white, size: 25),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.account.name.isEmpty
                          ? widget.account.email
                          : widget.account.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${widget.account.roleLabel} · ${widget.account.email}',
                      style: const TextStyle(
                          color: Color(0xFFB9D2E8), fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              StaffBadge(
                'متصّل بالخادم',
                color: const Color(0xFF8FE0DC),
                icon: Icons.cloud_done_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'كل ما يخص المتابعة العلاجية في مكان واحد.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$dateLabel · البيانات مشتركة مع موقع الويب مباشرة.',
            style: const TextStyle(
                color: Color(0xFFC3D8EA), fontSize: 10.5, height: 1.7),
          ),
        ],
      ),
    );
  }

  Widget _adminStats() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 9,
      crossAxisSpacing: 9,
      childAspectRatio: 1.75,
      children: [
        StaffStatCard(
          label: 'الأطباء',
          value: staffNumber(_admin['doctors'], '0'),
          hint: '${_admin['activeDoctors'] ?? 0} نشط',
          icon: Icons.medical_services_outlined,
        ),
        StaffStatCard(
          label: 'المرضى',
          value: staffNumber(_admin['patients'], '0'),
          hint: '${_admin['patientAccounts'] ?? 0} حساب دخول',
          icon: Icons.people_outline_rounded,
          color: staffGold,
        ),
        StaffStatCard(
          label: 'طلبات الاستعادة',
          value: staffNumber(_admin['pendingRequests'], '0'),
          hint: 'بانتظار المعالجة',
          icon: Icons.lock_reset_rounded,
          color: const Color(0xFFB3261E),
        ),
        StaffStatCard(
          label: 'جلسات اليوم',
          value: staffNumber(_map(_dashboard['stats'])['todaySessions'], '0'),
          hint: 'من جدول المتابعة',
          icon: Icons.event_available_rounded,
          color: const Color(0xFF1769AA),
        ),
      ],
    );
  }

  Widget _statsGrid(Map<String, dynamic> stats) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 9,
      crossAxisSpacing: 9,
      childAspectRatio: 1.75,
      children: [
        StaffStatCard(
          label: 'إجمالي المرضى',
          value: staffNumber(stats['totalPatients'], '0'),
          hint: 'ملفات متابعة',
          icon: Icons.groups_2_outlined,
        ),
        StaffStatCard(
          label: 'جلسات اليوم',
          value: staffNumber(stats['todaySessions'], '0'),
          hint: 'في جدول اليوم',
          icon: Icons.event_available_rounded,
          color: const Color(0xFF1769AA),
        ),
        StaffStatCard(
          label: 'بحاجة مراجعة',
          value: staffNumber(stats['needsReview'], '0'),
          hint: 'حالات للمتابعة',
          icon: Icons.rate_review_outlined,
          color: staffGold,
        ),
        StaffStatCard(
          label: 'متوسط التحسن',
          value: '${staffNumber(stats['averageImprovement'], '0')}%',
          hint: 'خلال 30 يومًا',
          icon: Icons.trending_up_rounded,
          color: const Color(0xFF1D7A4C),
        ),
      ],
    );
  }

  Widget _sessionRow({
    required String title,
    required String subtitle,
    required String badge,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFFBFDFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: staffLine),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 34,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: staffInk,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 10.5, color: staffMuted),
                ),
              ],
            ),
          ),
          StaffBadge(badge, color: color),
        ],
      ),
    );
  }
}
