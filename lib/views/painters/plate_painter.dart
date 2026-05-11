import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class PlatePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final deepShadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);

    canvas.drawOval(
      Rect.fromLTWH(-8, size.height * 0.7, size.width + 16, size.height * 0.35),
      deepShadowPaint,
    );

    final platePath = Path();

    platePath.moveTo(size.width * 0.05, size.height * 0.2);

    platePath.quadraticBezierTo(
      size.width * 0.02,
      size.height * 0.5,
      size.width * 0.12,
      size.height * 0.95,
    );

    platePath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 1.05,
      size.width * 0.88,
      size.height * 0.95,
    );

    platePath.quadraticBezierTo(
      size.width * 0.98,
      size.height * 0.5,
      size.width * 0.95,
      size.height * 0.2,
    );

    platePath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.15,
      size.width * 0.05,
      size.height * 0.2,
    );
    platePath.close();

    final platePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.steelLight,
          AppColors.steelMedium,
          AppColors.steelDark,
          AppColors.steelMedium,
        ],
        stops: const [0.0, 0.4, 0.7, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(platePath, platePaint);

    final innerPath = Path();
    innerPath.moveTo(size.width * 0.13, size.height * 0.25);

    innerPath.quadraticBezierTo(
      size.width * 0.08,
      size.height * 0.55,
      size.width * 0.18,
      size.height * 0.88,
    );

    innerPath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.95,
      size.width * 0.82,
      size.height * 0.88,
    );

    innerPath.quadraticBezierTo(
      size.width * 0.92,
      size.height * 0.55,
      size.width * 0.87,
      size.height * 0.25,
    );

    innerPath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.22,
      size.width * 0.13,
      size.height * 0.25,
    );
    innerPath.close();

    final innerPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.9,
        colors: [
          AppColors.steelMedium,
          AppColors.steelDark,
          AppColors.steelShadow,
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(innerPath, innerPaint);

    final rimHighlightPath = Path();
    rimHighlightPath.moveTo(size.width * 0.05, size.height * 0.2);
    rimHighlightPath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.15,
      size.width * 0.95,
      size.height * 0.2,
    );

    final rimHighlightPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.steelHighlight.withValues(alpha: 0.9),
          AppColors.steelHighlight.withValues(alpha: 0.5),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.3))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;

    canvas.drawPath(rimHighlightPath, rimHighlightPaint);

    final shinePositions = [
      {'x': 0.25, 'y': 0.3, 'size': 0.3},
      {'x': 0.65, 'y': 0.35, 'size': 0.25},
      {'x': 0.45, 'y': 0.5, 'size': 0.2},
    ];

    for (var shinePos in shinePositions) {
      final shinePaint = Paint()
        ..shader =
            RadialGradient(
              center: Alignment.center,
              radius: 1.0,
              colors: [
                AppColors.steelHighlight.withValues(alpha: 0.7),
                AppColors.steelHighlight.withValues(alpha: 0.3),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromLTWH(
                size.width * (shinePos['x']!),
                size.height * (shinePos['y']!),
                size.width * (shinePos['size']!),
                size.height * (shinePos['size']!) * 0.8,
              ),
            );

      canvas.drawOval(
        Rect.fromLTWH(
          size.width * (shinePos['x']!),
          size.height * (shinePos['y']!),
          size.width * (shinePos['size']!),
          size.height * (shinePos['size']!) * 0.8,
        ),
        shinePaint,
      );
    }

    final bottomShadowPath = Path();
    bottomShadowPath.moveTo(size.width * 0.12, size.height * 0.95);
    bottomShadowPath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 1.05,
      size.width * 0.88,
      size.height * 0.95,
    );

    final bottomShadowPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black.withValues(alpha: 0.3)],
          ).createShader(
            Rect.fromLTWH(0, size.height * 0.9, size.width, size.height * 0.15),
          )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawPath(bottomShadowPath, bottomShadowPaint);

    final centerX = size.width / 2;
    final centerY = size.height * 0.6;

    for (int i = 1; i <= 4; i++) {
      final circlePaint = Paint()
        ..color = AppColors.steelShadow.withValues(alpha: 0.1 / i)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5;

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(centerX, centerY),
          width: size.width * 0.6 * i / 4,
          height: size.height * 0.5 * i / 4,
        ),
        circlePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
