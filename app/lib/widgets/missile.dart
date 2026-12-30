import 'package:material_ui/material_ui.dart';

/// Vertical missile fired upward from [missileX] with current [missileHeight].
class MyMissile extends StatelessWidget {
  const MyMissile({
    super.key,
    required this.missileX,
    required this.missileHeight,
  });

  final double missileX;
  final double missileHeight;

  @override
  Widget build(BuildContext context) {
    final shaftHeight = missileHeight > 6 ? missileHeight - 6 : 0.0;
    return Container(
      alignment: Alignment(missileX, 1),
      child: SizedBox(
        height: missileHeight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: missileHeight >= 6 ? 6 : missileHeight,
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ),
            Container(
              width: 2,
              height: shaftHeight,
              color: Colors.grey[700],
            ),
          ],
        ),
      ),
    );
  }
}
