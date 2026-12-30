import 'package:material_ui/material_ui.dart';

/// Player character rendered at horizontal alignment [playerX] on the arena floor.
class MyPlayer extends StatelessWidget {
  const MyPlayer({
    super.key,
    required this.playerX,
  });

  final double playerX;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment(playerX, 1),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          color: Colors.deepPurple,
          height: 50,
          width: 50,
        ),
      ),
    );
  }
}
