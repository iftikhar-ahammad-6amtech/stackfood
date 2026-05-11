import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:untitled/routes/app_pages.dart';
import 'package:untitled/routes/app_routes.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Logical Judgment',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.logicalJudgment,
      getPages: AppPages.pages,
    );
  }
}
