import 'package:flutter/material.dart';
import 'royal_club_style.dart';
import 'royal_club_membership_page.dart';
import 'royal_club_photo_album_page.dart';
import 'royal_club_privileges_page.dart';
import 'royal_club_profile_page.dart';
import 'royal_games_page.dart';
import 'royal_leaderboard_page.dart';

class RoyalClubExplorePage extends StatelessWidget {
  const RoyalClubExplorePage({super.key});
  @override
  Widget build(BuildContext context) {
    void open(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    return RcMenuPage(subtitle: 'EXPLORE', items: [
      RcMenuItem('عضویت رویال کلاب', 'MEMBERSHIP', Icons.workspace_premium_outlined, () => open(const RoyalClubMembershipPage())),
      RcMenuItem('بازی‌های رویال', 'GAMES', Icons.sports_esports_outlined, () => open(const RoyalGamesPage())),
      RcMenuItem('امتیازات و مزایا', 'PRIVILEGES', Icons.diamond_outlined, () => open(const RoyalClubPrivilegesPage())),
      RcMenuItem('جدول امتیازات', 'LEADERBOARD', Icons.leaderboard_outlined, () => open(const RoyalLeaderboardPage())),
      RcMenuItem('آلبوم تصاویر', 'PHOTO ALBUM', Icons.photo_library_outlined, () => open(const RoyalClubPhotoAlbumPage())),
      RcMenuItem('پروفایل من', 'PROFILE', Icons.person_outline, () => open(const RoyalClubProfilePage())),
    ]);
  }
}
