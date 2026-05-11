import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../viewmodels/logical_judgment_controller.dart';
import '../widgets/bubbles_overlay.dart';
import '../widgets/press_and_hold_button.dart';
import '../widgets/scale_assembly_widget.dart';

class LogicalJudgmentScreen extends GetView<LogicalJudgmentController> {
  const LogicalJudgmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final size = MediaQuery.of(context).size;
      controller.setScreenSize(size.width, size.height);
    });

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(color: Colors.black),
        child: Stack(
          children: [
            ...List.generate(20, (index) => _BackgroundParticle(index: index)),

            Padding(
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
              child: Column(
                children: [
                  _buildCustomAppBar(),

                  const SizedBox(height: 5),

                  const Expanded(
                    child: Align(alignment: Alignment.bottomCenter, child: ScaleAssemblyWidget()),
                  ),

                  const SizedBox(height: 5),

                  const PressAndHoldButton(),

                  const SizedBox(height: 25),
                ],
              ),
            ),

            const BubblesOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        /*gradient: LinearGradient(
          colors: [AppColors.primary.withValues(alpha: 0.3), Colors.transparent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),*/
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          /*const Text(
            AppConstants.screenTitle,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),*/
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.blue),
            onPressed: controller.resetScale,
            iconSize: 28,
            tooltip: 'Reset',
          ),
        ],
      ),
    );
  }
}

class _BackgroundParticle extends StatefulWidget {
  final int index;

  const _BackgroundParticle({required this.index});

  @override
  State<_BackgroundParticle> createState() => _BackgroundParticleState();
}

class _BackgroundParticleState extends State<_BackgroundParticle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    final random = widget.index * 1000;

    _controller = AnimationController(
      duration: Duration(milliseconds: 2000 + (random % 1000)),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final random = widget.index * 1000;

    return Positioned(
      left: (random % 100) * 3.0,
      top: (random % 150) * 4.0,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Opacity(
            opacity: (_animation.value * 0.3).clamp(0.0, 0.3),
            child: Container(
              width: 4 + (random % 3).toDouble(),
              height: 4 + (random % 3).toDouble(),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.textAccent,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textAccent.withValues(alpha: 0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
