import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/bindings_interface.dart';
import 'package:get/get_instance/src/extension_instance.dart';

import '../viewmodels/logical_judgment_controller.dart';

class LogicalJudgmentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LogicalJudgmentController>(
          () => LogicalJudgmentController(),
    );
  }
}