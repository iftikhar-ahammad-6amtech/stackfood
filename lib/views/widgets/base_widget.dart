import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../viewmodels/logical_judgment_controller.dart';

class BaseWidget extends GetView<LogicalJudgmentController> {
  const BaseWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppConstants.baseWidth,

      decoration: BoxDecoration(
        /*gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.baseTop, AppColors.baseColor],
        ),*/
        borderRadius: BorderRadius.circular(16),
        //border: Border.all(), width: 2),
        /*boxShadow: [
          BoxShadow(
            color: AppColors.baseAccent.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],*/
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [AppColors.baseAccent.withValues(alpha: 0.3), Colors.transparent],
              ),
            ),
            child: const Icon(Icons.scale_rounded, color: Colors.grey, size: 30),
          ),

          //  const SizedBox(height: 4),
          Obx(
            () => Text(
              '${controller.totalWeight.value.toStringAsFixed(0)} units',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
