import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/royal_deal_rules.dart';

void main() {
  test('Twenty unique cases and exactly one 50,000 entertainment jackpot', () {
    final values = RoyalDealRules.rewards;
    expect(values.length, 20);
    expect(values.toSet().length, 20);
    expect(values.where((v) => v == RoyalDealRules.jackpot), hasLength(1));
    expect(values.reduce((a,b) => a > b ? a : b), 50000);
  });
  test('Opening schedule reaches final personal case without exceeding 19', () {
    var opened = 0;
    var round = 1;
    final schedule = <int>[];
    while (opened < 19) {
      final count = RoyalDealRules.casesToOpen(round++);
      schedule.add(count);
      opened += count;
      expect(opened, lessThanOrEqualTo(19));
    }
    expect(schedule.take(5), [5,4,3,2,1]);
    expect(opened, 19);
    expect(() => RoyalDealRules.casesToOpen(0), throwsArgumentError);
  });
  test('Banker offer uses remaining values and does not offer on final case', () {
    expect(RoyalDealRules.bankerOffer([100,300], 1), 130);
    expect(RoyalDealRules.bankerOffer([100,300], 4), 170);
    expect(() => RoyalDealRules.bankerOffer([50000], 9), throwsArgumentError);
  });
}
