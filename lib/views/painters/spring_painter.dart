import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class SpringPainter extends CustomPainter {
  final double compressionRatio;

  SpringPainter({required this.compressionRatio});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.springColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final coils = (10 * compressionRatio).round().clamp(3, 10);
    final coilHeight = size.height / coils;

    final path = Path();
    path.moveTo(size.width / 2, 0);

    for (int i = 0; i < coils; i++) {
      final y1 = i * coilHeight + coilHeight * 0.25;
      final y2 = i * coilHeight + coilHeight * 0.5;
      final y3 = i * coilHeight + coilHeight * 0.75;
      final y4 = (i + 1) * coilHeight;

      path.lineTo(size.width * 0.8, y1);
      path.lineTo(size.width * 0.2, y2);
      path.lineTo(size.width * 0.8, y3);
      path.lineTo(size.width / 2, y4);
    }

    canvas.drawPath(path, paint);

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final shadowPath = Path();
    shadowPath.moveTo(size.width / 2 + 1, 1);

    for (int i = 0; i < coils; i++) {
      final y1 = i * coilHeight + coilHeight * 0.25;
      final y2 = i * coilHeight + coilHeight * 0.5;
      final y3 = i * coilHeight + coilHeight * 0.75;
      final y4 = (i + 1) * coilHeight;

      shadowPath.lineTo(size.width * 0.8 + 1, y1 + 1);
      shadowPath.lineTo(size.width * 0.2 + 1, y2 + 1);
      shadowPath.lineTo(size.width * 0.8 + 1, y3 + 1);
      shadowPath.lineTo(size.width / 2 + 1, y4 + 1);
    }

    canvas.drawPath(shadowPath, shadowPaint);
  }

  @override
  bool shouldRepaint(covariant SpringPainter oldDelegate) {
    return oldDelegate.compressionRatio != compressionRatio;
  }
}
