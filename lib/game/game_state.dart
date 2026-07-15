import 'dart:math';

import 'artifacts.dart';

/// Configuration for a single level, derived from the level number.
class LevelConfig {
  final int level;
  final int columns;
  final int rows;
  final int artifactCount;
  final int allowedMisses;

  const LevelConfig({
    required this.level,
    required this.columns,
    required this.rows,
    required this.artifactCount,
    required this.allowedMisses,
  });

  int get totalTiles => columns * rows;

  factory LevelConfig.forLevel(int level) {
    // Grid grows slowly so it always stays comfortable in portrait.
    final columns = (4 + ((level - 1) ~/ 3)).clamp(4, 6);
    final rows = (4 + ((level - 1) ~/ 2)).clamp(4, 8);
    final total = columns * rows;

    // More artifacts each level, but never more than ~40% of the board.
    final artifacts = min(2 + level, (total * 0.4).floor());

    // Misses allowed shrink with progression to raise difficulty.
    final misses = max(3, 8 - (level ~/ 2));

    return LevelConfig(
      level: level,
      columns: columns,
      rows: rows,
      artifactCount: artifacts,
      allowedMisses: misses,
    );
  }
}

/// A single tile on the excavation board.
class Tile {
  final int index;
  final Artifact? artifact;
  bool revealed;

  Tile({required this.index, this.artifact, this.revealed = false});

  bool get hasArtifact => artifact != null;
}

enum GameStatus { playing, won, lost }

/// Holds the full mutable state of an in-progress game.
class GameState {
  final LevelConfig config;
  final List<Tile> tiles;

  int missesLeft;
  int found;
  int score;
  GameStatus status;

  GameState._({
    required this.config,
    required this.tiles,
    required this.missesLeft,
    required this.found,
    required this.score,
    required this.status,
  });

  int get totalArtifacts => config.artifactCount;

  factory GameState.newGame(int level, {int carriedScore = 0, Random? rng}) {
    final random = rng ?? Random();
    final config = LevelConfig.forLevel(level);

    final positions = List<int>.generate(config.totalTiles, (i) => i)
      ..shuffle(random);

    final artifactTiles = positions.take(config.artifactCount).toSet();

    final tiles = List<Tile>.generate(config.totalTiles, (i) {
      if (artifactTiles.contains(i)) {
        final artifact =
            Artifacts.all[random.nextInt(Artifacts.all.length)];
        return Tile(index: i, artifact: artifact);
      }
      return Tile(index: i);
    });

    return GameState._(
      config: config,
      tiles: tiles,
      missesLeft: config.allowedMisses,
      found: 0,
      score: carriedScore,
      status: GameStatus.playing,
    );
  }

  /// Reveals a tile. Returns the artifact found (if any).
  Artifact? dig(int index) {
    if (status != GameStatus.playing) return null;
    final tile = tiles[index];
    if (tile.revealed) return null;

    tile.revealed = true;

    if (tile.hasArtifact) {
      found++;
      score += tile.artifact!.points;
      if (found >= config.artifactCount) {
        status = GameStatus.won;
      }
      return tile.artifact;
    } else {
      missesLeft--;
      if (missesLeft <= 0) {
        status = GameStatus.lost;
      }
      return null;
    }
  }
}
