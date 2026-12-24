import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/lumen_theme.dart';
import '../widgets/common.dart';
import '../state/game_store.dart';
import '../game/levels.dart';
import '../models/models.dart';

const _ink = Color(0xFF17143A);
const _muted = Color(0xFF77738F);
const _violet = Color(0xFF6C4DFF);
const _cyan = Color(0xFF12B8D6);
const _amber = Color(0xFFF5A623);
const _rose = Color(0xFFFF5C8A);
const _mint = Color(0xFF17B897);

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.onPlayLevel,
    required this.onNavigate,
  });

  final GameStore store;
  final void Function(LevelDef) onPlayLevel;
  final void Function(int) onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _prismController;

  @override
  void initState() {
    super.initState();
    _prismController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
  }

  @override
  void dispose() {
    _prismController.dispose();
    super.dispose();
  }

  LevelDef _nextLevel() {
    for (final level in kLevels) {
      final stars = widget.store.profile.levelStars[level.id] ?? 0;
      if (stars == 0 && widget.store.isLevelUnlocked(level.id)) return level;
    }
    for (final level in kLevels.reversed) {
      if (widget.store.isLevelUnlocked(level.id)) return level;
    }
    return kLevels.first;
  }

  Future<void> _claimReward() async {
    if (!widget.store.dailyAvailable) return;
    try {
      await widget.store.claimDaily();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('+120 coins claimed'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not claim reward. Try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final profile = store.profile;
        final name = profile.name.trim();
        final initial = name.isEmpty ? 'L' : name.substring(0, 1).toUpperCase();
        final next = _nextLevel();
        final cleared = kLevels
            .where((l) => (profile.levelStars[l.id] ?? 0) > 0)
            .length;
        final online = store.backendOnline;

        return LumenBackground(
          child: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(store, name, initial, online),
                  const SizedBox(height: 16),
                  FadeSlideIn(
                    delayMs: 70,
                    child: _hero(next),
                  ),
                  const SizedBox(height: 16),
                  FadeSlideIn(
                    delayMs: 140,
                    child: Row(
                      children: [
                        Expanded(
                          child: _statCard(
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                children: [
                                  StarRow(
                                    stars: math.min(3, store.totalStars),
                                    size: 9,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '${store.totalStars}/24',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: _ink,
                                      height: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            'Total stars',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _statCard(
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: AnimatedCounter(
                                value: store.totalScore,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: _ink,
                                  height: 1.0,
                                ),
                              ),
                            ),
                            'Total score',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _statCard(
                            Text(
                              '$cleared',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: _ink,
                                height: 1.0,
                              ),
                            ),
                            'Cleared',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeSlideIn(
                    delayMs: 210,
                    child: _dailyCard(store),
                  ),
                  const SizedBox(height: 16),
                  FadeSlideIn(
                    delayMs: 280,
                    child: _continueCard(next),
                  ),
                  const SizedBox(height: 18),
                  FadeSlideIn(
                    delayMs: 340,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final w = (constraints.maxWidth - 12) / 2;
                        final items = [
                          _menuCard('Shop', 'Skins & boosts',
                              Icons.storefront_rounded, _violet, 2),
                          _menuCard('Leaderboard', 'Top light keepers',
                              Icons.emoji_events_rounded, _amber, 3),
                          _menuCard('Achievements', 'Badges & milestones',
                              Icons.military_tech_rounded, _rose, 4),
                          _menuCard('Settings', 'Sound, haptics & more',
                              Icons.tune_rounded, _cyan, 5),
                        ];
                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            for (var i = 0; i < items.length; i++)
                              FadeSlideIn(
                                delayMs: 380 + i * 80,
                                child: SizedBox(width: w, child: items[i]),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _header(
    GameStore store,
    String name,
    String initial,
    bool online,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [_violet, _cyan],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: _violet.withValues(alpha: .30),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome back',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    name.isEmpty ? 'Light Keeper' : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: _ink,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _statusPill(online),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            CurrencyPill(
              icon: Icons.monetization_on,
              amount: store.profile.coins,
              color: _amber,
            ),
            const SizedBox(width: 8),
            CurrencyPill(
              icon: Icons.diamond,
              amount: store.profile.gems,
              color: _cyan,
            ),
          ],
        ),
      ],
    );
  }

  Widget _statusPill(bool online) {
    final color = online ? _mint : _amber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .78),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _ink.withValues(alpha: .06)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: .45), blurRadius: 6),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            online ? 'Local backend online' : 'Offline mode',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: _muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero(LevelDef next) {
    return Container(
      decoration: BoxDecoration(
        gradient: LumenColors.heroGradient,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: _violet.withValues(alpha: .25),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            Positioned(top: -70, right: -50, child: _glow(210)),
            Positioned(bottom: -80, left: -40, child: _glow(230)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
              child: Column(
                children: [
                  SizedBox(
                    width: 126,
                    height: 126,
                    child: AnimatedBuilder(
                      animation: _prismController,
                      builder: (context, _) {
                        final t = _prismController.value;
                        return Transform.translate(
                          offset: Offset(0, math.sin(t * math.pi * 2) * 6),
                          child: CustomPaint(
                            painter: _PrismPainter(t),
                            size: const Size(126, 126),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'LUMEN',
                    style: TextStyle(
                      color: const Color(0xFF241B4D),
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 7,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Prism Arena',
                    style: TextStyle(
                      color: _violet,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Collect the light. Dodge the shards.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _ink.withValues(alpha: .65),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .94),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .10),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: PrismButton(
                              label: 'Play',
                              icon: Icons.play_arrow_rounded,
                              onTap: () => widget.onPlayLevel(next),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            flex: 2,
                            child: GhostButton(
                              label: 'Levels',
                              icon: Icons.grid_view_rounded,
                              onTap: () => widget.onNavigate(1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glow(double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              Colors.white.withValues(alpha: .20),
              Colors.white.withValues(alpha: 0),
            ],
          ),
        ),
      );

  Widget _statCard(Widget value, String label) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 26,
            child: Align(alignment: Alignment.centerLeft, child: value),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: _muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dailyCard(GameStore store) {
    final available = store.dailyAvailable;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const IconBadge(
                icon: Icons.card_giftcard_rounded,
                color: _amber,
                size: 46,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Daily Light Reward',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.monetization_on,
                          size: 14,
                          color: _amber,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '+120 coins',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: _ink.withValues(alpha: .72),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Opacity(
            opacity: available ? 1 : .55,
            child: AbsorbPointer(
              absorbing: !available,
              child: PrismButton(
                label: available ? 'Claim' : 'Claimed today',
                icon: available
                    ? Icons.redeem_rounded
                    : Icons.check_circle_rounded,
                onTap: _claimReward,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _continueCard(LevelDef next) {
    final stars = math.min(
      3,
      math.max(0, widget.store.profile.levelStars[next.id] ?? 0),
    );
    return GlassCard(
      padding: const EdgeInsets.all(16),
      onTap: () => widget.onPlayLevel(next),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CONTINUE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: _violet,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  next.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  next.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: _muted,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _chip(Icons.flag_rounded, 'Target ${next.targetPrisms} prisms', _violet),
                    _chip(Icons.timer_outlined, '${next.timeSeconds}s', _cyan),
                    _chip(Icons.auto_awesome_rounded, '${next.shardCount} shards', _amber),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ProgressRing(
            progress: stars / 3,
            size: 54,
            color: _violet,
            child: Text(
              '$stars/3',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: _ink.withValues(alpha: .82),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    int tab,
  ) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      onTap: () => widget.onNavigate(tab),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon: icon, color: color, size: 42),
          const SizedBox(height: 12),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: _muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrismPainter extends CustomPainter {
  _PrismPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;

    final halo = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: .35),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, halo);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(t * math.pi * 2);
    final ringRect = Rect.fromCircle(center: Offset.zero, radius: radius * .74);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: .95),
          const Color(0xFFFFE7A8).withValues(alpha: .95),
          const Color(0xFF8FF3FF).withValues(alpha: .90),
          Colors.white.withValues(alpha: 0),
        ],
        stops: const [0, .22, .45, .70, 1],
      ).createShader(ringRect);
    canvas.drawArc(ringRect, 0, math.pi * 1.55, false, ringPaint);
    canvas.drawCircle(
      Offset(0, -radius * .74),
      4.5,
      Paint()..color = Colors.white,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.sin(t * math.pi * 2) * .22);
    final d = radius * .48;
    final prism = Path()
      ..moveTo(0, -d)
      ..lineTo(d * .72, -d * .08)
      ..lineTo(0, d)
      ..lineTo(-d * .72, -d * .08)
      ..close();
    final fill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFFFF), Color(0xFFE9DCFF), Color(0xFF9BEFFF)],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: d));
    canvas.drawPath(prism, fill);
    final facet = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = Colors.white.withValues(alpha: .85);
    canvas.drawLine(Offset(0, -d), Offset(0, d), facet);
    canvas.drawLine(Offset(-d * .72, -d * .08), Offset(d * .72, -d * .08), facet);
    canvas.drawPath(
      prism,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: .9),
    );
    canvas.drawLine(
      Offset(-d * .26, -d * .42),
      Offset(-d * .05, -d * .68),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PrismPainter oldDelegate) =>
      oldDelegate.t != t;
}
