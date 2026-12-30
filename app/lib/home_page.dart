import 'dart:async';

import 'package:bubble_trouble/models/ball_state.dart';
import 'package:bubble_trouble/widgets/ball.dart';
import 'package:bubble_trouble/widgets/control_button.dart';
import 'package:bubble_trouble/widgets/missile.dart';
import 'package:bubble_trouble/widgets/player.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Main game screen with a 3:1 split between the play arena and control bar.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double playerX = 0;
  double missileX = 0;
  double missileHeight = 10;
  bool midShot = false;
  Timer? _missileTimer;
  List<BallState> balls = [];
  int level = 1;
  int score = 0;
  int lives = 3;
  bool isGameOver = false;
  Timer? _gameTimer;
  final FocusNode _focusNode = FocusNode();
  double _arenaHeight = 0;

  @override
  void initState() {
    super.initState();
    _spawnLevel(1);
    startGame();
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _missileTimer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  /// Populates [balls] with `targetLevel.clamp(1, 4)` large balls spread across `[-0.6, 0.6]`.
  void _spawnLevel(int targetLevel) {
    final count = targetLevel.clamp(1, 4);
    const positionsByCount = <int, List<double>>{
      1: [0.6],
      2: [-0.6, 0.6],
      3: [-0.6, 0.2, 0.6],
      4: [-0.6, -0.2, 0.2, 0.6],
    };
    final positions = positionsByCount[count]!;
    balls = [
      for (var i = 0; i < count; i++)
        BallState(
          x: positions[i],
          y: 1.0,
          direction: i.isEven ? Direction.left : Direction.right,
          size: BallSize.large,
        ),
    ];
  }

  /// Converts a height in pixels from the arena floor to vertical alignment [-1, 1].
  double heightToPosition(double height) {
    if (_arenaHeight <= 0) {
      return 1.0;
    }
    return 1 - 2 * (height / _arenaHeight);
  }

  /// Returns true when any active ball overlaps the player near the arena floor.
  bool playerDies() {
    return balls.any(
      (ball) => (ball.x - playerX).abs() < 0.05 && ball.y > 0.95,
    );
  }

  void startGame() {
    if (_gameTimer != null) {
      return;
    }

    _gameTimer = Timer.periodic(const Duration(milliseconds: 20), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      var gameOverTriggered = false;
      setState(() {
        for (final ball in balls) {
          if (ball.x <= -1.0) {
            ball.direction = Direction.right;
          } else if (ball.x >= 1.0) {
            ball.direction = Direction.left;
          }
          ball.x = (ball.direction == Direction.left
                  ? ball.x - 0.005
                  : ball.x + 0.005)
              .clamp(-1.0, 1.0);

          ball.time += 0.05;
          var height = -5 * ball.time * ball.time + ball.velocity * ball.time;
          if (height < 0) {
            ball.time = 0;
            height = 0;
          }
          ball.y = heightToPosition(height).clamp(-1.0, 1.0);
        }

        if (midShot && _arenaHeight > 0) {
          for (var i = 0; i < balls.length; i++) {
            final ball = balls[i];
            if (ball.y > heightToPosition(missileHeight) &&
                (ball.x - missileX).abs() < 0.1) {
              score += ball.size.points;
              balls.removeAt(i);
              balls.insertAll(i, ball.split());
              resetMissile();
              break;
            }
          }
        }

        if (balls.isEmpty) {
          level++;
          _spawnLevel(level);
        } else if (playerDies()) {
          lives--;
          if (lives <= 0) {
            _gameTimer?.cancel();
            _gameTimer = null;
            _missileTimer?.cancel();
            _missileTimer = null;
            isGameOver = true;
            gameOverTriggered = true;
          } else {
            playerX = 0;
            resetMissile();
            _spawnLevel(level);
          }
        }
      });

      if (gameOverTriggered) {
        _showGameOverDialog();
      }
    });
  }

  void _showGameOverDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Game Over'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              resetGame();
            },
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  void resetGame() {
    _gameTimer?.cancel();
    _gameTimer = null;
    _missileTimer?.cancel();
    _missileTimer = null;

    setState(() {
      playerX = 0;
      missileX = 0;
      missileHeight = 10;
      midShot = false;
      level = 1;
      score = 0;
      lives = 3;
      isGameOver = false;
      _spawnLevel(1);
    });

    startGame();
  }

  void moveLeft() {
    if (isGameOver) {
      return;
    }
    setState(() {
      playerX = (playerX - 0.1).clamp(-1.0, 1.0);
      if (!midShot) {
        missileX = playerX;
      }
    });
  }

  void moveRight() {
    if (isGameOver) {
      return;
    }
    setState(() {
      playerX = (playerX + 0.1).clamp(-1.0, 1.0);
      if (!midShot) {
        missileX = playerX;
      }
    });
  }

  void resetMissile() {
    _missileTimer?.cancel();
    _missileTimer = null;
    missileHeight = 10;
    midShot = false;
    missileX = playerX;
  }

  void fireMissile() {
    if (isGameOver || midShot) {
      return;
    }

    setState(() {
      midShot = true;
      missileX = playerX;
    });

    _missileTimer = Timer.periodic(const Duration(milliseconds: 20), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        missileHeight += 10;
        if (missileHeight > _arenaHeight) {
          resetMissile();
        }
      });
    });
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) {
      return;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      moveLeft();
    } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      moveRight();
    } else if (event.logicalKey == LogicalKeyboardKey.space) {
      fireMissile();
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                color: Colors.pink[100],
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    _arenaHeight = constraints.maxHeight;
                    return Center(
                      child: Stack(
                        children: [
                          ...balls.map(
                            (b) => MyBall(
                              ballX: b.x,
                              ballY: b.y,
                              diameter: b.size.diameter,
                              color: b.size.color,
                            ),
                          ),
                          MyMissile(
                            missileX: missileX,
                            missileHeight: missileHeight,
                          ),
                          MyPlayer(playerX: playerX),
                          Positioned(
                            top: 8,
                            left: 12,
                            right: 12,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Level $level'),
                                Text('Score: $score'),
                                Text('Lives: $lives'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Container(
                color: Colors.grey,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    MyButton(
                      icon: Icons.arrow_back,
                      onTap: moveLeft,
                    ),
                    MyButton(
                      icon: Icons.arrow_upward,
                      onTap: fireMissile,
                    ),
                    MyButton(
                      icon: Icons.arrow_forward,
                      onTap: moveRight,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
