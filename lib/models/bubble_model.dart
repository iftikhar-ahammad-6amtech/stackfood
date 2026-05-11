import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';

class BubbleModel {
  final String id;
  final double weight;
  final Color color;
  double x;
  double y;
  double velocityX;
  double velocityY;
  bool isInPlate;
  bool isFalling;
  final DateTime createdAt;

  BubbleModel({
    required this.id,
    required this.weight,
    required this.color,
    required this.x,
    required this.y,
    this.velocityX = 0.0,
    this.velocityY = 0.0,
    this.isInPlate = false,
    this.isFalling = true,
    required this.createdAt,
  });

  factory BubbleModel.create(double screenWidth) {
    final colors = AppColors.bubbleColors;
    final randomColor =
        colors[DateTime.now().microsecondsSinceEpoch % colors.length];
    final random = math.Random();

    final startX = 50.0 + random.nextDouble() * (screenWidth - 100);

    return BubbleModel(
      id:
          DateTime.now().microsecondsSinceEpoch.toString() +
          random.nextInt(1000).toString(),
      weight: AppConstants.bubbleWeight,
      color: randomColor,
      x: startX,
      y: -AppConstants.bubbleRadius * 2,
      velocityX: (random.nextDouble() - 0.5) * 2,
      velocityY: 0.0,
      createdAt: DateTime.now(),
    );
  }

  BubbleModel copyWith({
    String? id,
    double? weight,
    Color? color,
    double? x,
    double? y,
    double? velocityX,
    double? velocityY,
    bool? isInPlate,
    bool? isFalling,
    DateTime? createdAt,
  }) {
    return BubbleModel(
      id: id ?? this.id,
      weight: weight ?? this.weight,
      color: color ?? this.color,
      x: x ?? this.x,
      y: y ?? this.y,
      velocityX: velocityX ?? this.velocityX,
      velocityY: velocityY ?? this.velocityY,
      isInPlate: isInPlate ?? this.isInPlate,
      isFalling: isFalling ?? this.isFalling,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
