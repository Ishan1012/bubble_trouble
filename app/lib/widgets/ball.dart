import 'package:material_ui/material_ui.dart';

/// Bouncing ball rendered at alignment ([ballX], [ballY]) inside the arena.
class MyBall extends StatelessWidget {
  const MyBall({
    super.key,
    required this.ballX,
    required this.ballY,
    this.diameter = 20,
    this.color = Colors.brown,
  });

  final double ballX;
  final double ballY;
  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment(ballX, ballY),
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }
}
