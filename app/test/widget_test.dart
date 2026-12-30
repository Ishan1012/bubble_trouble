import 'package:bubble_trouble/app.dart';
import 'package:bubble_trouble/models/ball_state.dart';
import 'package:bubble_trouble/widgets/ball.dart';
import 'package:bubble_trouble/widgets/control_button.dart';
import 'package:bubble_trouble/widgets/missile.dart';
import 'package:bubble_trouble/widgets/player.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('BallState unit tests', () {
    test('split() splits large -> 2 medium, medium -> 2 small, small -> empty', () {
      final large = BallState(
        x: 0.25,
        y: 0.5,
        direction: Direction.left,
        time: 3.0,
        size: BallSize.large,
      );
      final mediums = large.split();
      expect(mediums, hasLength(2));
      expect(mediums[0].size, BallSize.medium);
      expect(mediums[1].size, BallSize.medium);
      expect(mediums[0].direction, Direction.left);
      expect(mediums[1].direction, Direction.right);
      expect(mediums[0].x, 0.25);
      expect(mediums[0].y, 0.5);
      expect(mediums[0].time, 0);
      expect(mediums[1].time, 0);
      expect(mediums[0].velocity, BallSize.medium.bounceVelocity);

      final smalls = mediums[0].split();
      expect(smalls, hasLength(2));
      expect(smalls[0].size, BallSize.small);
      expect(smalls[1].size, BallSize.small);
      expect(smalls[0].direction, Direction.left);
      expect(smalls[1].direction, Direction.right);
      expect(smalls[0].time, 0);
      expect(smalls[1].time, 0);
      expect(smalls[0].velocity, BallSize.small.bounceVelocity);

      expect(smalls[0].split(), isEmpty);
    });
  });

  testWidgets('Phase 1 renders 3:1 arena/controls layout and tappable buttons', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BubbleTroubleApp());

    final expandedFinder = find.byType(Expanded);
    expect(expandedFinder, findsNWidgets(2));

    final arenaExpanded = tester.widget<Expanded>(expandedFinder.at(0));
    final controlsExpanded = tester.widget<Expanded>(expandedFinder.at(1));
    expect(arenaExpanded.flex, 3);
    expect(controlsExpanded.flex, 1);

    expect(find.byType(MyButton), findsNWidgets(3));

    const controlIcons = [
      Icons.arrow_back,
      Icons.arrow_upward,
      Icons.arrow_forward,
    ];

    for (final icon in controlIcons) {
      final iconFinder = find.byIcon(icon);
      expect(iconFinder, findsOneWidget);
      await tester.tap(iconFinder);
      await tester.pump();
    }
  });

  testWidgets('MyPlayer moves via MyButton taps and clamps within [-1.0, 1.0]', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BubbleTroubleApp());

    expect(tester.widget<MyPlayer>(find.byType(MyPlayer)).playerX, 0.0);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    expect(
      tester.widget<MyPlayer>(find.byType(MyPlayer)).playerX,
      closeTo(-0.1, 1e-9),
    );

    await tester.tap(find.byIcon(Icons.arrow_forward));
    await tester.pump();
    expect(
      tester.widget<MyPlayer>(find.byType(MyPlayer)).playerX,
      closeTo(0.0, 1e-9),
    );

    for (var i = 0; i < 20; i++) {
      await tester.tap(find.byIcon(Icons.arrow_back));
    }
    await tester.pump();
    expect(tester.widget<MyPlayer>(find.byType(MyPlayer)).playerX, -1.0);

    for (var i = 0; i < 30; i++) {
      await tester.tap(find.byIcon(Icons.arrow_forward));
    }
    await tester.pump();
    expect(tester.widget<MyPlayer>(find.byType(MyPlayer)).playerX, 1.0);
  });

  testWidgets('Firing missile locks missileX mid-shot and resets past arenaHeight', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BubbleTroubleApp());

    final arenaHeight = tester.getSize(find.byType(LayoutBuilder)).height;

    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pump();

    // Advance slightly so missile is in flight.
    await tester.pump(const Duration(milliseconds: 40));
    final initialMissile = tester.widget<MyMissile>(find.byType(MyMissile));
    expect(initialMissile.missileX, 0.0);
    expect(initialMissile.missileHeight, greaterThan(10));

    // Moving player right while missile is in flight must not move missileX.
    await tester.tap(find.byIcon(Icons.arrow_forward));
    await tester.pump();

    final movedPlayer = tester.widget<MyPlayer>(find.byType(MyPlayer));
    final midFlightMissile = tester.widget<MyMissile>(find.byType(MyMissile));
    expect(movedPlayer.playerX, closeTo(0.1, 1e-9));
    expect(midFlightMissile.missileX, 0.0);

    // Advance enough ticks for missileHeight to exceed arenaHeight and reset.
    final ticksNeeded = (arenaHeight / 10).ceil() + 5;
    await tester.pump(Duration(milliseconds: 20 * ticksNeeded));

    final resetMissile = tester.widget<MyMissile>(find.byType(MyMissile));
    expect(resetMissile.missileHeight, 10.0);
    expect(resetMissile.missileX, closeTo(0.1, 1e-9));
  });

  testWidgets('Keyboard arrows move player and space fires missile', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BubbleTroubleApp());

    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(
      tester.widget<MyPlayer>(find.byType(MyPlayer)).playerX,
      closeTo(-0.1, 1e-9),
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(
      tester.widget<MyPlayer>(find.byType(MyPlayer)).playerX,
      closeTo(0.0, 1e-9),
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    expect(
      tester.widget<MyMissile>(find.byType(MyMissile)).missileHeight,
      greaterThan(10),
    );
  });

  testWidgets('MyBall renders in arena and moves/bounces over timer ticks', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BubbleTroubleApp());

    final initialBall = tester.widget<MyBall>(find.byType(MyBall));
    expect(initialBall.ballX, 0.6);
    expect(initialBall.ballY, 1.0);
    expect(initialBall.diameter, BallSize.large.diameter);

    await tester.pump(const Duration(milliseconds: 100));

    final movedBall = tester.widget<MyBall>(find.byType(MyBall));
    expect(movedBall.ballX, lessThan(0.6));
    expect(movedBall.ballY, lessThan(1.0));
  });

  testWidgets('Missile-to-ball collision splits large ball into 2 medium balls and adds 100 score', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BubbleTroubleApp());

    expect(find.text('Level 1'), findsOneWidget);
    expect(find.text('Score: 0'), findsOneWidget);
    expect(find.text('Lives: 3'), findsOneWidget);

    // Move player to 0.5 so missile aligns under the large ball moving left from 0.6.
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byIcon(Icons.arrow_forward));
    }
    await tester.pump();

    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pump();

    // Advance enough ticks for missile to reach ballY and split the large ball.
    await tester.pump(const Duration(milliseconds: 240));

    final balls = tester.widgetList<MyBall>(find.byType(MyBall)).toList();
    expect(balls, hasLength(2));
    expect(balls[0].diameter, BallSize.medium.diameter);
    expect(balls[1].diameter, BallSize.medium.diameter);
    expect(find.text('Score: 100'), findsOneWidget);
    expect(tester.widget<MyMissile>(find.byType(MyMissile)).missileHeight, 10.0);
  });

  testWidgets('Clearing all balls advances Level 1 to Level 2', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BubbleTroubleApp());

    expect(find.text('Level 1'), findsOneWidget);

    for (var shot = 0; shot < 40; shot++) {
      if (find.text('Level 2').evaluate().isNotEmpty) {
        break;
      }
      if (find.byType(AlertDialog).evaluate().isNotEmpty) {
        fail('Game Over triggered unexpectedly while clearing Level 1');
      }

      var targetBall = tester.widgetList<MyBall>(find.byType(MyBall)).first;
      for (var waitTick = 0;
          waitTick < 100 && (targetBall.ballY >= 0.85 || targetBall.ballY < 0.2);
          waitTick++) {
        await tester.pump(const Duration(milliseconds: 20));
        if (find.text('Level 2').evaluate().isNotEmpty ||
            find.byType(AlertDialog).evaluate().isNotEmpty) {
          break;
        }
        targetBall = tester.widgetList<MyBall>(find.byType(MyBall)).first;
      }
      if (find.text('Level 2').evaluate().isNotEmpty ||
          find.byType(AlertDialog).evaluate().isNotEmpty) {
        break;
      }

      var currentPlayerX = tester.widget<MyPlayer>(find.byType(MyPlayer)).playerX;
      for (var step = 0;
          step < 25 && (targetBall.ballX - currentPlayerX).abs() > 0.06;
          step++) {
        if (targetBall.ballX < currentPlayerX) {
          await tester.tap(find.byIcon(Icons.arrow_back));
        } else {
          await tester.tap(find.byIcon(Icons.arrow_forward));
        }
        await tester.pump();
        currentPlayerX = tester.widget<MyPlayer>(find.byType(MyPlayer)).playerX;
      }

      await tester.tap(find.byIcon(Icons.arrow_upward));
      await tester.pump();

      // Step away while missileX is locked so split children don't land on player.
      if (currentPlayerX > -0.8) {
        await tester.tap(find.byIcon(Icons.arrow_back));
      } else {
        await tester.tap(find.byIcon(Icons.arrow_forward));
      }
      await tester.pump();

      for (var tick = 0; tick < 50; tick++) {
        await tester.pump(const Duration(milliseconds: 20));
        if (find.text('Level 2').evaluate().isNotEmpty ||
            find.byType(AlertDialog).evaluate().isNotEmpty) {
          break;
        }
        if (tester.widget<MyMissile>(find.byType(MyMissile)).missileHeight ==
            10.0) {
          break;
        }
      }
    }

    expect(find.text('Level 2'), findsOneWidget);
    expect(find.byType(MyBall), findsNWidgets(2));
  });

  testWidgets('Losing all 3 lives triggers Game Over and Play Again resets cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BubbleTroubleApp());

    // Lose all 3 lives: move player to -0.7 where the large ball lands at ~5140ms.
    for (var life = 3; life > 0; life--) {
      expect(find.text('Lives: $life'), findsOneWidget);
      for (var i = 0; i < 7; i++) {
        await tester.tap(find.byIcon(Icons.arrow_back));
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 5200));
    }

    expect(find.text('Lives: 0'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Game Over'), findsOneWidget);
    expect(find.text('Play Again'), findsOneWidget);

    await tester.tap(find.text('Play Again'));
    await tester.pump();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Level 1'), findsOneWidget);
    expect(find.text('Score: 0'), findsOneWidget);
    expect(find.text('Lives: 3'), findsOneWidget);
    expect(tester.widget<MyPlayer>(find.byType(MyPlayer)).playerX, 0.0);
    final resetBall = tester.widget<MyBall>(find.byType(MyBall));
    expect(resetBall.ballX, 0.6);
    expect(resetBall.ballY, 1.0);
  });
}
