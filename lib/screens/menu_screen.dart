import 'package:flutter/material.dart';

import '../app_assets.dart';
import '../storage.dart';
import '../widgets/egypt_button.dart';
import 'collection_screen.dart';
import 'game_screen.dart';
import 'how_to_play_screen.dart';
import 'web_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  static const String _privacyAsset = 'assets/privacy_policy.html';
  static const String _supportAsset = 'assets/support.html';

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final storage = GameStorage.instance;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(AppAssets.backgrounds.first, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.35),
                  Colors.black.withValues(alpha: 0.70),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Expanded(
                    flex: 5,
                    child: Center(
                      child: Image.asset(
                        AppAssets.gameName,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  _bestScoreChip(storage.bestScore),
                  const SizedBox(height: 20),
                  Expanded(
                    flex: 6,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        EgyptButton(
                          label: 'PLAY',
                          icon: Icons.play_arrow_rounded,
                          primary: true,
                          onPressed: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => GameScreen(
                                  startLevel: storage.currentLevel,
                                ),
                              ),
                            );
                            _refresh();
                          },
                        ),
                        const SizedBox(height: 14),
                        EgyptButton(
                          label: 'COLLECTION',
                          icon: Icons.museum_rounded,
                          onPressed: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const CollectionScreen(),
                              ),
                            );
                            _refresh();
                          },
                        ),
                        const SizedBox(height: 14),
                        EgyptButton(
                          label: 'HOW TO PLAY',
                          icon: Icons.help_outline_rounded,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const HowToPlayScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: EgyptButton(
                                label: 'PRIVACY',
                                icon: Icons.privacy_tip_outlined,
                                onPressed: () => _openWeb(
                                  'Privacy Policy',
                                  _privacyAsset,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: EgyptButton(
                                label: 'SUPPORT',
                                icon: Icons.support_agent_rounded,
                                onPressed: () => _openWeb(
                                  'Support',
                                  _supportAsset,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openWeb(String title, String localAsset) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WebScreen(
          title: title,
          localAsset: localAsset,
        ),
      ),
    );
  }

  Widget _bestScoreChip(int best) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(AppColors.gold), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(AppAssets.coin, width: 24, height: 24),
          const SizedBox(width: 8),
          Text(
            'Best: $best',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(AppColors.sandLight),
            ),
          ),
        ],
      ),
    );
  }
}
