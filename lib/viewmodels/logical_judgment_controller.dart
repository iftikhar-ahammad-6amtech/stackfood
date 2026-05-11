import 'dart:async';
import 'dart:math' as math;

import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../models/bubble_model.dart';

class LogicalJudgmentController extends GetxController {
  final RxList<BubbleModel> bubbles = <BubbleModel>[].obs;
  final RxDouble totalWeight = 0.0.obs;
  final RxDouble springHeight = AppConstants.springInitialHeight.obs;
  final RxBool isPressed = false.obs;
  final RxDouble screenWidth = 0.0.obs;
  final RxDouble screenHeight = 0.0.obs;

  final RxDouble plateVisualTopY = 0.0.obs;
  double _previousPlateTopY = 0.0;

  Timer? _bubbleGenerationTimer;
  Timer? _physicsTimer;

  double get plateCenterX => screenWidth.value / 2;

  double get plateBottomY =>
      plateVisualTopY.value + AppConstants.plateHeight - 15;

  double get plateLeftX => plateCenterX - AppConstants.plateWidth / 2 + 35;
  double get plateRightX => plateCenterX + AppConstants.plateWidth / 2 - 35;

  double get overflowThresholdY => plateVisualTopY.value - 10;

  @override
  void onInit() {
    super.onInit();
    _startPhysicsSimulation();
  }

  @override
  void onClose() {
    stopBubbleGeneration();
    _physicsTimer?.cancel();
    super.onClose();
  }

  void setScreenSize(double width, double height) {
    screenWidth.value = width;
    screenHeight.value = height;
  }

  void updatePlatePosition(double topY) {
    plateVisualTopY.value = topY;
    if (_previousPlateTopY == 0.0) {
      _previousPlateTopY = topY;
    }
  }

  void _startPhysicsSimulation() {
    _physicsTimer = Timer.periodic(
      const Duration(milliseconds: 16),
      (timer) => _updatePhysics(),
    );
  }

  void _updatePhysics() {
    if (bubbles.isEmpty || plateVisualTopY.value == 0.0) return;

    double plateDelta = plateVisualTopY.value - _previousPlateTopY;
    _previousPlateTopY = plateVisualTopY.value;

    List<String> bubblesRemovedIds = [];

    for (int i = 0; i < bubbles.length; i++) {
      BubbleModel bubble = bubbles[i];

      if (bubble.isInPlate) {
        bubble.y += plateDelta;
      }

      if (bubble.isFalling) {
        bubble.velocityY += AppConstants.gravity;
      }

      bubble.x += bubble.velocityX;
      bubble.y += bubble.velocityY;

      bubble.velocityX *= AppConstants.friction;

      double bubbleBottom = bubble.y + AppConstants.bubbleRadius;

      if (bubble.isFalling && bubbleBottom >= plateBottomY) {
        if (bubble.x > plateLeftX && bubble.x < plateRightX) {
          bool collided = false;
          for (var otherBubble in bubbles) {
            if (otherBubble.id != bubble.id && otherBubble.isInPlate) {
              double distance = _getDistance(bubble, otherBubble);
              double minDistance = AppConstants.bubbleRadius * 2;

              if (distance < minDistance + 2) {
                double angle = math.atan2(
                  bubble.y - otherBubble.y,
                  bubble.x - otherBubble.x,
                );

                bubble.y = otherBubble.y - AppConstants.bubbleRadius * 2 - 0.5;
                bubble.x = otherBubble.x + math.cos(angle) * minDistance;

                if (bubble.x < plateLeftX) {
                  bubble.x = plateLeftX + AppConstants.bubbleRadius;
                }
                if (bubble.x > plateRightX) {
                  bubble.x = plateRightX - AppConstants.bubbleRadius;
                }

                bubble.velocityY = 0;
                bubble.velocityX = 0;
                bubble.isFalling = false;
                bubble.isInPlate = true;
                collided = true;
                break;
              }
            }
          }

          if (!collided) {
            bubble.y = plateBottomY - AppConstants.bubbleRadius;
            bubble.velocityY = 0;
            bubble.velocityX *= 0.3;
            bubble.isFalling = false;
            bubble.isInPlate = true;
          }
        } else if (bubbleBottom >= plateBottomY) {
          bubblesRemovedIds.add(bubble.id);
          _removeBubbleWeight(bubble);
          continue;
        }
      }

      if (bubble.isInPlate) {
        _resolveCollisions(bubble);

        if (bubble.y < overflowThresholdY) {
          double distanceFromCenter = (bubble.x - plateCenterX).abs();
          double maxDistanceBeforeRolloff = (plateRightX - plateCenterX) * 0.9;

          if (distanceFromCenter > maxDistanceBeforeRolloff) {
            bubble.isInPlate = false;
            bubble.isFalling = true;
            bubble.velocityX = (bubble.x > plateCenterX) ? 2.5 : -2.5;
            bubble.velocityY = -0.5;
          }
        }

        if (bubble.x <= plateLeftX + AppConstants.bubbleRadius) {
          bubble.x = plateLeftX + AppConstants.bubbleRadius;
          bubble.velocityX = math.max(0, bubble.velocityX);
        }
        if (bubble.x >= plateRightX - AppConstants.bubbleRadius) {
          bubble.x = plateRightX - AppConstants.bubbleRadius;
          bubble.velocityX = math.min(0, bubble.velocityX);
        }

        if (bubble.y > plateBottomY - AppConstants.bubbleRadius) {
          bubble.y = plateBottomY - AppConstants.bubbleRadius;
          bubble.velocityY = 0;
        }
      }

      if (bubble.y > screenHeight.value && !bubble.isInPlate) {
        bubblesRemovedIds.add(bubble.id);
        _removeBubbleWeight(bubble);
        continue;
      }
    }

    bubbles.removeWhere((bubble) => bubblesRemovedIds.contains(bubble.id));
  }

  void _resolveCollisions(BubbleModel bubble) {
    for (var otherBubble in bubbles) {
      if (otherBubble.id == bubble.id || !otherBubble.isInPlate) continue;

      double distance = _getDistance(bubble, otherBubble);
      double minDistance = AppConstants.bubbleRadius * 2;

      if (distance < minDistance - AppConstants.minCollisionDistance) {
        double overlap = minDistance - distance;
        double angle = math.atan2(
          bubble.y - otherBubble.y,
          bubble.x - otherBubble.x,
        );

        double pushX = math.cos(angle) * overlap * 0.3;
        double pushY = math.sin(angle) * overlap * 0.3;

        bubble.x += pushX;
        bubble.y += pushY;
        otherBubble.x -= pushX;
        otherBubble.y -= pushY;

        bubble.x = bubble.x.clamp(
          plateLeftX + AppConstants.bubbleRadius,
          plateRightX - AppConstants.bubbleRadius,
        );
        otherBubble.x = otherBubble.x.clamp(
          plateLeftX + AppConstants.bubbleRadius,
          plateRightX - AppConstants.bubbleRadius,
        );

        if (bubble.y > plateBottomY - AppConstants.bubbleRadius) {
          bubble.y = plateBottomY - AppConstants.bubbleRadius;
        }
        if (otherBubble.y > plateBottomY - AppConstants.bubbleRadius) {
          otherBubble.y = plateBottomY - AppConstants.bubbleRadius;
        }
      }
    }
  }

  double _getDistance(BubbleModel b1, BubbleModel b2) {
    double dx = b1.x - b2.x;
    double dy = b1.y - b2.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  void startBubbleGeneration() {
    if (isPressed.value) return;

    isPressed.value = true;

    _bubbleGenerationTimer = Timer.periodic(
      const Duration(milliseconds: AppConstants.bubbleGenerationIntervalMs),
      (timer) {
        if (isPressed.value) {
          _generateBubble();
        }
      },
    );
  }

  void stopBubbleGeneration() {
    isPressed.value = false;
    _bubbleGenerationTimer?.cancel();
    _bubbleGenerationTimer = null;
  }

  void _generateBubble() {
    final bubble = BubbleModel.create(screenWidth.value);
    bubbles.add(bubble);

    _addBubbleWeight(bubble);
  }

  void _addBubbleWeight(BubbleModel bubble) {
    totalWeight.value += bubble.weight;
    _updateSpring();
  }

  void _removeBubbleWeight(BubbleModel bubble) {
    totalWeight.value -= bubble.weight;
    if (totalWeight.value < 0) totalWeight.value = 0;
    _updateSpring();
  }

  void _updateSpring() {
    double newHeight =
        AppConstants.springInitialHeight -
        (totalWeight.value * AppConstants.springCompressionPerUnit);

    if (newHeight < AppConstants.springMinHeight) {
      newHeight = AppConstants.springMinHeight;
    }

    springHeight.value = newHeight;
  }

  void resetScale() {
    bubbles.clear();
    totalWeight.value = 0.0;
    springHeight.value = AppConstants.springInitialHeight;
    _previousPlateTopY = plateVisualTopY.value;
    isPressed.value = false;
    stopBubbleGeneration();
  }
}
