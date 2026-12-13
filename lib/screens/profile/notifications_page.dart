import 'package:flutter/material.dart';

import '../../services/app_state.dart';

import 'package:intl/intl.dart' as intl;

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final notices = state.aiNotifications;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.tr('التنبيهات', 'Notifications'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: notices.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.notifications_none,
                          size: 100,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          state.tr(
                            'لا توجد تنبيهات جديدة حالياً',
                            'No new notifications',
                          ),
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(22),
                    itemCount: notices.length,
                    itemBuilder: (context, index) {
                      final item = notices[index];
                      final isAlert = item['isAlert'] as bool;
                      final time = DateTime.parse(item['time']);
                      final timeStr = intl.DateFormat('hh:mm a').format(time);

                      return _noticeTile(
                        icon: isAlert
                            ? Icons.warning_amber_rounded
                            : Icons.auto_awesome,
                        color: isAlert ? Colors.red : const Color(0xFF159A9C),
                        title: isAlert
                            ? state.tr('إنذار تراجع أداء', 'Early Warning')
                            : state.tr(
                                'تحديث حول أداء التمارين',
                                'Exercise performance update',
                              ),
                        subtitle: item['message'],
                        time: timeStr,
                      );
                    },
                  ),
          ),
        );
      },
    );
  }

  Widget _noticeTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String time,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: color,
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF526577),
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
