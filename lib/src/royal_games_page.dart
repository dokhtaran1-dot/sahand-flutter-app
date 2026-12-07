import 'package:flutter/material.dart';
import 'royal_loyalty_page.dart';
import 'royal_club_style.dart';
import 'royal_crown_game_page.dart';
import 'royal_deal_intro_page.dart';
import 'royal_find_difference_page.dart';
import 'royal_leaderboard_page.dart';
import 'royal_rewards_page.dart';

class RoyalGamesPage extends StatelessWidget {
  const RoyalGamesPage({super.key});
  @override
  Widget build(BuildContext context) {
    void open(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    return RcMenuPage(subtitle: 'GAMES', items: [
      RcMenuItem('فروشگاه پک و تخفیف اعضا', 'ROYAL GAME STORE', Icons.shopping_bag_outlined, () => open(const RoyalLoyaltyPage())),
      RcMenuItem('بازی معامله', 'DEAL OR NO DEAL', Icons.work_outline, () => open(const RoyalDealIntroPage())),
      RcMenuItem('تاج رویال', 'THE ROYAL CROWN', Icons.workspace_premium_outlined, () => open(const RoyalCrownGamePage())),
      RcMenuItem('تفاوت‌ها را پیدا کن', 'FIND THE DIFFERENCE', Icons.find_replace, () => open(const RoyalFindDifferencePage())),
      RcMenuItem('ده بازیکن برتر', 'TOP 10', Icons.leaderboard_outlined, () => open(const RoyalLeaderboardPage())),
      RcMenuItem('جوایز رویال', 'REWARDS', Icons.card_giftcard, () => open(const RoyalRewardsPage())),
    ]);
  }
}
