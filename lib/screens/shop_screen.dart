import 'package:material_ui/material_ui.dart';

import '../game/levels.dart';
import '../models/models.dart';
import '../state/game_store.dart';
import '../theme/lumen_theme.dart';
import '../widgets/common.dart';

/// Prism Shop — skins to wear and upgrades to buy, on a brilliant-white shelf.
class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key, required this.store});

  final GameStore store;

  static IconData _iconFor(String name) {
    switch (name) {
      case 'auto_awesome':
        return Icons.auto_awesome_rounded;
      case 'wb_sunny':
        return Icons.wb_sunny_rounded;
      case 'eco':
        return Icons.eco_rounded;
      case 'diamond':
        return Icons.diamond_rounded;
      case 'magnet':
        return Icons.favorite_rounded;
      case 'shield':
        return Icons.shield_rounded;
      case 'timer':
        return Icons.timer_rounded;
      default:
        return Icons.star_rounded;
    }
  }

  void _notify(BuildContext context, String message, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor:
              error ? LumenColors.danger : LumenColors.ink,
          elevation: 0,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
  }

  void _buy(BuildContext context, ShopItem item) {
    final String? error = store.buyItem(item);
    if (error != null) {
      _notify(context, error, error: true);
      return;
    }
    _notify(context, 'Unlocked ${item.name}');
  }

  void _equip(BuildContext context, ShopItem item) {
    store.equipSkin(item.id);
    _notify(context, '${item.name} equipped');
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return LumenBackground(
      child: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? child) {
          final List<ShopItem> skins = kShopItems
              .where((ShopItem i) => i.kind != 'upgrade')
              .toList(growable: false);
          final List<ShopItem> upgrades = kShopItems
              .where((ShopItem i) => i.kind == 'upgrade')
              .toList(growable: false);
          return SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool wide = constraints.maxWidth > 700;
                final double side = wide ? 28 : 16;
                return CustomScrollView(
                  slivers: <Widget>[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(side, 18, side, 8),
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
                                  'Prism Shop',
                                  style: text.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: LumenColors.ink,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Spend your glow on new looks and edges.',
                                  style: text.bodyMedium?.copyWith(
                                    color: LumenColors.inkSoft,
                                  ),
                                ),
                              ],
                            ),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                CurrencyPill(
                                  icon: Icons.monetization_on_rounded,
                                  amount: store.profile.coins,
                                  color: LumenColors.amber,
                                ),
                                CurrencyPill(
                                  icon: Icons.diamond_rounded,
                                  amount: store.profile.gems,
                                  color: LumenColors.violet,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(side, 14, side, 10),
                        child: SectionHeader(
                          title: 'Skins',
                          subtitle: 'Change how your light looks in the arena.',
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(side, 0, side, 8),
                      sliver: _grid(context, skins, wide, startIndex: 0),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(side, 18, side, 10),
                        child: SectionHeader(
                          title: 'Upgrades',
                          subtitle: 'Sharper tools for tighter runs.',
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(side, 0, side, 32),
                      sliver: _grid(
                        context,
                        upgrades,
                        wide,
                        startIndex: skins.length,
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

  Widget _grid(
    BuildContext context,
    List<ShopItem> items,
    bool wide, {
    required int startIndex,
  }) {
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: wide ? 3 : 2,
        crossAxisSpacing: wide ? 20 : 14,
        mainAxisSpacing: wide ? 20 : 14,
        mainAxisExtent: 292,
      ),
      delegate: SliverChildBuilderDelegate(
        (BuildContext context, int index) =>
            _itemCard(context, items[index], startIndex + index),
        childCount: items.length,
      ),
    );
  }

  Widget _itemCard(BuildContext context, ShopItem item, int index) {
    final TextTheme text = Theme.of(context).textTheme;
    final Color accent = Color(item.colorValue);
    final String equippedSkin = store.profile.equippedSkin;
    final bool owned = store.profile.ownedItems.contains(item.id);
    final bool isUpgrade = item.kind == 'upgrade';
    final bool isEquipped = !isUpgrade && equippedSkin == item.id;

    Widget action;
    if (isEquipped) {
      action = PrismButton(
        label: 'Equipped',
        icon: Icons.check_rounded,
        onTap: () {},
        gradient: LumenColors.mintGradient,
      );
    } else if (owned && !isUpgrade) {
      action = GhostButton(
        label: 'Equip',
        icon: Icons.auto_fix_high_rounded,
        onTap: () => _equip(context, item),
      );
    } else if (owned) {
      action = GhostButton(
        label: 'Owned',
        icon: Icons.check_rounded,
        onTap: () {},
      );
    } else {
      final String price = item.priceCoins > 0
          ? '${item.priceCoins}'
          : '${item.priceGems}';
      action = PrismButton(
        label: 'Buy $price',
        icon: item.priceCoins > 0
            ? Icons.monetization_on_rounded
            : Icons.diamond_rounded,
        onTap: () => _buy(context, item),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[accent, Color.lerp(accent, LumenColors.ink, 0.3)!],
        ),
      );
    }

    return FadeSlideIn(
      delayMs: index * 55,
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                IconBadge(
                  icon: _iconFor(item.iconName),
                  color: accent,
                  size: 44,
                ),
                const Spacer(),
                if (isEquipped)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: LumenColors.mint.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'WORN',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: LumenColors.mint,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: LumenColors.ink,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              item.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(
                color: LumenColors.inkSoft,
                height: 1.25,
              ),
            ),
            const Spacer(),
            if (item.priceCoins > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: CurrencyPill(
                  icon: Icons.monetization_on_rounded,
                  amount: item.priceCoins,
                  color: LumenColors.amber,
                ),
              ),
            if (item.priceGems > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: CurrencyPill(
                  icon: Icons.diamond_rounded,
                  amount: item.priceGems,
                  color: LumenColors.violet,
                ),
              ),
            SizedBox(width: double.infinity, child: action),
          ],
        ),
      ),
    );
  }
}
