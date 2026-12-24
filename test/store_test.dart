import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_game/data/backend_client.dart';
import 'package:lumen_game/models/models.dart';
import 'package:lumen_game/state/game_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Offline backend: port 9 (discard) refuses connections immediately.
  GameStore offlineStore() =>
      GameStore(backend: BackendClient(baseUrl: 'http://127.0.0.1:9'));

  group('GameStore offline', () {
    test('insufficient funds: buying skin_royal fails', () {
      final store = offlineStore();
      final royal = store.itemById('skin_royal')!;
      expect(store.buyItem(royal), isNotNull);
    });

    test('buy skin: buying skin_solar deducts coins, owns and equips it', () {
      final store = offlineStore();
      store.profile.coins = 1000;

      final solar = store.itemById('skin_solar')!;
      expect(store.buyItem(solar), isNull);

      expect(store.profile.ownedItems.contains('skin_solar'), isTrue);
      expect(store.profile.equippedSkin, 'skin_solar');
      expect(store.profile.coins, 550);
    });

    test('daily: claimDaily grants reward once, second claim is zero', () async {
      final store = offlineStore();

      final first = await store.claimDaily();
      expect(first, greaterThan(0));

      final second = await store.claimDaily();
      expect(second, 0);
    });

    test('complete: completing level 1 unlocks level 2 and rewards player', () {
      final store = offlineStore();
      final coinsBefore = store.profile.coins;

      store.completeLevel(const LevelResult(
        levelId: 1,
        score: 500,
        stars: 3,
        won: true,
        coinsEarned: 90,
        collected: 8,
        bestCombo: 5,
      ));

      expect(store.isLevelUnlocked(2), isTrue);
      expect(store.profile.coins, greaterThan(coinsBefore));
      expect(store.profile.achievements.contains('first_win'), isTrue);
    });
  });
}
