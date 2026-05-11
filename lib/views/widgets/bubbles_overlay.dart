import 'package:flutter/cupertino.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';

import '../../core/constants/app_constants.dart';
import '../../viewmodels/logical_judgment_controller.dart';
import 'bubble_widget.dart';

class BubblesOverlay extends GetView<LogicalJudgmentController> {
  const BubblesOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Stack(
        children: controller.bubbles.map((bubble) {
          return Positioned(
            left: bubble.x - AppConstants.bubbleRadius,
            top: bubble.y - AppConstants.bubbleRadius,
            child: BubbleWidget(bubble: bubble),
          );
        }).toList(),
      ),
    );
  }
}