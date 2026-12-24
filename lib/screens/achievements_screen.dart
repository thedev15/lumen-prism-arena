// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, prefer_const_declarations
import 'package:material_ui/material_ui.dart';

import '../game/levels.dart';
import '../models/models.dart';
import '../state/game_store.dart';
import '../widgets/common.dart';

const _ink = Color(0xFF15132B);
const _muted = Color(0xFF6E6A86);
const _violet = Color(0xFF6C4DFF);
const _mint = Color(0xFF0EA47A);
const _amber = Color(0xFFF59E0B);

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key, required this.store});
  final GameStore store;

  static IconData _icon(String name) {
    switch (name) {
      case 'emoji_events':
        return Icons.emoji_events_rounded;
      case 'diamond':
        return Icons.diamond_rounded;
      case 'bolt':
        return Icons.bolt_rounded;
      case 'star':
        return Icons.star_rounded;
      case 'shopping_bag':
        return Icons.shopping_bag_rounded;
      case 'crown':
        return Icons.workspace_premium_rounded;
      default:
        return Icons.star_rounded;
    }
  }

  Widget _chip(String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800)),
      ]),
    );
  }

  Widget _tile(Achievement achievement, bool unlocked, int index) {
    return FadeSlideIn(
      delayMs: 80 + index * 45,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: GlassCard(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            IconBadge(
              icon: _icon(achievement.iconName),
              color: unlocked ? _violet : _muted.withValues(alpha: 0.5),
              size: 46,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(achievement.title,
                    style: TextStyle(color: unlocked ? _ink : _muted, fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(achievement.description, style: const TextStyle(color: _muted, fontSize: 12.5, height: 1.3)),
                const SizedBox(height: 8),
                if (unlocked)
                  Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    const Icon(Icons.check_circle_rounded, size: 15, color: _mint),
                    const Text('Unlocked', style: TextStyle(color: _mint, fontSize: 11.5, fontWeight: FontWeight.w800)),
                    _chip('+2 gems', _amber, Icons.diamond_rounded),
                  ])
                else
                  Row(children: [
                    const Icon(Icons.lock_rounded, size: 13, color: _muted),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text('Locked · goal ${achievement.target}',
                          style: const TextStyle(color: _muted, fontSize: 11.5, fontWeight: FontWeight.w600)),
                    ),
                  ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final earned = store.profile.achievements;
        final total = kAchievements.length;
        final count = kAchievements.where((a) => earned.contains(a.id)).length;
        final ratio = total == 0 ? 0.0 : count / total;

        return LumenBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  Row(children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      tooltip: 'Back',
                      icon: const Icon(Icons.arrow_back_rounded, color: _ink),
                    ),
                    const SizedBox(width: 4),
                    const Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Achievements',
                            style: TextStyle(color: _ink, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.6)),
                        Text('Every milestone lights a new prism.', style: TextStyle(color: _muted, fontSize: 13)),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  FadeSlideIn(
                    delayMs: 20,
                    child: GlassCard(
                      padding: const EdgeInsets.all(18),
                      child: Row(children: [
                        ProgressRing(
                          progress: ratio,
                          size: 78,
                          color: _violet,
                          child: Text('$count/$total',
                              style: const TextStyle(color: _ink, fontSize: 17, fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('Prism progress',
                                style: TextStyle(color: _ink, fontSize: 16, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Text('$count of $total achievements unlocked.',
                                style: const TextStyle(color: _muted, fontSize: 12.5, height: 1.3)),
                            const SizedBox(height: 10),
                            Wrap(spacing: 8, runSpacing: 6, children: [
                              _chip('+${count * 2} gems earned', _amber, Icons.diamond_rounded),
                              _chip('${total - count} to go', _violet, Icons.bolt_rounded),
                            ]),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ...kAchievements.asMap().entries.map((e) => _tile(e.value, earned.contains(e.value.id), e.key)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
