import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:mescla/mescla.dart';

/// @{template mescla_view}
/// A widget that displays a merge game board using the Mescla package.
/// It adapts to the available space while maintaining the aspect ratio of the
/// board.
/// @{endtemplate}
class MesclaView<T> extends StatelessWidget {
  /// @{macro mescla_view}
  const MesclaView({
    required this.boardWidth,
    required this.boardHeight,
    required this.onMergeAttempt,
    required this.itemBuilder,
    required this.selectionReticleBuilder,
    this.backgroundBuilder,
    this.onSelection,
    this.onUnselect,
    this.initialItems = const {},
    this.gameBackgroundColor,
    this.controller,
    super.key,
  });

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

  /// The initial items to populate the board with
  final Map<(int, int), T> initialItems;

  /// The background color of the game
  final Color? gameBackgroundColor;

  /// The controller, if any, of this game instance
  final MesclaController<T>? controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cellWidth = constraints.maxWidth / boardWidth;
          final cellHeight = constraints.maxHeight / boardHeight;

          final cellSize = math.min(cellWidth, cellHeight);

          final boardSize = Vector2(
            boardWidth * cellSize,
            boardHeight * cellSize,
          );

          return Center(
            child: SizedBox(
              width: boardSize.x,
              height: boardSize.y,
              child: GameWidget.controlled(
                gameFactory: () => Mescla<T>(
                  gameBackgroundColor: Colors.transparent,
                  boardWidth: boardWidth,
                  boardHeight: boardHeight,
                  initialItems: initialItems,
                  backgroundBuilder: backgroundBuilder,
                  onMergeAttempt: onMergeAttempt,
                  selectionReticleBuilder: selectionReticleBuilder,
                  itemBuilder: itemBuilder,
                  controller: controller,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
