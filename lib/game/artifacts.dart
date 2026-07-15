/// Definition of a collectible ancient artifact.
class Artifact {
  final String id;
  final String name;
  final String asset;
  final int points;

  const Artifact({
    required this.id,
    required this.name,
    required this.asset,
    required this.points,
  });
}

/// All artifacts that can be hidden under the sand tiles.
class Artifacts {
  static const String _dir = 'assets';

  static const List<Artifact> all = [
    Artifact(
      id: 'scarab',
      name: 'Golden Scarab',
      asset: '$_dir/scarab_asset.webp',
      points: 100,
    ),
    Artifact(
      id: 'ankh',
      name: 'Ankh Amulet',
      asset: '$_dir/ankh_asset.webp',
      points: 80,
    ),
    Artifact(
      id: 'pharaoh',
      name: 'Pharaoh Mask',
      asset: '$_dir/pharaon_asset.webp',
      points: 120,
    ),
    Artifact(
      id: 'scroll',
      name: 'Ancient Scroll',
      asset: '$_dir/scroll_asset.webp',
      points: 60,
    ),
    Artifact(
      id: 'vase',
      name: 'Ceremonial Vase',
      asset: '$_dir/vase_asset.webp',
      points: 70,
    ),
    Artifact(
      id: 'amulet',
      name: 'Emerald Amulet',
      asset: '$_dir/green_amulet_asset.webp',
      points: 90,
    ),
  ];

  static Artifact byId(String id) => all.firstWhere((a) => a.id == id);
}
