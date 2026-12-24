import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../screens/achievements_screen.dart';
import '../screens/game_screen.dart';
import '../screens/home_screen.dart';
import '../screens/leaderboard_screen.dart';
import '../screens/levels_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/shop_screen.dart';
import '../state/game_store.dart';
import '../theme/lumen_theme.dart';

const Color _violet = Color(0xFF7C4DFF);
const Color _violetSoft = Color(0x297C4DFF);

class LumenApp extends StatefulWidget {
  const LumenApp({super.key});

  @override
  State<LumenApp> createState() => _LumenAppState();
}

class _LumenAppState extends State<LumenApp> {
  final GameStore store = GameStore();
  int _index = 0;
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    store.init();
  }

  void _playLevel(LevelDef level) {
    _navKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(store: store, level: level),
      ),
    );
  }

  void _navigate(int i) {
    if (i == 4) {
      _navKey.currentState?.push(
        MaterialPageRoute<void>(
          builder: (_) => AchievementsScreen(store: store),
        ),
      );
      return;
    }
    setState(() {
      _index = i == 5 ? 4 : i;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navKey,
      title: 'LUMEN \u2014 Prism Arena',
      debugShowCheckedModeBanner: false,
      theme: LumenTheme.light(),
      home: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          if (!store.ready) {
            return const _SplashScreen();
          }
          return Scaffold(
            body: IndexedStack(
              index: _index,
              children: [
                HomeScreen(
                  store: store,
                  onPlayLevel: _playLevel,
                  onNavigate: _navigate,
                ),
                LevelsScreen(store: store, onPlayLevel: _playLevel),
                ShopScreen(store: store),
                LeaderboardScreen(store: store),
                SettingsScreen(store: store),
              ],
            ),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 18,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: (i) => _navigate(i == 4 ? 5 : i),
                indicatorColor: _violetSoft,
                backgroundColor: Colors.white,
                elevation: 0,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_rounded),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.grid_view_rounded),
                    label: 'Levels',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.storefront_rounded),
                    label: 'Shop',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.emoji_events_rounded),
                    label: 'Ranks',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_rounded),
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SplashScreen extends StatefulWidget {
  const _SplashScreen();

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double> curved =
        _controller.drive(CurveTween(curve: Curves.easeInOut));
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF6F3FF),
              Color(0xFFFFFFFF),
              Color(0xFFEDE7FF),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: Tween<double>(begin: 0.88, end: 1.08).animate(curved),
                child: RotationTransition(
                  turns: Tween<double>(begin: -0.04, end: 0.04).animate(curved),
                  child: const Icon(
                    Icons.diamond_rounded,
                    size: 76,
                    color: _violet,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'LUMEN',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 6,
                  color: Color(0xFF2A1A5E),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Prism Arena',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 2,
                  color: Color(0xFF7A7098),
                ),
              ),
              const SizedBox(height: 28),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(_violet),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
