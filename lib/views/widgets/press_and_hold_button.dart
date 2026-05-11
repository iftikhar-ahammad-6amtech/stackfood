import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../viewmodels/logical_judgment_controller.dart';

class PressAndHoldButton extends GetView<LogicalJudgmentController> {
  const PressAndHoldButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => GestureDetector(
        onLongPressStart: (_) {
          controller.startBubbleGeneration();
        },
        onLongPressEnd: (_) {
          controller.stopBubbleGeneration();
        },
        onLongPressCancel: () {
          controller.stopBubbleGeneration();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 160,
          height: AppConstants.buttonHeight - 10,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: controller.isPressed.value
                  ? [AppColors.buttonActive, AppColors.buttonActive.withValues(alpha: 0.8)]
                  : [AppColors.primary, AppColors.primaryDark],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              /*BoxShadow(
                color: (controller.isPressed.value ? AppColors.buttonActive : AppColors.primary)
                    .withValues(alpha: 0.5),
                blurRadius: controller.isPressed.value ? 20 : 10,
                spreadRadius: controller.isPressed.value ? 2 : 0,
                offset: const Offset(0, 4),
              ),*/
            ],
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                /* Icon(
                  controller.isPressed.value ? Icons.touch_app : Icons.pan_tool_outlined,
                  color: AppColors.textPrimary,
                  size: 22,
                ),*/
                const SizedBox(width: 8),
                Text(
                  controller.isPressed.value ? 'Generating...' : AppConstants.pressAndHold,
                  style: TextStyle(
                    color: controller.isPressed.value ? Colors.black : AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
