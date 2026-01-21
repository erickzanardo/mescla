import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mescla/mescla.dart';

void main() {
  group('MesclaView', () {
    testWidgets('renders', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: MesclaView<String>(
                boardWidth: 10,
                boardHeight: 10,
                onMergeAttempt: (_) {
                  return const MesclaMergeEventFailure();
                },
                itemBuilder: (item, cellSize) => PositionComponent(),
                selectionReticleBuilder: (size) => PositionComponent(),
              ),
            ),
          ),
        ),
      );
    });
  });
}
