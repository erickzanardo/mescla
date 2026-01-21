import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:mescla/mescla.dart';

PositionComponent _itemBuilder(String item, double cellSize) {
  switch (item) {
    case 'small_circle':
      return CircleComponent(
        radius: cellSize / 4,
        paint: Paint()..color = Colors.blue,
      );
    case 'mid_circle':
      return CircleComponent(
        radius: cellSize / 2.8,
        paint: Paint()..color = Colors.blue,
      );
    case 'big_circle':
      return CircleComponent(
        radius: cellSize / 2,
        paint: Paint()..color = Colors.blue,
      );
    case 'small_square':
      return RectangleComponent(
        paint: Paint()..color = Colors.orange,
        size: Vector2.all(cellSize / 2),
      );
    case 'mid_square':
      return RectangleComponent(
        paint: Paint()..color = Colors.orange,
        size: Vector2.all(cellSize / 1.4),
      );
    case 'big_square':
      return RectangleComponent(
        paint: Paint()..color = Colors.orange,
        size: Vector2.all(cellSize),
      );
    default:
      throw ArgumentError('Unknown item type: $item');
  }
}

PositionComponent _recticleBuilder(double cellSize) {
  return RectangleComponent(
    size: Vector2.all(cellSize),
    paint: Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0,
  );
}

PositionComponent _backgroundBuilder(double cellSize, Vector2 size) {
  final children = <RectangleComponent>[];

  // Create a checkered background
  for (var y = 0; y < size.y ~/ cellSize; y++) {
    for (var x = 0; x < size.x ~/ cellSize; x++) {
      if ((y.isEven && x.isOdd) || (y.isOdd && x.isEven)) {
        children.add(
          RectangleComponent(
            size: Vector2.all(cellSize),
            position: Vector2(x * cellSize, y * cellSize),
            paint: Paint()..color = Colors.grey.shade400,
          ),
        );
      }
    }
  }

  return RectangleComponent(
    paint: Paint()..color = Colors.grey.shade200,
    size: size,
    children: children,
  );
}

MesclaMergeEventResult<String> _onMergeAttempt(
  MesclaMergeAttempt<String> event,
) {
  if (event.source == 'small_circle' && event.target == 'small_circle') {
    return const MesclaMergeEventSuccess(result: 'mid_circle');
  }
  if (event.source == 'mid_circle' && event.target == 'mid_circle') {
    return const MesclaMergeEventSuccess(result: 'big_circle');
  }
  if (event.source == 'small_square' && event.target == 'small_square') {
    return const MesclaMergeEventSuccess(result: 'mid_square');
  }
  if (event.source == 'mid_square' && event.target == 'mid_square') {
    return const MesclaMergeEventSuccess(result: 'big_square');
  }
  return const MesclaMergeEventSwap();
}

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  String? currentSelection;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(child: Text('Selected: ${currentSelection ?? 'None'}')),
              SizedBox(
                width: 280,
                height: 360,
                child: GameWidget.controlled(
                  gameFactory: () => Mescla<String>(
                    boardWidth: 7,
                    boardHeight: 9,
                    onMergeAttempt: _onMergeAttempt,
                    itemBuilder: _itemBuilder,
                    backgroundBuilder: _backgroundBuilder,
                    selectionReticleBuilder: _recticleBuilder,
                    onSelection:
                        ({
                          required String item,
                          required (int, int) coordinate,
                          required bool selected,
                        }) {
                          setState(() {
                            currentSelection = item;
                          });
                        },
                    onUnselect: () {
                      setState(() {
                        currentSelection = null;
                      });
                    },
                    initialItems: {
                      (0, 0): 'small_circle',
                      (1, 1): 'small_circle',
                      (2, 2): 'small_square',
                      (0, 6): 'small_circle',
                      (1, 7): 'small_circle',
                      (6, 4): 'small_square',
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  runApp(const App());
}
