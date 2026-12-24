import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/game_store.dart';
import '../widgets/common.dart';

const Color _ink = Color(0xFF0B0A1C);
const Color _white = Color(0xFFF6F4FF);
const Color _muted = Color(0xFF9E99C2);
const Color _violet = Color(0xFF8A6CFF);
const Color _mint = Color(0xFF3EE0A1);
const Color _amber = Color(0xFFFFB547);
const Color _gold = Color(0xFFFFD166);
const Color _silver = Color(0xFFB9C4E8);
const Color _bronze = Color(0xFFE99A64);

String _initialOf(String name) {
  final trimmed = name.trim();
  return trimmed.isEmpty ? '?' : trimmed.substring(0, 1).toUpperCase();
}

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key, required this.store});

  final GameStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ink,
      body: LumenBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) {
              final entries = store.leaderboard;
              final podium = entries.take(3).toList();
              final rest = entries.skip(3).toList();
              return SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                      child: FadeSlideIn(
                        delayMs: 0,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SectionHeader(
                              title: 'Light Leaders',
                              subtitle: 'Prism collectors across the arena',
                            ),
                            const SizedBox(height: 12),
                            _StatusChip(online: store.backendOnline),
                          ],
                        ),
                      ),
                    ),
                    if (entries.isEmpty)
                      const Padding(
                        padding: EdgeInsets.fromLTRB(20, 34, 20, 0),
                        child: _EmptyBoard(),
                      )
                    else ...[
                      _Podium(entries: podium),
                      for (var i = 0; i < rest.length; i++)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                          child: FadeSlideIn(
                            delayMs: 180 + i * 45,
                            child: _RankRow(entry: rest[i], rank: i + 4),
                          ),
                        ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    final color = online ? _mint : _amber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            online ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            online ? 'Local backend connected' : 'Offline rivals',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyBoard extends StatelessWidget {
  const _EmptyBoard();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        child: Column(
          children: [
            const IconBadge(
              icon: Icons.leaderboard_rounded,
              color: _violet,
              size: 46,
            ),
            const SizedBox(height: 14),
            const Text(
              'No light leaders yet',
              style: TextStyle(
                color: _ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Collect prisms in the arena and be the first name to glow here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _muted.withValues(alpha: 0.9),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium({required this.entries});

  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    final slots = <(int, LeaderboardEntry)>[];
    if (entries.length >= 2) slots.add((2, entries[1]));
    if (entries.isNotEmpty) slots.add((1, entries[0]));
    if (entries.length >= 3) slots.add((3, entries[2]));
    return FadeSlideIn(
      delayMs: 100,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final slot in slots)
              Expanded(
                child: _PodiumColumn(rank: slot.$1, entry: slot.$2),
              ),
          ],
        ),
      ),
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({required this.rank, required this.entry});

  final int rank;
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final pedestalHeight = switch (rank) { 1 => 92.0, 2 => 64.0, _ => 48.0 };
    final orbSize = switch (rank) { 1 => 64.0, 2 => 54.0, _ => 48.0 };
    final colors = switch (rank) {
      1 => const <Color>[_gold, _amber],
      2 => const <Color>[_silver, _violet],
      _ => const <Color>[_bronze, _amber],
    };
    final isFirst = rank == 1;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 24,
            child: isFirst
                ? const Icon(Icons.emoji_events_rounded, color: _gold, size: 21)
                : null,
          ),
          const SizedBox(height: 2),
          Container(
            width: orbSize,
            height: orbSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
              border: isFirst
                  ? Border.all(color: _white.withValues(alpha: 0.75), width: 2)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: colors.first.withValues(alpha: 0.35),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Text(
              _initialOf(entry.name),
              style: TextStyle(
                color: _ink.withValues(alpha: 0.85),
                fontSize: orbSize * 0.38,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            entry.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _ink,
              fontSize: isFirst ? 14 : 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedCounter(
              value: entry.score.toInt(),
              style: TextStyle(
                color: isFirst ? _violet : _ink,
                fontSize: isFirst ? 16 : 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: pedestalHeight,
            width: double.infinity,
            alignment: Alignment.topCenter,
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colors.first.withValues(alpha: 0.45),
                  colors.first.withValues(alpha: 0.06),
                ],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              border: Border(
                top: BorderSide(
                  color: colors.first.withValues(alpha: 0.7),
                  width: 1.5,
                ),
              ),
            ),
            child: Text(
              '$rank',
              style: TextStyle(
                color: _white.withValues(alpha: 0.9),
                fontSize: isFirst ? 26 : 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({required this.entry, required this.rank});

  final LeaderboardEntry entry;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final isPlayer = entry.isPlayer;
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isPlayer ? _violet.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isPlayer
                ? _violet.withValues(alpha: 0.55)
                : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                '$rank',
                style: const TextStyle(
                  color: _muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isPlayer
                      ? const [_violet, _mint]
                      : const [_violet, _amber],
                ),
              ),
              child: Text(
                _initialOf(entry.name),
                style: const TextStyle(
                  color: _ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          entry.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (isPlayer) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _violet.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _violet.withValues(alpha: 0.6),
                            ),
                          ),
                          child: const Text(
                            'You',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Level ${entry.level}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: AnimatedCounter(
                  value: entry.score.toInt(),
                  style: const TextStyle(
                    color: _violet,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
