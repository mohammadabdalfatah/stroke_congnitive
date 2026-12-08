import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool showCaption;
  const AppLogo({super.key, this.size = 100, this.showCaption = true});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF159A9C).withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // طبقة خلفية خفيفة لإعطاء عمق
              Icon(
                Icons.psychology,
                size: size * 0.75,
                color: const Color(0xFF159A9C).withOpacity(0.3),
              ),
              // الأيقونة الأساسية
              Icon(
                Icons.psychology,
                size: size * 0.7,
                color: const Color(0xFF159A9C),
              ),
            ],
          ),
        ),
        if (showCaption) ...[
          const SizedBox(height: 12),
          const Text(
            'منصة التأهيل المعرفي',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF123B66),
            ),
          ),
          const Text(
            'رحلة معرفية كل يوم نحو قدرات أفضل',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF526577),
            ),
          ),
        ],
      ],
    );
  }
}
