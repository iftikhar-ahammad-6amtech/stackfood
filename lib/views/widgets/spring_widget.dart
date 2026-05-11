import 'package:flutter/cupertino.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';

import '../../core/constants/app_constants.dart';
import '../../viewmodels/logical_judgment_controller.dart';
import '../painters/spring_painter.dart';

class SpringWidget extends GetView<LogicalJudgmentController> {
  const SpringWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        height: controller.springHeight.value,
        width: AppConstants.springWidth,
        child: CustomPaint(
          painter: SpringPainter(
            compressionRatio:
                controller.springHeight.value /
                AppConstants.springInitialHeight,
          ),
        ),
      ),
    );
  }
}
