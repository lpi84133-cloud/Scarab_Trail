import 'package:flutter/material.dart';

import '../app_assets.dart';
import '../game/artifacts.dart';
import '../game/game_state.dart';
import '../storage.dart';
import '../widgets/egypt_button.dart';

class GameScreen extends StatefulWidget {
  final int startLevel;
  const GameScreen({super.key, required this.startLevel});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameState _state;
  late int _level;
  int _levelStartScore = 0;
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    _level = widget.startLevel;
    _startLevel(_level, carried: 0);
  }

  void _startLevel(int level, {required int carried}) {
    _level = level;
    _levelStartScore = carried;
    _state = GameState.newGame(level, carriedScore: carried);
  }

  Future<void> _onDig(int index) async {
    if (_state.status != GameStatus.playing) return;
    final tile = _state.tiles[index];
    if (tile.revealed) return;

    final artifact = _state.dig(index);
    setState(() {});

    if (artifact != null) {
      await GameStorage.instance.addToCollection(artifact.id);
    }
    await GameStorage.instance.setBestScore(_state.score);

    if (_state.status == GameStatus.won) {
      await GameStorage.instance
          .setCurrentLevel((_level + 1).clamp(1, 9999));
      _showEndDialog(won: true);
    } else if (_state.status == GameStatus.lost) {
      _showEndDialog(won: false);
    }
  }

  void _showEndDialog({required bool won}) {
    if (_dialogOpen) return;
    _dialogOpen = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 32),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(AppColors.brown), Color(AppColors.brownDark)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(AppColors.gold), width: 3),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  won ? Artifacts.byId('scarab').asset : AppAssets.emptyReveal,
                  width: 90,
                  height: 90,
                ),
                const SizedBox(height: 12),
                Text(
                  won ? 'Level Complete!' : 'Out of Digs',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Color(AppColors.gold),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  won
                      ? 'You uncovered every artifact.'
                      : 'The sands kept their secrets this time.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(AppColors.sandLight),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Score: ${_state.score}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                EgyptButton(
                  label: won ? 'NEXT LEVEL' : 'RETRY',
                  icon: won
                      ? Icons.arrow_forward_rounded
                      : Icons.refresh_rounded,
                  primary: true,
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    _dialogOpen = false;
                    setState(() {
                      if (won) {
                        _startLevel(_level + 1, carried: _state.score);
                      } else {
                        _startLevel(_level, carried: _levelStartScore);
                      }
                    });
                  },
                ),
                const SizedBox(height: 10),
                EgyptButton(
                  label: 'MENU',
                  icon: Icons.home_rounded,
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    _dialogOpen = false;
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.backgroundForLevel(_level),
            fit: BoxFit.cover,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.35),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _topBar(),
                Expanded(child: _board()),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Column(
        children: [
          Row(
            children: [
              _iconButton(Icons.arrow_back_rounded,
                  () => Navigator.of(context).pop()),
              const Spacer(),
              _statChip('LEVEL', '$_level'),
              const SizedBox(width: 8),
              _statChip('BEST', '${GameStorage.instance.bestScore}'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _panel(
                Icons.travel_explore_rounded,
                'Found',
                '${_state.found}/${_state.totalArtifacts}',
              ),
              _panel(
                Icons.back_hand_rounded,
                'Digs left',
                '${_state.missesLeft}',
              ),
              _panelImage(
                AppAssets.coin,
                'Score',
                '${_state.score}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _board() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cols = _state.config.columns;
          final rows = _state.config.rows;
          const spacing = 6.0;

          final cellW = (constraints.maxWidth - spacing * (cols - 1)) / cols;
          final cellH = (constraints.maxHeight - spacing * (rows - 1)) / rows;
          final cell = cellW < cellH ? cellW : cellH;

          final boardW = cell * cols + spacing * (cols - 1);
          final boardH = cell * rows + spacing * (rows - 1);

          return Center(
            child: SizedBox(
              width: boardW,
              height: boardH,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _state.tiles.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: spacing,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, i) => _TileView(
                  tile: _state.tiles[i],
                  onTap: () => _onDig(i),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _iconButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.black.withValues(alpha: 0.4),
      shape: const CircleBorder(
        side: BorderSide(color: Color(AppColors.gold), width: 1.5),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: const Color(AppColors.sandLight), size: 22),
        ),
      ),
    );
  }

  Widget _statChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(AppColors.gold), width: 1.2),
      ),
      child: Text(
        '$label $value',
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Color(AppColors.sandLight),
        ),
      ),
    );
  }

  Widget _panel(IconData icon, String label, String value) {
    return _panelBase(
      Icon(icon, color: const Color(AppColors.gold), size: 22),
      label,
      value,
    );
  }

  Widget _panelImage(String asset, String label, String value) {
    return _panelBase(
      Image.asset(asset, width: 22, height: 22),
      label,
      value,
    );
  }

  Widget _panelBase(Widget leading, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(AppColors.goldDeep), width: 1.2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Color(AppColors.sandLight),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Single board tile with a reveal animation.
class _TileView extends StatelessWidget {
  final Tile tile;
  final VoidCallback onTap;

  const _TileView({required this.tile, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: tile.revealed ? null : onTap,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        transitionBuilder: (child, anim) => ScaleTransition(
          scale: anim,
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: tile.revealed
            ? _revealed(key: const ValueKey('open'))
            : Image.asset(
                AppAssets.coveredTile,
                key: const ValueKey('covered'),
                fit: BoxFit.contain,
              ),
      ),
    );
  }

  Widget _revealed({Key? key}) {
    return Stack(
      key: key,
      fit: StackFit.expand,
      children: [
        Image.asset(AppAssets.openTile, fit: BoxFit.contain),
        Padding(
          padding: const EdgeInsets.all(9),
          child: tile.hasArtifact
              ? Image.asset(tile.artifact!.asset, fit: BoxFit.contain)
              : Opacity(
                  opacity: 0.85,
                  child: Image.asset(AppAssets.emptyReveal,
                      fit: BoxFit.contain),
                ),
        ),
      ],
    );
  }
}
