import 'package:flutter/material.dart';

import 'base_widget.dart';
import 'plate_widget.dart';
import 'spring_widget.dart';

class ScaleAssemblyWidget extends StatelessWidget {
  const ScaleAssemblyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        const PlateWidget(),
        const SizedBox(height: 2),
        const SpringWidget(),
        const SizedBox(height: 2),
        const BaseWidget(),
        const SizedBox(height: 15),
      ],
    );
  }
}
