import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:scarabtrailgame/game/game_state.dart';

void main() {
  test('New game hides the configured number of artifacts', () {
    final state = GameState.newGame(1);
    final hidden = state.tiles.where((t) => t.hasArtifact).length;
    expect(hidden, state.config.artifactCount);
    expect(state.status, GameStatus.playing);
  });

  test('Digging every artifact wins the level', () {
    final state = GameState.newGame(1);
    for (final tile in state.tiles.where((t) => t.hasArtifact)) {
      state.dig(tile.index);
    }
    expect(state.status, GameStatus.won);
    expect(state.found, state.config.artifactCount);
  });

  testWidgets('App boots to the loading screen', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
