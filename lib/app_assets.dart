/// Central registry of image assets and palette used across the app.
class AppAssets {
  static const String _dir = 'assets';

  // Branding & loading
  static const String gameName = '$_dir/Game_Name.webp';
  static const String verticalLoading = '$_dir/Vertical_Loading_Screen.webp';
  static const String horizontalLoading = '$_dir/Horizontal_Loading_Screen.webp';

  // Board tiles
  static const String coveredTile = '$_dir/inactive_platform_asset.webp';
  static const String openTile = '$_dir/active_platform_asset.webp';

  // Reveal fillers
  static const String emptyReveal = '$_dir/wreckage_asset.webp';
  static const String dust = '$_dir/desert_asset.webp';
  static const String coin = '$_dir/coin_sun_asset.webp';

  // Level backgrounds
  static const List<String> backgrounds = [
    '$_dir/bg1_asset.webp',
    '$_dir/bg2_asset.webp',
    '$_dir/bg3_asset.webp',
    '$_dir/bg4_asset.webp',
    '$_dir/bg5_asset.webp',
    '$_dir/bg6_asset.webp',
  ];

  static String backgroundForLevel(int level) {
    return backgrounds[(level - 1) % backgrounds.length];
  }
}

/// Palette inspired by the golden / desert Egyptian art style.
class AppColors {
  static const int sandLight = 0xFFF2D399;
  static const int sand = 0xFFE5A64B;
  static const int gold = 0xFFF6C445;
  static const int goldDeep = 0xFFC8871B;
  static const int brownDark = 0xFF3A2410;
  static const int brown = 0xFF5C3A18;
  static const int teal = 0xFF2FA7A0;
}
