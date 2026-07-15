import 'package:flutter/material.dart';

import '../app_assets.dart';
import '../game/artifacts.dart';
import '../storage.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final collected = GameStorage.instance.collection;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(AppAssets.backgrounds[1], fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _header(context, collected.length),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: Artifacts.all.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.82,
                    ),
                    itemBuilder: (context, i) {
                      final artifact = Artifacts.all[i];
                      final found = collected.contains(artifact.id);
                      return _card(artifact, found);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded,
                color: Color(AppColors.sandLight)),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const Text(
            'Collection',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(AppColors.gold),
            ),
          ),
          const Spacer(),
          Text(
            '$count/${Artifacts.all.length}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(AppColors.sandLight),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(Artifact artifact, bool found) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: found
              ? const Color(AppColors.gold)
              : const Color(AppColors.brown),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: ColorFiltered(
                colorFilter: found
                    ? const ColorFilter.mode(
                        Colors.transparent, BlendMode.multiply)
                    : const ColorFilter.matrix([
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0, 0, 0, 1, 0,
                      ]),
                child: Opacity(
                  opacity: found ? 1 : 0.35,
                  child: Image.asset(artifact.asset, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12, left: 6, right: 6),
            child: Text(
              found ? artifact.name : '???',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: found
                    ? const Color(AppColors.sandLight)
                    : const Color(AppColors.brown),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
