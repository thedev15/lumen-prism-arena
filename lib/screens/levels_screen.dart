import 'package:material_ui/material_ui.dart';

import '../game/levels.dart';
import '../models/models.dart';
import '../state/game_store.dart';
import '../theme/lumen_theme.dart';
import '../widgets/common.dart';

/// Stage select — every level as a glowing prism card on a brilliant-white stage.
class LevelsScreen extends StatelessWidget {
  const LevelsScreen({
    super.key,
    required this.store,
    required this.onPlayLevel,
  });

  final GameStore store;
  final void Function(LevelDef level) onPlayLevel;

  static const List<Color> _palette = <Color>[
    LumenColors.violet,
    LumenColors.cyan,
    LumenColors.pink,
    LumenColors.amber,
    LumenColors.mint,
    LumenColors.coral,
  ];

  static Color _tint(int paletteIndex) =>
      _palette[paletteIndex % _palette.length];

  static String _thousands(int value) {
    final String raw = value.toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      if (i > 0 && (raw.length - i) % 3 == 0) buffer.write(',');
      buffer.write(raw[i]);
    }
    return buffer.toString();
  }

  void _notify(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: LumenColors.ink,
          elevation: 0,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return LumenBackground(
      child: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? child) {
          return SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool wide = constraints.maxWidth > 700;
                final int columns = wide ? 3 : 2;
                final double gap = wide ? 20 : 14;
                final double side = wide ? 28 : 16;
                return CustomScrollView(
                  slivers: <Widget>[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(side, 18, side, 14),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 12,
                          children: <Widget>[
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Choose your light',
                                  style: text.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: LumenColors.ink,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Clear a stage to wake the next prism.',
                                  style: text.bodyMedium?.copyWith(
                                    color: LumenColors.inkSoft,
                                  ),
                                ),
                              ],
                            ),
                            CurrencyPill(
                              icon: Icons.star_rounded,
                              amount: store.totalStars,
                              color: LumenColors.starBright,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(side, 4, side, 32),
                      sliver: SliverGrid(
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: gap,
                          mainAxisSpacing: gap,
                          mainAxisExtent: 258,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (BuildContext context, int index) =>
                              _card(context, kLevels[index], index),
                          childCount: kLevels.length,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _card(BuildContext context, LevelDef level, int index) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool unlocked = store.isLevelUnlocked(level.id);
    final int stars = store.profile.levelStars[level.id] ?? 0;
    final int? best = store.profile.levelBest[level.id];
    final Color tint = _tint(level.paletteIndex);
    final Color tintDeep = Color.lerp(tint, LumenColors.ink, 0.28)!;

    return FadeSlideIn(
      delayMs: index * 55,
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        onTap: () {
          if (unlocked) {
            onPlayLevel(level);
          } else {
            _notify(context, 'Clear the previous level to unlock');
          }
        },
        child: Stack(
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: <Color>[tint, tintDeep],
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: tint.withValues(alpha: 0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Text(
                        '${level.id}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          height: 1,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (unlocked)
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: tint.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: tintDeep,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  level.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: LumenColors.ink,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  level.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(
                    color: LumenColors.inkSoft,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 10),
                StarRow(stars: stars, size: 16),
                const SizedBox(height: 6),
                Text(
                  best == null ? 'Not played yet' : 'Best ${_thousands(best)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall?.copyWith(
                    color:
                        best == null ? LumenColors.locked : LumenColors.inkSoft,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _MiniStat(
                        icon: Icons.auto_awesome_rounded,
                        color: tintDeep,
                        label: '${level.targetPrisms}',
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _MiniStat(
                        icon: Icons.timer_outlined,
                        color: LumenColors.cyan,
                        label: '${level.timeSeconds}s',
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _MiniStat(
                        icon: Icons.blur_on_rounded,
                        color: LumenColors.pink,
                        label: '${level.shardCount}',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (!unlocked)
              Positioned.fill(
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.76),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: LumenColors.mist,
                          shape: BoxShape.circle,
                          border: Border.all(color: LumenColors.line),
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          color: LumenColors.locked,
                          size: 20,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Locked',
                        style: text.labelMedium?.copyWith(
                          color: LumenColors.inkSoft,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: LumenColors.mist,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: LumenColors.inkSoft,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
