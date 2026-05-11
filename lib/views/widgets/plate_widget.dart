import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_constants.dart';
import '../../viewmodels/logical_judgment_controller.dart';
import '../painters/plate_painter.dart';

class PlateWidget extends GetView<LogicalJudgmentController> {
  const PlateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
          if (renderBox != null && renderBox.hasSize) {
            final position = renderBox.localToGlobal(Offset.zero);
            controller.updatePlatePosition(position.dy);
          }
        });

        return CustomPaint(
          size: const Size(AppConstants.plateWidth, AppConstants.plateHeight),
          painter: PlatePainter(),
        );
      },
    );
  }
}
