import 'dart:async';

import 'package:flutter/material.dart';

import '../app_assets.dart';
import '../main.dart';
import 'menu_screen.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;
  Timer? _dotsTimer;
  int _dots = 0;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    // Loading screen is the only place both orientations are allowed.
    allowAllOrientations();

    // Total time well under the 10 second budget.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    );

    // Staged fill: several rises with short plateaus, always ending at 1.0.
    _progress = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.20), weight: 14),
      TweenSequenceItem(tween: ConstantTween(0.20), weight: 7),
      TweenSequenceItem(tween: Tween(begin: 0.20, end: 0.45), weight: 16),
      TweenSequenceItem(tween: ConstantTween(0.45), weight: 7),
      TweenSequenceItem(tween: Tween(begin: 0.45, end: 0.70), weight: 16),
      TweenSequenceItem(tween: ConstantTween(0.70), weight: 6),
      TweenSequenceItem(tween: Tween(begin: 0.70, end: 0.90), weight: 14),
      TweenSequenceItem(tween: ConstantTween(0.90), weight: 5),
      TweenSequenceItem(tween: Tween(begin: 0.90, end: 1.0), weight: 15),
    ]).animate(_controller);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _goToMenu();
      }
    });

    _dotsTimer = Timer.periodic(const Duration(milliseconds: 380), (_) {
      if (!mounted) return;
      setState(() => _dots = (_dots + 1) % 4);
    });

    _controller.forward();
  }

  Future<void> _goToMenu() async {
    if (_navigated) return;
    _navigated = true;
    await lockPortrait();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, _, _) => const MenuScreen(),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _dotsTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppColors.brownDark),
      body: OrientationBuilder(
        builder: (context, orientation) {
          final isPortrait = orientation == Orientation.portrait;
          final bg = isPortrait
              ? AppAssets.verticalLoading
              : AppAssets.horizontalLoading;

          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(bg, fit: BoxFit.cover),
              // Soft gradient so the bar area is always readable.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: isPortrait ? 0.35 : 0.15),
                    ],
                  ),
                ),
              ),
              isPortrait
                  ? _buildPortrait(context)
                  : _buildLandscape(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPortrait(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Align(
      alignment: const Alignment(0, 0.62),
      child: AnimatedBuilder(
        animation: _progress,
        builder: (context, _) => _LoadingBlock(
          progress: _progress.value,
          dots: _dots,
          barWidth: width * 0.78,
          barHeight: 26,
          fontScale: 1.0,
        ),
      ),
    );
  }

  Widget _buildLandscape(BuildContext context) {
    final size = MediaQuery.of(context).size;
    // Wider bar, pushed into the lower-third of the landscape artwork.
    return Align(
      alignment: const Alignment(0, 0.78),
      child: AnimatedBuilder(
        animation: _progress,
        builder: (context, _) => _LoadingBlock(
          progress: _progress.value,
          dots: _dots,
          barWidth: size.width * 0.62,
          barHeight: 28,
          fontScale: 1.0,
        ),
      ),
    );
  }
}

/// Reusable "Loading..." label + horizontal progress bar + percent block.
class _LoadingBlock extends StatelessWidget {
  final double progress;
  final int dots;
  final double barWidth;
  final double barHeight;
  final double fontScale;

  const _LoadingBlock({
    required this.progress,
    required this.dots,
    required this.barWidth,
    required this.barHeight,
    required this.fontScale,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round().clamp(0, 100);
    final label = 'Loading${'.' * dots}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label ABOVE the bar.
        SizedBox(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24 * fontScale,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              color: const Color(AppColors.sandLight),
              shadows: const [
                Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 2)),
              ],
            ),
          ),
        ),
        SizedBox(height: 12 * fontScale),
        // Horizontal bar filling left -> right.
        _ProgressBar(
          progress: progress,
          width: barWidth,
          height: barHeight,
        ),
        SizedBox(height: 10 * fontScale),
        // Percent BELOW the bar.
        Text(
          '$percent%',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20 * fontScale,
            fontWeight: FontWeight.w700,
            color: const Color(AppColors.gold),
            shadows: const [
              Shadow(color: Colors.black87, blurRadius: 5, offset: Offset(0, 2)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double progress;
  final double width;
  final double height;

  const _ProgressBar({
    required this.progress,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: radius,
        border: Border.all(
          color: const Color(AppColors.goldDeep),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(AppColors.goldDeep),
                    Color(AppColors.gold),
                    Color(AppColors.sandLight),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
