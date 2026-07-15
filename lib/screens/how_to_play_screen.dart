import 'package:flutter/material.dart';

import '../app_assets.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  static const _steps = <_Step>[
    _Step(
      icon: Icons.grid_view_rounded,
      title: 'Explore the dig site',
      body:
          'Each level is a grid of ancient sand tiles. Hidden beneath some of '
          'them are lost Egyptian artifacts.',
    ),
    _Step(
      icon: Icons.touch_app_rounded,
      title: 'Tap to dig',
      body:
          'Tap a tile to excavate it. Find an artifact and it is added to '
          'your collection and score.',
    ),
    _Step(
      icon: Icons.back_hand_rounded,
      title: 'Mind your digs',
      body:
          'Empty tiles cost you a dig. Run out of digs before finding every '
          'artifact and the expedition ends.',
    ),
    _Step(
      icon: Icons.emoji_events_rounded,
      title: 'Progress deeper',
      body:
          'Uncover every artifact to complete the level. Each new level grows '
          'larger and more challenging.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(AppAssets.backgrounds[2], fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.65),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded,
                            color: Color(AppColors.sandLight)),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const Text(
                        'How to Play',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(AppColors.gold),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: _steps.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, i) => _stepCard(_steps[i]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepCard(_Step step) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(AppColors.gold), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(step.icon, color: const Color(AppColors.gold), size: 34),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(AppColors.sandLight),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  step.body,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Step {
  final IconData icon;
  final String title;
  final String body;
  const _Step({required this.icon, required this.title, required this.body});
}
