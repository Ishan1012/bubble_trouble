import 'package:material_ui/material_ui.dart';

/// Horizontal movement direction for a bouncing ball.
enum Direction { left, right }

/// Size tiers for Bubble Trouble balls with gameplay attributes.
enum BallSize {
  large,
  medium,
  small;

  /// Visual diameter in logical pixels.
  double get diameter {
    switch (this) {
      case BallSize.large:
        return 36;
      case BallSize.medium:
        return 24;
      case BallSize.small:
        return 14;
    }
  }

  /// Initial upward bounce velocity used in parabolic motion.
  double get bounceVelocity {
    switch (this) {
      case BallSize.large:
        return 65;
      case BallSize.medium:
        return 55;
      case BallSize.small:
        return 45;
    }
  }

  /// Score awarded when popping a ball of this size.
  int get points {
    switch (this) {
      case BallSize.large:
        return 100;
      case BallSize.medium:
        return 150;
      case BallSize.small:
        return 200;
    }
  }

  /// Fill color rendered for this ball size.
  Color get color {
    switch (this) {
      case BallSize.large:
        return Colors.deepOrange;
      case BallSize.medium:
        return Colors.amber[700]!;
      case BallSize.small:
        return Colors.teal;
    }
  }
}

/// Mutable physics and rendering state for a single bouncing ball.
class BallState {
  BallState({
    required this.x,
    required this.y,
    required this.direction,
    this.time = 0,
    double? velocity,
    required this.size,
  }) : velocity = velocity ?? size.bounceVelocity;

  double x;
  double y;
  Direction direction;
  double time;
  double velocity;
  BallSize size;

  /// Splits this ball into two smaller balls moving in opposite directions,
  /// or returns an empty list if this ball is already [BallSize.small].
  List<BallState> split() {
    switch (size) {
      case BallSize.large:
        return [
          BallState(
            x: x,
            y: y,
            direction: Direction.left,
            time: 0,
            size: BallSize.medium,
          ),
          BallState(
            x: x,
            y: y,
            direction: Direction.right,
            time: 0,
            size: BallSize.medium,
          ),
        ];
      case BallSize.medium:
        return [
          BallState(
            x: x,
            y: y,
            direction: Direction.left,
            time: 0,
            size: BallSize.small,
          ),
          BallState(
            x: x,
            y: y,
            direction: Direction.right,
            time: 0,
            size: BallSize.small,
          ),
        ];
      case BallSize.small:
        return const [];
    }
  }
}
