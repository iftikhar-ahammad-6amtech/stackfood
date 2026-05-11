import 'package:get/get_navigation/src/routes/get_route.dart';

import '../bindings/logical_judgment_binding.dart';
import '../views/screens/logical_judgment_screen.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.logicalJudgment,
      page: () =>LogicalJudgmentScreen(),
      binding: LogicalJudgmentBinding(),
    ),
  ];
}