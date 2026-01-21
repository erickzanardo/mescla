// Not required for test files
// ignore_for_file: prefer_const_constructors

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mescla/mescla.dart';
import 'package:mocktail/mocktail.dart';

class _MockDragUpdateEvent extends Mock implements DragUpdateEvent {}

class _MockDragEndEvent extends Mock implements DragEndEvent {}

void main() {
  group('Mescla', () {
    test('can be instantiated', () {
      expect(
        Mescla<String>(
          boardWidth: 10,
          boardHeight: 10,
          onMergeAttempt: (MesclaMergeAttempt<String> event) {
            return MesclaMergeEventSwap();
          },
          itemBuilder: (String item, double cellSize) {
            return PositionComponent();
          },
          selectionReticleBuilder: (double cellSize) {
            return PositionComponent();
          },
        ),
        isNotNull,
      );
    });
  });

  testWithGame(
    'loads',
    () {
      return Mescla<String>(
        boardWidth: 10,
        boardHeight: 10,
        onMergeAttempt: (MesclaMergeAttempt<String> event) {
          return MesclaMergeEventSwap();
        },
        itemBuilder: (String item, double cellSize) {
          return PositionComponent();
        },
        selectionReticleBuilder: (double cellSize) {
          return PositionComponent();
        },
      );
    },
    (game) async {
      expect(game.isLoaded, isTrue);
    },
  );

  testWithGame(
    'adds the initial items',
    () {
      return Mescla<String>(
        boardWidth: 10,
        boardHeight: 10,
        onMergeAttempt: (MesclaMergeAttempt<String> event) {
          return MesclaMergeEventSwap();
        },
        itemBuilder: (String item, double cellSize) {
          if (item == 'a') {
            return RectangleComponent();
          } else if (item == 'b') {
            return CircleComponent();
          }
          return PositionComponent();
        },
        initialItems: {
          (1, 1): 'a',
          (2, 1): 'a',
          (2, 2): 'b',
        },
        selectionReticleBuilder: (double cellSize) {
          return PositionComponent();
        },
      );
    },
    (game) async {
      await game.ready();
      final aComponents = game.descendants().whereType<RectangleComponent>();
      final bComponents = game.descendants().whereType<CircleComponent>();

      expect(aComponents, hasLength(2));
      expect(bComponents, hasLength(1));
    },
  );

  testWithGame(
    'drag one item into the other',
    () {
      return Mescla<String>(
        boardWidth: 4,
        boardHeight: 4,
        onMergeAttempt: (MesclaMergeAttempt<String> event) {
          if (event.source == 'a' && event.target == 'b') {
            return MesclaMergeEventSuccess(
              result: 'c',
            );
          }
          return MesclaMergeEventSwap();
        },
        itemBuilder: (String item, double cellSize) {
          if (item == 'a') {
            return RectangleComponent();
          } else if (item == 'b') {
            return CircleComponent();
          } else if (item == 'c') {
            return ClipComponent.circle();
          }
          return PositionComponent();
        },
        initialItems: {
          (1, 1): 'a',
          (2, 2): 'b',
        },
        selectionReticleBuilder: (double cellSize) {
          return PositionComponent();
        },
      );
    },
    (game) async {
      await game.ready();
      final aComponent =
          game.descendants().whereType<RectangleComponent>().first.parent!
              as MesclaItem<String>;

      final bComponent =
          game.descendants().whereType<CircleComponent>().first.parent!
              as MesclaItem<String>;

      final dragUpdateEvent = _MockDragUpdateEvent();
      when(() => dragUpdateEvent.localDelta).thenReturn(
        Vector2(
          bComponent.position.x - aComponent.position.x,
          bComponent.position.y - aComponent.position.y,
        ),
      );
      aComponent.onDragUpdate(dragUpdateEvent);

      final dragEndEvent = _MockDragEndEvent();
      aComponent.onDragEnd(dragEndEvent);

      await game.ready();

      final cComponents = game.descendants().whereType<ClipComponent>();

      expect(cComponents, hasLength(1));
    },
  );

  testWithGame(
    "don't merge when dragging back to the original position",
    () {
      return Mescla<String>(
        boardWidth: 4,
        boardHeight: 4,
        onMergeAttempt: (MesclaMergeAttempt<String> event) {
          if (event.source == 'a' && event.target == 'a') {
            return MesclaMergeEventSuccess(
              result: 'c',
            );
          }
          return MesclaMergeEventSwap();
        },
        itemBuilder: (String item, double cellSize) {
          if (item == 'a') {
            return RectangleComponent();
          } else if (item == 'b') {
            return CircleComponent();
          } else if (item == 'c') {
            return ClipComponent.circle();
          }
          return PositionComponent();
        },
        initialItems: {
          (1, 1): 'a',
          (2, 2): 'b',
        },
        selectionReticleBuilder: (double cellSize) {
          return PositionComponent();
        },
      );
    },
    (game) async {
      await game.ready();
      final aComponent =
          game.descendants().whereType<RectangleComponent>().first.parent!
              as MesclaItem<String>;

      var dragUpdateEvent = _MockDragUpdateEvent();
      when(() => dragUpdateEvent.localDelta).thenReturn(
        Vector2.all(100),
      );
      aComponent.onDragUpdate(dragUpdateEvent);

      dragUpdateEvent = _MockDragUpdateEvent();
      when(() => dragUpdateEvent.localDelta).thenReturn(
        Vector2.all(-100),
      );
      aComponent.onDragUpdate(dragUpdateEvent);

      final dragEndEvent = _MockDragEndEvent();
      aComponent.onDragEnd(dragEndEvent);

      await game.ready();

      final cComponents = game.descendants().whereType<ClipComponent>();

      expect(cComponents, hasLength(0));
      expect(aComponent.coordinate, equals((1, 1)));
    },
  );
}
