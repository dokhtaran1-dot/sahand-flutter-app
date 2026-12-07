import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'royal_club_style.dart';

import 'royal_games_page.dart';
import 'royal_rewards_page.dart';
import 'royal_club_membership_page.dart';
import 'royal_club_privileges_page.dart';
import 'royal_club_photo_album_page.dart';
import 'royal_club_explore_page.dart';
import 'royal_club_profile_page.dart';
import 'royal_prize_tv.dart';
import 'royal_loyalty_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RoyalClubGamePage extends StatelessWidget {
  const RoyalClubGamePage({super.key});

  static const double _artWidth = 941;
  static const double _artHeight = 1672;
  static const String _art = 'assets/image/RC_Approved.jpg';
  static const Color _gold = Color(0xFFE8C36A);

  void _openStore(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RoyalLoyaltyPage()));
  }

  void _openGames(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RoyalGamesPage()),
    );
  }

  void _openRewards(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RoyalRewardsPage()),
    );
  }

  void _openMembership(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RoyalClubMembershipPage()),
    );
  }

  void _openPrivileges(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RoyalClubPrivilegesPage()),
    );
  }

  void _openPhotoAlbum(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RoyalClubPhotoAlbumPage()),
    );
  }

  void _openExplore(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RoyalClubExplorePage()),
    );
  }

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RoyalClubProfilePage()),
    );
  }

  void _openMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF03150D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: _gold),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'ROYAL CLUB',
                style: TextStyle(
                  color: _gold,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 14),
              _MenuAction(
                icon: Icons.workspace_premium_outlined,
                title: 'عضویت کلاب',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openMembership(context);
                },
              ),
              _MenuAction(
                icon: Icons.confirmation_number_outlined,
                title: 'تعرفه و فروشگاه تیکت',
                onTap: () { Navigator.pop(sheetContext); _openStore(context); },
              ),
              _MenuAction(
                icon: Icons.sports_esports_rounded,
                title: 'بازی‌ها',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openGames(context);
                },
              ),
              _MenuAction(
                icon: Icons.diamond_outlined,
                title: 'امتیازات و مزایا',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openPrivileges(context);
                },
              ),
              _MenuAction(
                icon: Icons.photo_library_outlined,
                title: 'آلبوم عکس',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openPhotoAlbum(context);
                },
              ),
              _MenuAction(
                icon: Icons.person_outline_rounded,
                title: 'پروفایل من',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openProfile(context);
                },
              ),
            ],
          ),
        )),
      ),
    );
  }

  void _showInfo(BuildContext context, String title, String body) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF03150D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: _gold),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _gold,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    height: 1.8,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(.46),
                BlendMode.darken,
              ),
              child: Image.asset(_art, fit: BoxFit.cover),
            ),
          ),
          RcArtworkViewport(
            artWidth: _artWidth,
            artHeight: _artHeight,
            footer: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
              child: Material(color: Colors.transparent, child: Ink(
                decoration: RcStyle.panel(radius: 18),
                child: InkWell(onTap: () => _openStore(context), borderRadius: BorderRadius.circular(18),
                  child: const ListTile(leading: Icon(Icons.confirmation_number_outlined, color: RcStyle.gold),
                    title: Text('تعرفه و فروشگاه تیکت', textDirection: TextDirection.rtl, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    subtitle: Text('ROYAL GAME STORE', style: TextStyle(color: RcStyle.gold)),
                    trailing: Icon(Icons.chevron_right, color: RcStyle.gold))),
              )),
            ),
            child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      _art,
                      width: _artWidth,
                      height: _artHeight,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.high,
                      isAntiAlias: true,
                      gaplessPlayback: true,
                    ),

                    // Top-right menu
                    Positioned(
                      left: 850,
                      top: 10,
                      width: 91,
                      height: 105,
                      child: _TapZone(onTap: () => _openMenu(context)),
                    ),

                    // Language selector
                    Positioned(
                      left: 640,
                      top: 10,
                      width: 205,
                      height: 90,
                      child: _TapZone(
                        onTap: () => _showInfo(
                          context,
                          'FA | EN | AR',
                          'انتخاب زبان رویال کلاب',
                        ),
                      ),
                    ),

                    // Left prize TV — 10 approved prizes, aspect ratio preserved.
                    Positioned(
                      left: 30,
                      top: 662,
                      width: 432,
                      height: 458,
                      child: RoyalPrizeTv(
                        onOpenRewards: () => _openRewards(context),
                      ),
                    ),

                    // Right Top 10 TV
                    Positioned(
                      left: 480,
                      top: 650,
                      width: 441,
                      height: 485,
                      child: _RcMonthlyBoard(onTap: () => _openRewards(context)),
                    ),

                    // Membership
                    Positioned(
                      left: 18,
                      top: 1140,
                      width: 218,
                      height: 300,
                      child: _TapZone(onTap: () => _openMembership(context)),
                    ),

                    // Games
                    Positioned(
                      left: 240,
                      top: 1140,
                      width: 225,
                      height: 300,
                      child: _TapZone(onTap: () => _openGames(context)),
                    ),

                    // Privileges
                    Positioned(
                      left: 470,
                      top: 1140,
                      width: 225,
                      height: 300,
                      child: _TapZone(onTap: () => _openPrivileges(context)),
                    ),

                    // Photo Album
                    Positioned(
                      left: 700,
                      top: 1140,
                      width: 223,
                      height: 300,
                      child: _TapZone(onTap: () => _openPhotoAlbum(context)),
                    ),

                    // Bottom Home
                    Positioned(
                      left: 25,
                      top: 1450,
                      width: 255,
                      height: 175,
                      child: _TapZone(
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ),

                    // Bottom Explore
                    Positioned(
                      left: 300,
                      top: 1440,
                      width: 340,
                      height: 190,
                      child: _TapZone(onTap: () => _openExplore(context)),
                    ),

                    // Bottom Profile
                    Positioned(
                      left: 655,
                      top: 1450,
                      width: 260,
                      height: 175,
                      child: _TapZone(onTap: () => _openProfile(context)),
                    ),
                  ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TapZone extends StatelessWidget {
  final VoidCallback onTap;
  const _TapZone({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
      ),
    );
  }
}


class _MenuAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _MenuAction({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: const Color(0xFF092B1F),
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(17),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: const Color(0x66E8C36A)),
            ),
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                Icon(icon, color: const Color(0xFFE8C36A)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_left_rounded,
                  color: Color(0xFFE8C36A),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RcMonthlyBoard extends StatefulWidget {
  const _RcMonthlyBoard({required this.onTap});
  final VoidCallback onTap;
  @override
  State<_RcMonthlyBoard> createState() => _RcMonthlyBoardState();
}
class _RcMonthlyBoardState extends State<_RcMonthlyBoard> {
  late final Stream<Map<String,dynamic>> _status;
  @override
  void initState() {
    super.initState();
    _status = _poll();
  }
  Stream<Map<String,dynamic>> _poll() async* {
    while (mounted) {
      try {
        final db = Supabase.instance.client;
        if (db.auth.currentUser == null) {
          yield {'status':'sign_in'};
        } else {
          final data = await db.rpc('rc_monthly_status');
          if (data is! Map) throw const FormatException('Invalid status');
          yield Map<String,dynamic>.from(data);
        }
      } catch (_) {
        yield {'status':'offline'};
      }
      await Future<void>.delayed(const Duration(seconds:10));
    }
  }
  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF061A12),
    borderRadius: BorderRadius.circular(24),
    child: InkWell(onTap: widget.onTap, borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24),
          border: Border.all(color: RcStyle.gold,width:3),
          gradient: RcStyle.cardGradient),
        padding: const EdgeInsets.all(14),
        child: StreamBuilder<Map<String,dynamic>>(stream:_status,builder:(context,snapshot){
          final data=snapshot.data??<String,dynamic>{};
          final active=data['status']=='active';
          final rows=active && data['top10'] is List ? data['top10'] as List : const [];
          final status=switch(data['status']){
            'draft'=>'مسابقه هنوز آغاز نشده',
            'active'=>'نتایج تأییدشده',
            'sign_in'=>'برای مشاهده وارد شوید',
            'offline'=>'ارتباط برقرار نیست',
            _=>'در حال دریافت اطلاعات',
          };
          return Column(children:[
            const Text('MONTHLY TOP 10',style:TextStyle(color:RcStyle.gold,fontSize:23,fontWeight:FontWeight.w800)),
            const Text('20,000 TICKETS',style:TextStyle(color:RcStyle.gold,fontSize:24)),
            const Divider(color:RcStyle.gold),
            if(rows.isEmpty) Expanded(child: Center(child:Text(status,textDirection:TextDirection.rtl,textAlign:TextAlign.center,
              style:const TextStyle(color:Colors.white70,fontSize:24)))),
            if(rows.isNotEmpty) Expanded(child: Column(children:[
              for(final row in rows.take(10).whereType<Map>())
                Expanded(child:Row(children:[
                  Text('#${row['rank']}',style:const TextStyle(color:RcStyle.gold,fontSize:21)),
                  const SizedBox(width:10),
                  Expanded(child:Text('${row['display_name']}',maxLines:1,overflow:TextOverflow.ellipsis,
                    style:const TextStyle(color:Colors.white,fontSize:20))),
                  Text('${row['points']}',style:const TextStyle(color:RcStyle.gold,fontSize:20)),
                ])),
            ])),
            const Text('ROYAL MONTHLY CHAMPION',style:TextStyle(color:RcStyle.gold,fontSize:15)),
          ]);
        }),
      ),
    ),
  );
}
