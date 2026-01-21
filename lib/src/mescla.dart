import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:mescla/mescla.dart';

/// {@template mescla_controller}
/// A controller class that allows events to be sent to the Mescla game.
/// {@endtemplate}
class MesclaController<T> {
  Mescla<T>? _game;

  /// Returns the game instance.
  ///
  /// Throws a [StateError] if the game is not attached to the controller.
  Mescla<T> get game {
    if (_game == null) {
      throw StateError('Game is not attached to the controller.');
    }
    return _game!;
  }
}

/// {@template mescla}
/// An opinionated toolkit to create merge games on Flame
/// {@endtemplate}
class Mescla<T> extends FlameGame {
  /// {@macro mescla}
  Mescla({
    required this.boardWidth,
    required this.boardHeight,
    required this.onMergeAttempt,
    required this.selectionReticleBuilder,
    required this.itemBuilder,
    this.onSelection,
    this.onUnselect,
    Map<(int, int), T> initialItems = const {},
    this.backgroundBuilder,
    this.gameBackgroundColor,
    this.controller,
  }) : _initialItems = initialItems;

  /// The width of the merge board
  final int boardWidth;

  /// The height of the merge board
  final int boardHeight;

  /// The function to call when a merge attempt is made
  final MesclaMergeEventResult<T> Function(MesclaMergeAttempt<T> event)
  onMergeAttempt;

  /// The function to build the item components
  final PositionComponent Function(T item, double cellSize) itemBuilder;

  /// A function to build the selection reticle component
  final PositionComponent Function(double cellSize) selectionReticleBuilder;

  /// An optional function to build a background component
  final PositionComponent Function(double cellSize, Vector2 size)?
  backgroundBuilder;

  /// A callback called when an item is selected
  ///
  /// - `item`: The item that was selected
  /// - `coordinate`: The coordinate of the item in the grid
  /// - `selected`: Whether the item is already selected or not
  final void Function({
    required T item,
    required (int, int) coordinate,
    required bool selected,
  })?
  onSelection;

  /// A callback called when an item is unselected
  final void Function()? onUnselect;

  final Map<(int, int), T> _initialItems;

  late double _cellSize;

  /// The background color of the game
  final Color? gameBackgroundColor;

  /// The controller, if any, of this game instance
  final MesclaController<T>? controller;

  late final _random = math.Random();

  /// Whether the game is disabled.
  bool disabled = false;

  /// Adds an item to a random coordinate on the board.
  ///
  /// If there are no spaces left, it returns false.
  bool addItemRandomCoordinate(T item) {
    final occupiedCoordinates = children.query<MesclaItem<T>>().map(
      (e) => e.coordinate,
    );

    final availableCoordinates = <(int, int)>[];
    for (var x = 0; x < boardWidth; x++) {
      for (var y = 0; y < boardHeight; y++) {
        final coord = (x, y);
        if (!occupiedCoordinates.contains(coord)) {
          availableCoordinates.add(coord);
        }
      }
    }

    if (availableCoordinates.isEmpty) {
      return false;
    }

    final randomIndex = _random.nextInt(availableCoordinates.length);
    final randomCoordinate = availableCoordinates[randomIndex];
    _addMesclaItem(item, randomCoordinate);

    return true;
  }

  void _calculateCellSize() {
    // Cells are square, so we take the smaller value.
    final cellWidth = size.x / boardWidth;
    final cellHeight = size.y / boardHeight;

    _cellSize = math.min(cellWidth, cellHeight);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _calculateCellSize();
  }

  @override
  FutureOr<void> onLoad() async {
    await super.onLoad();

    children.register<MesclaItem<T>>();

    _calculateCellSize();

    final background = backgroundBuilder?.call(_cellSize, size);
    if (background != null) {
      add(background);
    }

    for (final entry in _initialItems.entries) {
      final position = entry.key;
      final item = entry.value;

      _addMesclaItem(item, position);
    }
    controller?._game = this;
  }

  void _addMesclaItem(T item, (int, int) coordinate) {
    final component = itemBuilder(item, _cellSize)
      ..position = Vector2.all(_cellSize / 2)
      ..anchor = Anchor.center;

    final itemComponent = MesclaItem(
      item: item,
      coordinate: coordinate,
      position: Vector2(
        coordinate.$1 * _cellSize,
        coordinate.$2 * _cellSize,
      ),
      size: Vector2.all(_cellSize),
      children: [component],
    );
    add(itemComponent);
  }

  void _onDragEnded(MesclaItem<T> item) {
    final targetCoordinate = (
      (item.position.x / _cellSize).round(),
      (item.position.y / _cellSize).round(),
    );

    if (targetCoordinate == item.coordinate) {
      item.moveToCoordinate(targetCoordinate);
      return;
    }

    // Check if coordinate is out of bounds
    if (targetCoordinate.$1 < 0 ||
        targetCoordinate.$1 >= boardWidth ||
        targetCoordinate.$2 < 0 ||
        targetCoordinate.$2 >= boardHeight) {
      item.moveToCoordinate(item.coordinate);
      return;
    }

    final itemsAtPosition = children.query<MesclaItem<T>>().where(
      (otherItem) => otherItem.coordinate == targetCoordinate,
    );

    if (itemsAtPosition.isEmpty) {
      item.moveToCoordinate(targetCoordinate);
    } else {
      final itemAtTarget = itemsAtPosition.first;

      // If dropped on the same square, move to it just to fix the position
      if (itemAtTarget == item) item.moveToCoordinate(targetCoordinate);

      final mergeAttemptEvent = MesclaMergeAttempt(
        source: item.item,
        target: itemAtTarget.item,
        sourceCoordinate: item.coordinate,
        targetCoordinate: targetCoordinate,
      );

      // Check for the result
      final result = onMergeAttempt(mergeAttemptEvent);

      switch (result) {
        case MesclaMergeEventSwap():
          // Swap the items
          final c1 = item.coordinate;
          final c2 = itemAtTarget.coordinate;
          itemAtTarget.moveToCoordinate(c1);
          item.moveToCoordinate(c2);
        case MesclaMergeEventSuccess():
          _addMesclaItem(result.result, targetCoordinate);

          item.removeFromParent();
          itemAtTarget.removeFromParent();
        case MesclaMergeEventFailure():
          item.moveToCoordinate(item.coordinate);
      }
    }
  }

  @override
  Color backgroundColor() {
    return gameBackgroundColor ?? super.backgroundColor();
  }

  @override
  void onRemove() {
    controller?._game = null;
    super.onRemove();
  }
}

@visibleForTesting
/// {@template mescla_item}
/// A component representing an item in the Mescla game.
/// {@endtemplate}
class MesclaItem<T> extends PositionComponent
    with DragCallbacks, TapCallbacks, HasGameReference<Mescla<T>> {
  /// {@macro mescla_item}
  MesclaItem({
    required this.item,
    required this.coordinate,
    super.position,
    super.size,
    super.children,
  });

  /// The item
  final T item;

  /// Where the item is in the grid.
  (int, int) coordinate;

  bool _selected = false;

  /// Whether the item is selected.
  bool get selected => _selected;

  /// Sets the selection state of the item.
  set selected(bool value) {
    if (_selected == value) {
      if (value) {
        game.onSelection?.call(
          item: item,
          coordinate: coordinate,
          selected: _selected,
        );
      }
      return;
    }
    _selected = value;

    if (_selected) {
      game.children.query<MesclaItem<T>>().forEach((item) {
        if (item != this && item.selected) {
          item.selected = false;
        }
      });

      if (_selectionReticle == null) {
        add(
          _selectionReticle = game.selectionReticleBuilder(game._cellSize),
        );
        game.onSelection?.call(
          item: item,
          coordinate: coordinate,
          selected: _selected,
        );
      }
    } else {
      _selectionReticle?.removeFromParent();
      _selectionReticle = null;
      game.onUnselect?.call();
    }
  }

  Component? _selectionReticle;
  Component? _effect;

  @override
  void onDragStart(DragStartEvent event) {
    if (game.disabled) return;
    super.onDragStart(event);
    game.children.query<MesclaItem<T>>().forEach((item) {
      if (item.selected) {
        item.selected = false;
      }
    });
  }

  @override
  void onTapUp(TapUpEvent event) {
    if (game.disabled) return;
    if (_effect != null) return;
    selected = true;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (game.disabled) return;
    if (_effect != null) return;
    position.x += event.localDelta.x;
    position.y += event.localDelta.y;
  }

  @override
  void onDragEnd(DragEndEvent event) {
    if (game.disabled) return;
    super.onDragEnd(event);
    if (_effect != null) return;
    game._onDragEnded(this);
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    if (game.disabled) return;
    super.onDragCancel(event);
    if (_effect != null) return;
    game._onDragEnded(this);
  }

  /// Moves the item to the specified coordinate.
  void moveToCoordinate((int, int) targetCoordinate) {
    coordinate = targetCoordinate;

    add(
      _effect = MoveEffect.to(
        Vector2(
          targetCoordinate.$1 * game._cellSize,
          targetCoordinate.$2 * game._cellSize,
        ),
        CurvedEffectController(
          .6,
          Curves.easeOut,
        ),
        onComplete: () => _effect = null,
      ),
    );
  }
}
