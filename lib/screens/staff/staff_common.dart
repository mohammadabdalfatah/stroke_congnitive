import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

const Color staffNavy = Color(0xFF123B66);
const Color staffTeal = Color(0xFF12827F);
const Color staffGold = Color(0xFFB57B18);
const Color staffBg = Color(0xFFF2F6F8);
const Color staffLine = Color(0xFFDCE7ED);
const Color staffInk = Color(0xFF183B55);
const Color staffMuted = Color(0xFF526A7C);

const Map<String, String> staffDomainLabels = {
  'memory': 'الذاكرة',
  'attention': 'الانتباه',
  'reaction_speed': 'سرعة الاستجابة',
  'problem_solving': 'حل المشكلات',
  'visual_perception': 'الإدراك البصري',
};

const Map<int, String> staffLevelLabels = {
  1: 'مبتدئ',
  2: 'متوسط',
  3: 'متقدم',
};

const Map<String, String> staffRoleLabels = {
  'admin': 'مدير المنصة',
  'doctor': 'طبيب',
  'patient': 'مريض',
  'guest': 'زائر',
  'system': 'النظام',
};

String staffDomainLabel(String id) => staffDomainLabels[id] ?? id;

String staffLevelLabel(int level) => staffLevelLabels[level] ?? 'متوسط';

int staffLevelCode(dynamic value, [int fallback = 2]) {
  if (value is num) return value.round().clamp(1, 3).toInt();
  switch ('$value'.trim()) {
    case 'مبتدئ':
    case 'beginner':
    case '1':
      return 1;
    case 'متقدم':
    case 'advanced':
    case '3':
      return 3;
    case 'متوسط':
    case 'intermediate':
    case '2':
    default:
      return fallback;
  }
}

String staffNumber(dynamic value, [String fallback = '—']) {
  if (value == null) return fallback;
  if (value is num) {
    return value == value.roundToDouble()
        ? value.round().toString()
        : value.toStringAsFixed(1);
  }
  return '$value';
}

String staffDateLabel(dynamic raw, {bool withTime = true}) {
  if (raw == null) return '—';
  final parsed = DateTime.tryParse('$raw');
  if (parsed == null) return '$raw';
  final local = parsed.toLocal();
  try {
    return intl.DateFormat(withTime ? 'd MMM yyyy · HH:mm' : 'd MMM yyyy', 'ar')
        .format(local);
  } catch (_) {
    return withTime
        ? '${local.year}/${local.month}/${local.day} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}'
        : '${local.year}/${local.month}/${local.day}';
  }
}

Color staffStatusColor(String status) {
  if (status.contains('مراجعة') || status.contains('ملغاة') || status.contains('متأخر')) {
    return const Color(0xFFB3261E);
  }
  if (status.contains('متابعة') || status.contains('مجدولة') || status.contains('مرتفع')) {
    return staffGold;
  }
  if (status.contains('مكتملة') ||
      status.contains('مستقر') ||
      status.contains('نشط') ||
      status.contains('جيد')) {
    return const Color(0xFF1D7A4C);
  }
  return staffMuted;
}

void staffSnack(BuildContext context, String message, {bool error = false}) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: const TextStyle(fontSize: 14)),
      backgroundColor: error ? const Color(0xFFB3261E) : staffTeal,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

Future<bool> staffConfirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'تأكيد',
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(title,
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: staffNavy)),
      content: Text(message, style: const TextStyle(height: 1.7)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: danger ? const Color(0xFFB3261E) : staffTeal,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result == true;
}

class StaffStatCard extends StatelessWidget {
  const StaffStatCard({
    super.key,
    required this.label,
    required this.value,
    this.hint = '',
    this.icon,
    this.color = staffTeal,
  });

  final String label;
  final String value;
  final String hint;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: staffLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 16, color: color),
                ),
                const SizedBox(width: 7),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: staffMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: TextStyle(
              fontSize: 23,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: color == staffTeal ? staffNavy : color,
            ),
          ),
          if (hint.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9.5, color: staffMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class StaffBadge extends StatelessWidget {
  const StaffBadge(
    this.text, {
    super.key,
    this.color = staffTeal,
    this.icon,
    this.solid = false,
  });

  final String text;
  final Color color;
  final IconData? icon;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: solid ? color : color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(solid ? 1 : 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: solid ? Colors.white : color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: solid ? Colors.white : color,
            ),
          ),
        ],
      ),
    );
  }
}

class StaffPanel extends StatelessWidget {
  const StaffPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: staffLine),
      ),
      child: child,
    );
  }
}

class StaffSectionTitle extends StatelessWidget {
  const StaffSectionTitle(this.title, {super.key, this.icon, this.trailing});

  final String title;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 19, color: staffTeal),
          const SizedBox(width: 7),
        ],
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: staffNavy,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class StaffErrorBanner extends StatelessWidget {
  const StaffErrorBanner(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF3C4BE)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 18, color: Color(0xFFB3261E)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                  fontSize: 12.5, color: Color(0xFF8C1D18), height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}

class StaffEmpty extends StatelessWidget {
  const StaffEmpty(this.message, {super.key, this.icon = Icons.inbox_outlined});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        children: [
          Icon(icon, size: 38, color: staffMuted.withOpacity(0.45)),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: staffMuted, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class StaffLoading extends StatelessWidget {
  const StaffLoading({super.key, this.label = 'جارٍ التحميل…'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(height: 12),
          Text(label,
              style: const TextStyle(fontSize: 12.5, color: staffMuted)),
        ],
      ),
    );
  }
}

class StaffInfoRow extends StatelessWidget {
  const StaffInfoRow(this.label, this.value, {super.key, this.icon});

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: staffTeal),
            const SizedBox(width: 6),
          ],
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11.5, color: staffMuted),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: staffInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
