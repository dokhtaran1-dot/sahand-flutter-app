import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'royal_club_style.dart';

import 'royal_games_page.dart';
import 'royal_rewards_page.dart';
import 'royal_club_membership_page.dart';
import 'royal_club_privileges_page.dart';
import 'royal_club_photo_album_page.dart';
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

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RoyalClubProfilePage()),
    );
  }

  void _openMenu(BuildContext context) {
    final destinations = <VoidCallback>[
      () => _openMembership(context),
      () => _openStore(context),
      () => _openGames(context),
      () => _openPrivileges(context),
      () => _openPhotoAlbum(context),
      () => _openProfile(context),
    ];
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF03150D),
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: _gold),
      ),
      builder: (sheetContext) => RoyalClubMenuPanel(
        onSelected: (index) {
          Navigator.pop(sheetContext);
          destinations[index]();
        },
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
            key: const Key('rc:full-viewport'),
            artWidth: _artWidth,
            artHeight: _artHeight,
            fitScreen: true,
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
                      top: 662,
                      width: 432,
                      height: 458,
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

                    // The store replaces Explore at the existing center position.
                    Positioned(
                      left: 350,
                      top: 1472,
                      width: 240,
                      height: 125,
                      child: RoyalStoreNavButton(key: const Key('rc:riyal-store'),
                        burgundy: true, onTap: () => _openStore(context)),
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


/// Compact bilingual menu: the same six destinations with live luxury text,
/// not text baked into an image. Scrolls on short viewports and large type.
class RoyalClubMenuPanel extends StatelessWidget {
  const RoyalClubMenuPanel({super.key, required this.onSelected});
  final ValueChanged<int> onSelected;

  static const _gold = Color(0xFFE8C36A);
  static const _entries = [
    (Icons.workspace_premium_outlined, 'عضویت کلاب', 'MEMBERSHIP'),
    (Icons.confirmation_number_outlined, 'تعرفه و فروشگاه تیکت', 'RC TICKET STORE'),
    (Icons.sports_esports_rounded, 'بازی‌ها', 'ROYAL GAMES'),
    (Icons.diamond_outlined, 'امتیازات و مزایا', 'MEMBER PRIVILEGES'),
    (Icons.photo_library_outlined, 'آلبوم عکس', 'PHOTO ALBUM'),
    (Icons.person_outline_rounded, 'پروفایل من', 'MY PROFILE'),
  ];

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .78),
      child: SingleChildScrollView(
        key: const Key('rc:luxury-menu-scroll'),
        padding: const EdgeInsets.fromLTRB(15, 14, 15, 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('ROYAL CLUB',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _gold, fontFamily: 'serif',
                    fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: 2.7)),
                const SizedBox(height: 7),
                Container(width: 92, height: 1,
                  decoration: const BoxDecoration(gradient: LinearGradient(
                    colors: [Colors.transparent, _gold, Colors.transparent]))),
                const SizedBox(height: 13),
                for (var index = 0; index < _entries.length; index++)
                  _MenuAction(
                    key: ValueKey('rc:menu:$index'),
                    icon: _entries[index].$1,
                    title: _entries[index].$2,
                    subtitle: _entries[index].$3,
                    onTap: () => onSelected(index),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _MenuAction extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const _MenuAction({super.key, required this.icon, required this.title,
    required this.subtitle, required this.onTap});

  static const _gold = Color(0xFFE8C36A);
  static const _metal = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFFFFF2CD), Color(0xFFFFDFA0), Color(0xFFE9C57B)],
    stops: [0, .48, 1],
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: const Color(0xFF092B1F),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        splashColor: const Color(0x28E8C36A),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF153F30), Color(0xFF071E16), Color(0xFF0D2C20)]),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xB8D5B06A), width: 1),
          ),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              Container(
                width: 41, height: 41,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [Color(0xFF1E4F38), Color(0xFF05120E)]),
                  border: Border.all(color: const Color(0xB8D5B06A)),
                ),
                child: Icon(icon, size: 23, color: _gold),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                textDirection: TextDirection.ltr,
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShaderMask(
                    shaderCallback: _metal.createShader,
                    blendMode: BlendMode.srcIn,
                    child: Text(title,
                      textDirection: TextDirection.rtl, textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 16.8, height: 1.35,
                        color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 3),
                  Text(subtitle, textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFFD6B77D), fontFamily: 'serif',
                      fontSize: 10.4, height: 1.2, letterSpacing: 1.2,
                      fontWeight: FontWeight.w500)),
                ],
              )),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_left_rounded, color: _gold, size: 20),
            ],
          ),
        ),
      ),
    ),
  );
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
        final data = await db.rpc('rc_public_monthly_top10');
        if (data is! Map) throw const FormatException('Invalid status');
        yield Map<String,dynamic>.from(data);
      } catch (_) {
        yield {'status':'offline'};
      }
      await Future<void>.delayed(const Duration(seconds:10));
    }
  }
  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF150708),
    borderRadius: BorderRadius.circular(26),
    child: InkWell(onTap: widget.onTap, borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: RoyalPrizeTv.panelDecoration(),
        padding: const EdgeInsets.all(14),
        child: StreamBuilder<Map<String,dynamic>>(stream:_status,builder:(context,snapshot){
          final data=snapshot.data??<String,dynamic>{};
          final active=data['status']=='active';
          final rows=active && data['top10'] is List ? data['top10'] as List : const [];
          final status=switch(data['status']){
            'draft'=>'مسابقه هنوز آغاز نشده',
            'active'=>rows.isEmpty?'هنوز امتیازی ثبت نشده':'نتایج تأییدشده',
            'offline'=>'ارتباط برقرار نیست',
            _=>'در حال دریافت اطلاعات',
          };
          return Column(children:[
            const Text('MONTHLY TOP 10',style:TextStyle(color:RcStyle.gold,fontSize:23,fontWeight:FontWeight.w800)),
            const Text('20,000 TICKETS',style:TextStyle(color:RcStyle.gold,fontSize:24)),
            const Divider(color:RcStyle.gold),
            Expanded(child: Column(children:[
              for(int i=0;i<10;i++)
                Expanded(child:Row(children:[
                  SizedBox(width:44,child:Text('#${i+1}',style:const TextStyle(color:RcStyle.gold,fontSize:21))),
                  const Icon(Icons.account_circle_outlined,color:RcStyle.gold,size:21),
                  const SizedBox(width:8),
                  Expanded(child:Text(i<rows.length && rows[i] is Map
                    ? '${rows[i]['display_name']}' : '—',maxLines:1,overflow:TextOverflow.ellipsis,
                    style:const TextStyle(color:Colors.white,fontSize:20))),
                  Text(i<rows.length && rows[i] is Map ? '${rows[i]['points']}' : '—',
                    style:const TextStyle(color:RcStyle.gold,fontSize:20)),
                ])),
            ])),
            Text(status,textDirection:TextDirection.rtl,textAlign:TextAlign.center,
              maxLines:1,overflow:TextOverflow.ellipsis,
              style:const TextStyle(color:Colors.white70,fontSize:17)),
            const Text('ROYAL MONTHLY CHAMPION',style:TextStyle(color:RcStyle.gold,fontSize:15)),
          ]);
        }),
      ),
    ),
  );
}
