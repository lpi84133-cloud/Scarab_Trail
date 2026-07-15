import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_assets.dart';
import 'screens/loading_screen.dart';
import 'storage.dart';

/// Hides status bar AND navigation bar. Must be called after every navigation
/// event and whenever focus returns to the app, because Android resets this
/// flag after dialogs, WebView, system panels and route transitions.
Future<void> applyImmersiveMode() {
  return SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
}

/// Re-applies immersive mode on every push / pop / replace so the system bars
/// never sneak back in during in-app navigation.
class _ImmersiveRouteObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      applyImmersiveMode();

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      applyImmersiveMode();

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      applyImmersiveMode();

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      applyImmersiveMode();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await applyImmersiveMode();
  await GameStorage.instance.init();
  runApp(const ScarabTrailApp());
}

class ScarabTrailApp extends StatefulWidget {
  const ScarabTrailApp({super.key});

  @override
  State<ScarabTrailApp> createState() => _ScarabTrailAppState();
}

class _ScarabTrailAppState extends State<ScarabTrailApp>
    with WidgetsBindingObserver {
  final _routeObserver = _ImmersiveRouteObserver();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) applyImmersiveMode();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scarab Trail',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [_routeObserver],
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'sans-serif',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(AppColors.gold),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(AppColors.brownDark),
      ),
      home: const LoadingScreen(),
    );
  }
}

/// Locks the app to portrait. Used by every screen except the loading screen.
Future<void> lockPortrait() async {
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
}

/// Allows all orientations (loading screen only).
Future<void> allowAllOrientations() async {
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
}
