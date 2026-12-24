import 'package:material_ui/material_ui.dart';
import '../theme/lumen_theme.dart';
import '../widgets/common.dart';
import '../state/game_store.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.store});

  final GameStore store;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color _mint = Color(0xFF39D9A3);
  static const Color _amber = Color(0xFFFFB020);

  GameStore get _store => widget.store;
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: _store.profile.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  void _saveName() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showSnack('Enter a player name first');
      return;
    }
    _store.setName(name);
    _nameController.text = _store.profile.name;
    _showSnack('Player name saved');
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Reset progress?'),
          content: const Text(
            'This clears your stars, score, achievements and level progress. This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    _store.resetProgress();
    _nameController.text = _store.profile.name;
    _showSnack('Progress reset');
  }

  Widget _toggleTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon, color: LumenColors.violet),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _statCard({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return GlassCard(
      child: Row(
        children: [
          IconBadge(icon: icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize:18,fontWeight:FontWeight.w800,color:LumenColors.ink)),
                const SizedBox(height: 2),
                Text(label, style: const TextStyle(fontSize:12,color:LumenColors.inkSoft)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final profile = _store.profile;
          final initial = profile.name.trim().isNotEmpty
              ? profile.name.trim()[0].toUpperCase()
              : 'P';
          return LumenBackground(
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SectionHeader(
                    title: 'Profile & Settings',
                    subtitle: 'Tune your arena, player.',
                  ),
                  const SizedBox(height: 16),
                  FadeSlideIn(
                    delayMs: 40,
                    child: GlassCard(
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xFF7C5CFF),
                                  Color(0xFF39C6FF),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Text(
                              initial,
                              style: const TextStyle(fontWeight:FontWeight.w800).copyWith(
                                fontSize: 24,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: TextField(
                              controller: _nameController,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _saveName(),
                              decoration: InputDecoration(
                                labelText: 'Player name',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          PrismButton(
                            label: 'Save',
                            icon: Icons.check_rounded,
                            onTap: _saveName,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeSlideIn(
                    delayMs: 100,
                    child: Row(
                      children: [
                        Expanded(
                          child: _statCard(
                            icon: Icons.star_rounded,
                            color: _amber,
                            label: 'Total stars',
                            value: '${_store.totalStars}',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _statCard(
                            icon: Icons.bolt_rounded,
                            color: _mint,
                            label: 'Total score',
                            value: '${_store.totalScore}',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeSlideIn(
                    delayMs: 160,
                    child: GlassCard(
                      child: Column(
                        children: [
                          _toggleTile(
                            icon: Icons.volume_up_rounded,
                            title: 'Sound effects',
                            subtitle: 'Clicks, prisms and power-ups',
                            value: profile.sound,
                            onChanged: _store.setSound,
                          ),
                          const Divider(height: 1),
                          _toggleTile(
                            icon: Icons.music_note_rounded,
                            title: 'Music',
                            subtitle: 'Background arena soundtrack',
                            value: profile.music,
                            onChanged: _store.setMusic,
                          ),
                          const Divider(height: 1),
                          _toggleTile(
                            icon: Icons.vibration_rounded,
                            title: 'Haptics',
                            subtitle: 'Gentle taps on supported devices',
                            value: profile.haptics,
                            onChanged: _store.setHaptics,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeSlideIn(
                    delayMs: 220,
                    child: GlassCard(
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _store.backendOnline ? _mint : _amber,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Local Dart backend'),
                                SizedBox(height: 2),
                                Text(
                                  'localhost:8787 · game works fully offline',
                                ),
                              ],
                            ),
                          ),
                          Text(_store.backendOnline ? 'Online' : 'Offline'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeSlideIn(
                    delayMs: 280,
                    child: GlassCard(
                      child: Row(
                        children: [
                          const IconBadge(
                            icon: Icons.auto_awesome_rounded,
                            color: Color(0xFF7C5CFF),
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('LUMEN — Prism Arena'),
                                const SizedBox(height: 2),
                                Text('Version 1.0.0'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FadeSlideIn(
                    delayMs: 340,
                    child: GhostButton(
                      label: 'Reset progress',
                      icon: Icons.restart_alt_rounded,
                      onTap: _confirmReset,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
