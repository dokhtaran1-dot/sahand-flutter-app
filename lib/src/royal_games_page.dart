import 'package:flutter/material.dart';
import 'royal_loyalty_page.dart';
import 'royal_club_style.dart';
import 'royal_crown_game_page.dart';
import 'royal_deal_intro_page.dart';
import 'royal_find_difference_page.dart';
import 'royal_leaderboard_page.dart';
import 'royal_rewards_page.dart';

/// The owner's approved art, with the original six live route destinations.
class RoyalGamesPage extends StatelessWidget {
  const RoyalGamesPage({super.key});
  static const _art = 'assets/image/royal_club_games_luxury.webp';
  static const _gold = Color(0xFFEAC875);

  @override
  Widget build(BuildContext context) {
    void open(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => page));
    Widget target(String id, String label, Rect rect, VoidCallback onTap,
        {Widget? visibleChild}) => Positioned.fromRect(
      rect: rect,
      child: Semantics(button: true, label: label,
        child: Material(color: Colors.transparent,
          child: InkWell(key: ValueKey('rc-games:$id'), onTap: onTap,
            borderRadius: BorderRadius.circular(33),
            splashColor: _gold.withOpacity(.22),
            highlightColor: _gold.withOpacity(.08),
            child: visibleChild ?? const SizedBox.expand()))),
    );
    return Scaffold(
      backgroundColor: const Color(0xFF020B06),
      body: RcArtworkViewport(
        artWidth: 899, artHeight: 1750, fitScreen: true, backdropAsset: _art,
        child: Stack(fit: StackFit.expand, children: [
          Image.asset(_art, fit: BoxFit.fill, filterQuality: FilterQuality.high,
            excludeFromSemantics: true),
          target('back', 'بازگشت', const Rect.fromLTWH(20, 17, 91, 94),
            () => Navigator.of(context).maybePop()),
          target('home', 'خانه', const Rect.fromLTWH(787, 17, 91, 94),
            () => Navigator.of(context).popUntil((route) => route.isFirst)),
          target('store', 'فروشگاه و تخفیف اعضا، ROYAL STORE',
            const Rect.fromLTWH(20, 606, 859, 177), () => open(const RoyalLoyaltyPage())),
          target('deal', 'چمدان رویال، ROYAL DEAL',
            const Rect.fromLTWH(20, 801, 859, 179), () => open(const RoyalDealIntroPage())),
          target('crown', 'تاج رویال، THE ROYAL CROWN',
            const Rect.fromLTWH(20, 999, 859, 182), () => open(const RoyalCrownGamePage())),
          target('difference', 'تفاوت‌ها را پیدا کن، FIND THE DIFFERENCE',
            const Rect.fromLTWH(20, 1199, 859, 182), () => open(const RoyalFindDifferencePage())),
          target('top10', 'ده بازیکن برتر، TOP 10',
            const Rect.fromLTWH(20, 1399, 859, 190), () => open(const RoyalLeaderboardPage())),
          target('rewards', 'جوایز رویال، REWARDS',
            const Rect.fromLTWH(20, 1606, 859, 115), () => open(const RoyalRewardsPage()),
            visibleChild: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: _gold, width: 2),
                gradient: const LinearGradient(colors: [
                  Color(0xFF103C29), Color(0xFF04180D), Color(0xFF0D301F)])),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
              child: Row(children: [
                const Icon(Icons.chevron_left_rounded, color: _gold, size: 50),
                Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(child: FittedBox(fit: BoxFit.scaleDown,
                      child: const Text('جوایز رویال', textDirection: TextDirection.rtl,
                        maxLines: 1, style: TextStyle(color: Color(0xFFFFF1D8),
                          fontSize: 33, fontWeight: FontWeight.w700)))),
                    Flexible(child: FittedBox(fit: BoxFit.scaleDown,
                      child: const Text('REWARDS',
                        style: TextStyle(color: _gold, fontFamily: 'serif',
                          letterSpacing: 4, fontSize: 24)))),
                  ])),
                const Icon(Icons.workspace_premium_rounded, color: _gold, size: 57),
              ]),
            )),
        ]),
      ),
    );
  }
}
