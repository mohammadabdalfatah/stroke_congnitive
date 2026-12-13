import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import '../../services/auth_service.dart';
import '../splash/welcome_page.dart';
import 'staff_audit_page.dart';
import 'staff_common.dart';
import 'staff_dashboard_page.dart';
import 'staff_doctors_page.dart';
import 'staff_patients_page.dart';
import 'staff_templates_page.dart';

class StaffShell extends StatefulWidget {
  const StaffShell({super.key, required this.account});

  final AuthAccount account;

  @override
  State<StaffShell> createState() => _StaffShellState();
}

class _StaffShellState extends State<StaffShell> {
  int _index = 0;
  late final List<Widget> _pages;
  late final List<NavigationDestination> _destinations;

  @override
  void initState() {
    super.initState();
    final admin = widget.account.isAdmin;
    _pages = [
      StaffDashboardPage(account: widget.account),
      if (admin) const StaffDoctorsPage(),
      StaffPatientsPage(isAdmin: admin),
      const StaffTemplatesPage(),
      if (admin) const StaffAuditPage(),
    ];
    _destinations = [
      const NavigationDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard_rounded),
        label: 'الرئيسية',
      ),
      if (admin)
        const NavigationDestination(
          icon: Icon(Icons.medical_services_outlined),
          selectedIcon: Icon(Icons.medical_services_rounded),
          label: 'الأطباء',
        ),
      const NavigationDestination(
        icon: Icon(Icons.people_outline_rounded),
        selectedIcon: Icon(Icons.people_rounded),
        label: 'المرضى',
      ),
      const NavigationDestination(
        icon: Icon(Icons.layers_outlined),
        selectedIcon: Icon(Icons.layers_rounded),
        label: 'القوالب',
      ),
      if (admin)
        const NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long_rounded),
          label: 'التدقيق',
        ),
    ];
  }

  Future<void> _logout() async {
    final confirmed = await staffConfirm(
      context,
      title: 'تسجيل الخروج',
      message: 'هل تريد إنهاء الجلسة والعودة إلى شاشة البداية؟',
      confirmLabel: 'خروج',
      danger: true,
    );
    if (!confirmed) return;
    await AppState.instance.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomePage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final body = IndexedStack(index: _index, children: _pages);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.account.isAdmin
                  ? 'لوحة مدير المنصة'
                  : 'بوابة المعالج',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
              '${widget.account.name} · ${widget.account.email}',
              style: const TextStyle(
                  fontSize: 9.5,
                  color: staffMuted,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          StaffBadge(
            widget.account.isAdmin ? 'مدير' : 'طبيب',
            color: staffTeal,
            icon: Icons.verified_user_outlined,
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'تسجيل الخروج',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, size: 20),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (value) =>
                      setState(() => _index = value),
                  labelType: NavigationRailLabelType.all,
                  leading: const Padding(
                    padding: EdgeInsets.only(top: 8, bottom: 12),
                    child: Icon(Icons.psychology_alt_rounded,
                        color: staffTeal, size: 28),
                  ),
                  destinations: _destinations
                      .map((item) => NavigationRailDestination(
                            icon: item.icon,
                            selectedIcon: item.selectedIcon,
                            label: Text(item.label),
                          ))
                      .toList(),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            )
          : body,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (value) =>
                  setState(() => _index = value),
              destinations: _destinations,
            ),
    );
  }
}
