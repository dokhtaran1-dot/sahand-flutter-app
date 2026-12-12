import 'dart:math';

/// Free entertainment only. Scores never become a redeemable prize wallet.
class RoyalDealRules {
  static const rewards = <int>[
    10, 25, 50, 75, 100, 150, 200, 250, 300, 400,
    500, 650, 800, 1000, 1500, 2000, 3000, 5000, 10000, 50000,
  ];
  static const jackpot = 50000;
  static int casesToOpen(int round) {
    if (round < 1) throw ArgumentError.value(round, 'round');
    return max(1, 6 - round);
  }
  static int bankerOffer(List<int> remaining, int round) {
    if (remaining.length < 2) throw ArgumentError('At least two cases remain');
    if (round < 1) throw ArgumentError.value(round, 'round');
    final avg = remaining.reduce((a, b) => a + b) / remaining.length;
    return ((avg * (0.58 + min(round * .07, .28))) / 10).round() * 10;
  }
}
