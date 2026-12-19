import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahand_consortium/src/royal_score_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Each game has its own one-time free entry', () async {
    const expected = {
      RoyalScoreGame.deal: 2,
      RoyalScoreGame.crown: 1,
      RoyalScoreGame.difference: 1,
    };
    for (final game in RoyalScoreGame.values) {
      final free = await RoyalScoreStore.gameEntryQuote(game);
      expect(free.cost, 0);
      expect(await RoyalScoreStore.claimGameEntry(game, quotedCost: 0), isTrue);
      final repeat = await RoyalScoreStore.gameEntryQuote(game);
      expect(repeat.cost, expected[game]);
      expect(repeat.balance, 0);
      expect(await RoyalScoreStore.claimGameEntry(game, quotedCost: 0), isFalse);
      expect(await RoyalScoreStore.claimGameEntry(game, quotedCost: repeat.cost), isFalse);
    }
    expect(await RoyalScoreStore.ticketBalance(), 0);
  });

  test('Only successful paid entries debit wallet, not lifetime earnings', () async {
    await RoyalScoreStore.recordScore(RoyalScoreGame.deal, 10, tickets: 10);
    for (final game in RoyalScoreGame.values) {
      expect(await RoyalScoreStore.claimGameEntry(game, quotedCost: 0), isTrue);
      final quote = await RoyalScoreStore.gameEntryQuote(game);
      expect(await RoyalScoreStore.claimGameEntry(game, quotedCost: quote.cost), isTrue);
    }
    expect(await RoyalScoreStore.ticketBalance(), 6);
    expect(await RoyalScoreStore.lifetimeTickets(), 10);
  });

  test('Concurrent taps cannot consume the free entry twice or overdraw', () async {
    final results = await Future.wait([
      RoyalScoreStore.claimGameEntry(RoyalScoreGame.deal, quotedCost: 0),
      RoyalScoreStore.claimGameEntry(RoyalScoreGame.deal, quotedCost: 0),
    ]);
    expect(results.where((r) => r).length, 1);
    await RoyalScoreStore.recordScore(RoyalScoreGame.deal, 3, tickets: 3);
    final paid = await Future.wait([
      RoyalScoreStore.claimGameEntry(RoyalScoreGame.deal, quotedCost: 2),
      RoyalScoreStore.claimGameEntry(RoyalScoreGame.deal, quotedCost: 2),
    ]);
    expect(paid.where((r) => r).length, 1);
    expect(await RoyalScoreStore.ticketBalance(), 1);
  });
}
