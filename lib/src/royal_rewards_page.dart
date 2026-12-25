import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'royal_club_style.dart';
import 'royal_prize_tv.dart';
import 'royal_score_store.dart';

/// Royal Club reward catalogue.
///
/// Ticket thresholds are draft campaign targets. This screen does not claim
/// stock availability, award points, or allow redemption. High-value prizes
/// must be validated by the management and server before going live.
class RoyalRewardsPage extends StatelessWidget {
  const RoyalRewardsPage({super.key});

  static const Color gold = Color(0xFFE8C36A);
  static const Color dark = Color(0xFF020D08);
  static const Color burgundy = Color(0xFF20523D);

  // Catalogue items are separate from the monthly championship.
  static const List<_Reward> grand = [
    _Reward('iPhone 18 Pro Max', '۹۰۰٬۰۰۰', Icons.phone_iphone_rounded, 'APPLE', 'جایزه بزرگ'),
    _Reward('iPhone 17 Pro Max', '۶۰۰٬۰۰۰', Icons.phone_iphone_rounded, 'APPLE', 'جایزه بزرگ'),
    _Reward('iPhone 17', '۵۰۰٬۰۰۰', Icons.phone_iphone_rounded, 'APPLE', 'جایزه ویژه'),
    _Reward('Galaxy Z Fold8 Ultra', '۸۰۰٬۰۰۰', Icons.tablet_android_rounded, 'SAMSUNG', 'جایزه بزرگ'),
    _Reward('Galaxy Z Fold8', '۸۰۰٬۰۰۰', Icons.tablet_android_rounded, 'SAMSUNG', 'جایزه بزرگ'),
    _Reward('Galaxy S26 Ultra', '۶۵۰٬۰۰۰', Icons.smartphone_rounded, 'SAMSUNG', 'جایزه ویژه'),
    _Reward('Galaxy Z Flip8', '۶۰۰٬۰۰۰', Icons.flip_to_front_rounded, 'SAMSUNG', 'جایزه ویژه'),
    _Reward('Galaxy Z Flip7', '۴۵۰٬۰۰۰', Icons.flip_to_front_rounded, 'SAMSUNG', 'جایزه ویژه'),
    _Reward('PlayStation 5', '۳۰۰٬۰۰۰', Icons.sports_esports_rounded, 'SONY', 'جایزه ویژه'),
    _Reward('PS5 HD Camera', '۲۵۰٬۰۰۰', Icons.videocam_outlined, 'SONY', 'جایزه ویژه'),
    _Reward('DJI Avata 2', '۵۵۰٬۰۰۰', Icons.flight_outlined, 'DJI', 'جایزه ویژه'),
    _Reward('RV Lounge Impérial Classique', '۲۰۰٬۰۰۰', Icons.restaurant_rounded, 'ROYAL VILLAGE', 'بوفه اختصاصی برای ۷ مهمان · پیشنهاد'),
    _Reward('ناهار دونفره', '۵۰٬۰۰۰', Icons.restaurant_rounded, 'ULTRA EX', 'ناهار برای ۲ نفر در رویال ویلاژ'),
    _Reward('اتاق Âme du Poète · ۲ نفر', '۱۰۰٬۰۰۰', Icons.diamond_outlined, 'ULTRA EX VIP', 'پذیرایی VIP برای ۲ نفر در سالن Âme du Poète'),
  ];

  static const List<_Reward> more = [
    _Reward('۴۰٪ تخفیف', '۱۲۰٬۰۰۰', Icons.shopping_bag_outlined, 'ROYAL MALL', '۷ روز تخفیف تمام مغازه‌ها'),
    _Reward('۵۰٪ تخفیف', '۲۰۰٬۰۰۰', Icons.shopping_bag_outlined, 'ROYAL MALL', '۷ روز تخفیف تمام مغازه‌ها'),
    _Reward('۷۰٪ تخفیف', '۳۵۰٬۰۰۰', Icons.shopping_bag_outlined, 'ROYAL MALL', '۷ روز تخفیف تمام مغازه‌ها'),
  ];

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length:3,
    child:RcScaffold(
      appBar:AppBar(title:const Text('ROYAL REWARDS')),
      body:SafeArea(child:Column(children:[
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 6, 12, 8),
          child: _TreasuryHero(),
        ),
        const TabBar(labelColor:RcStyle.gold,unselectedLabelColor:Colors.white70,
          indicatorColor:RcStyle.gold,dividerColor:Color(0x55E8C36A),tabs:[
            Tab(text:'جوایز بزرگ'),Tab(text:'تخفیف‌ها'),Tab(text:'قهرمان ماه'),
          ]),
        const Expanded(child:TabBarView(children:[
          _RewardGallery(items:grand,products:true),
          _RewardGallery(items:more,products:false),
          SingleChildScrollView(padding:EdgeInsets.all(12),child:_MonthlyGiftPanel()),
        ])),
      ])),
    ),
  );
}

/// Live title over the original photographic treasury backdrop.
class _TreasuryHero extends StatelessWidget {
  const _TreasuryHero();
  static const asset = 'assets/image/royal_rewards_treasury.webp';

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: const RcJewelledFrame(),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 94,
        width: double.infinity,
        child: Stack(fit: StackFit.expand, children: [
          Image.asset(asset, fit: BoxFit.cover, alignment: const Alignment(0, .15),
            filterQuality: FilterQuality.high, excludeFromSemantics: true,
            errorBuilder: (_, __, ___) => const DecoratedBox(
              decoration: BoxDecoration(gradient: RcStyle.cardGradient))),
          const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
            begin: Alignment.centerLeft, end: Alignment.centerRight,
            colors: [Color(0xF402100A), Color(0xC4062015), Color(0x10020D08)],
            stops: [0, .6, 1],
          ))),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            child: Align(alignment: Alignment.centerLeft,
              child: FractionallySizedBox(widthFactor: .77,
                child: Column(mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                    FittedBox(fit: BoxFit.scaleDown,
                      child: const Text('THE ROYAL TREASURY',
                        style: TextStyle(color: Color(0xFFFFDF94), fontFamily: 'serif',
                          fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.5))),
                    const SizedBox(height: 5),
                    const Text('گنجینه اختصاصی رویال', textDirection: TextDirection.rtl,
                      style: TextStyle(color: Color(0xFFFFF0D8), fontSize: 14)),
                  ])))),
        ]),
      ),
    ),
  );
}

class _Reward {
  final String name;
  final String tickets;
  final IconData icon;
  final String brand;
  final String badge;
  const _Reward(this.name, this.tickets, this.icon,
      this.brand, this.badge);
}

class _MonthlyGiftPanel extends StatelessWidget {
  const _MonthlyGiftPanel();

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('rc:monthly-gift'),
    padding: const EdgeInsets.all(18),
    decoration: RcStyle.panel(radius: 26),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(borderRadius: BorderRadius.circular(18),
          child: AspectRatio(aspectRatio: 2.25,
            child: Image.asset('assets/image/royal_leaderboard_champions.webp',
              fit: BoxFit.cover, filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => const Center(
                child: RcLuxuryEmblem(icon: Icons.emoji_events_rounded, size: 72))))),
        const SizedBox(height: 10),
        const Text('ROYAL MONTHLY CHAMPION', textAlign: TextAlign.center,
          style: TextStyle(color: RcStyle.gold, fontSize: 22, fontFamily: 'serif', letterSpacing: 1.4)),
        const SizedBox(height: 8),
        const Text('فقط نفر اول جدول آنلاین ماهانه',
          textAlign: TextAlign.center, textDirection: TextDirection.rtl,
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        const Text('20,000 ROYAL TICKETS', textAlign: TextAlign.center,
          style: TextStyle(color: RcStyle.gold, fontSize: 25, fontWeight: FontWeight.w900)),
        const Text('تنها جایزه قهرمان ماه', textAlign: TextAlign.center,
          textDirection: TextDirection.rtl, style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 16),
        const Divider(color: RcStyle.gold),
        const ExpansionTile(
          title:Text('شرایط مسابقه ماهانه',textDirection:TextDirection.rtl,style:TextStyle(color:RcStyle.gold)),
          children:[Padding(padding:EdgeInsets.all(8),child:Text(
            'مسابقه مهارتی مستقل برای اعضا رایگان است. خرید پک و امتیاز بازی شانسی اثری بر نتیجه ندارد. فقط نفر اول ۲۰٬۰۰۰ تیکت دریافت می‌کند. در تساوی، کسی که مجموع نهایی را زودتر ثبت کرده اول است. زمان و شرایط نهایی پیش از آغاز اعلام می‌شود. رتبه ماه جدید مستقل است و موجودی محفوظ می‌ماند.',
            textDirection:TextDirection.rtl,textAlign:TextAlign.right,style:TextStyle(color:Colors.white70,height:1.6)))],
        ),
        const _MonthlyOnlineStatus(),
      ],
    ),
  );
}

/// Reads only the server-verified monthly contest, never local game totals.
class _MonthlyOnlineStatus extends StatefulWidget {
  const _MonthlyOnlineStatus();
  @override
  State<_MonthlyOnlineStatus> createState() => _MonthlyOnlineStatusState();
}

class _MonthlyOnlineStatusState extends State<_MonthlyOnlineStatus> {
  late final Stream<Map<String, dynamic>> _updates;

  @override
  void initState() {
    super.initState();
    _updates = _poll();
  }

  Stream<Map<String, dynamic>> _poll() async* {
    while (mounted) {
      try {
        final db = Supabase.instance.client;
        if (db.auth.currentUser == null) {
          final data=await db.rpc('rc_public_monthly_top10');
          if(data is! Map)throw const FormatException('Invalid campaign response');
          yield Map<String,dynamic>.from(data);
        } else {
          final data = await db.rpc('rc_monthly_status');
          if (data is! Map) throw const FormatException('Invalid campaign response');
          final status = Map<String, dynamic>.from(data);
          try {
            final awards = await db.rpc('rc_my_monthly_awards');
            if (awards is Map) {
              status['my_awarded_tickets'] = awards['total_awarded'];
              status['my_championships'] = awards['championships'];
            }
          } catch (_) {
            // Do not display a fabricated zero if the award API is offline.
          }
          try {
            final wallet = await db.rpc('rc_wallet');
            if (wallet is Map && wallet['tickets'] is num) {
              status['server_tickets'] = wallet['tickets'];
            }
          } catch (_) {
            // No local substitute for the authoritative server balance.
          }
          yield status;
        }
      } catch (_) {
        yield {'status': 'offline'};
      }
      await Future<void>.delayed(const Duration(seconds: 10));
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<Map<String, dynamic>>(
    stream: _updates,
    builder: (context, snap) {
      final data = snap.data ?? <String, dynamic>{};
      final status = data['status'];
      final active = status == 'active';
      final rows = data['top10'] is List ? data['top10'] as List : const [];
      final champions = data['champions'] is List ? data['champions'] as List : const [];
      final message = switch (status) {
        'active' => 'جدول آنلاین • نتایج تأییدشده',
        'draft' => 'برنامه آماده‌سازی شده؛ مسابقه هنوز آغاز نشده است.',
        'offline' => 'ارتباط با جدول آنلاین برقرار نیست.',
        _ => 'در حال دریافت وضعیت مسابقه…',
      };
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: RcStyle.panel(radius: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('MONTHLY TOP 10', textAlign: TextAlign.center,
              style: TextStyle(color: RcStyle.gold, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 8),
            Text(message, textDirection: TextDirection.rtl, textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70)),
            if (data['server_tickets'] is num)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text('موجودی کیف تیکت سرور: ${data['server_tickets']}',
                  textDirection: TextDirection.rtl, textAlign: TextAlign.center,
                  style: const TextStyle(color: RcStyle.gold, fontSize: 18, fontWeight: FontWeight.w700)),
              )
            else if (status == 'active' || status == 'draft')
              const Text('موجودی کیف سرور هنوز در دسترس نیست.',
                textDirection: TextDirection.rtl, textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60, fontSize: 12)),
            if (data['my_awarded_tickets'] is num)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text('مجموع پاداش قهرمانی من: ${data['my_awarded_tickets']} تیکت',
                  textDirection: TextDirection.rtl, textAlign: TextAlign.center,
                  style: const TextStyle(color: RcStyle.gold, fontWeight: FontWeight.w700)),
              ),
            if (data['my_championships'] is num)
              Text('تعداد قهرمانی من: ${data['my_championships']}',
                textDirection: TextDirection.rtl, textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70)),
            if (active && data['ends_at'] is String)
              Text('پایان (UTC): ${data['ends_at']}', textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white60, fontSize: 11)),
            if (rows.isEmpty)
              const Padding(padding: EdgeInsets.all(10),
                child: Text('هنوز نتیجه تأییدشده‌ای ثبت نشده است.',
                  textDirection: TextDirection.rtl, textAlign: TextAlign.center)),
            for (final row in rows.whereType<Map>())
              ListTile(dense: true,
                leading: Text('#${row['rank']}', style: const TextStyle(color: RcStyle.gold)),
                title: Text('${row['display_name']}', maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: Text('${row['points']}', style: const TextStyle(color: RcStyle.gold))),
            const Divider(color: RcStyle.gold),
            const Text('HALL OF FAME', textAlign: TextAlign.center,
              style: TextStyle(color: RcStyle.gold, fontWeight: FontWeight.bold)),
            if (champions.isEmpty)
              const Padding(padding: EdgeInsets.all(8),
                child: Text('هنوز قهرمانی ثبت نشده است.', textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl, style: TextStyle(color: Colors.white60))),
            for (final row in champions.whereType<Map>())
              ListTile(dense: true,
                leading: const Icon(Icons.emoji_events, color: RcStyle.gold),
                title: Text('${row['display_name']}', maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${row['bonus_tickets']} TICKETS',
                  style: const TextStyle(color: Colors.white70))),
          ],
        ),
      );
    },
  );
}


/// Every approved item is in one discoverable, responsive gallery. The
/// rewards remain draft goals; scrolling is for browsing, not redemption.
class _RewardGallery extends StatelessWidget {
  final List<_Reward> items;
  final bool products;
  const _RewardGallery({required this.items, required this.products});

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
    final cols = box.maxWidth >= 900 ? 4 : box.maxWidth >= 620 ? 3 : 2;
    final cardWidth = (box.maxWidth - 24 - (cols - 1) * 9) / cols;
    final cardHeight = (cardWidth * .93 + 82).clamp(185.0, 330.0).toDouble();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 5),
      child: Column(children: [
        Row(children: [
          Expanded(child: Text(products ? 'محصولات و هدایای پیشنهادی' : 'ROYAL MALL · هفت روز تخفیف',
            textDirection: TextDirection.rtl, maxLines: 2,
            style: const TextStyle(color: RcStyle.gold, fontSize: 12))),
          const SizedBox(width: 8),
          Text('${items.length} مورد', textDirection: TextDirection.rtl,
            style: const TextStyle(color: Color(0xFFE7D8B8), fontSize: 11)),
        ]),
        const SizedBox(height: 8),
        Expanded(child: GridView.builder(
          key: ValueKey(products ? 'rc:all-rewards-grid' : 'rc:discount-grid'),
          padding: const EdgeInsets.only(bottom: 8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols, mainAxisSpacing: 9, crossAxisSpacing: 9,
            mainAxisExtent: cardHeight,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => _RewardPhotoCard(
            key: ValueKey('rc:reward:${items[i].name}'), reward: items[i]),
        )),
        const SizedBox(height: 5),
        const Text('دریافت جایزه هنوز فعال نیست؛ موجودی و شرایط باید تأیید شوند.',
          textDirection: TextDirection.rtl, textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white60, fontSize: 10)),
      ]),
    );
  });
}

class _RewardPhotoCard extends StatelessWidget {
  final _Reward reward;
  const _RewardPhotoCard({super.key, required this.reward});
  static const remote=<String,String>{
    'iPhone 18 Pro Max':'https://www.fkaysmartphone.co.ke/web/image/625029-c40cb6ec/apple-iphone-18-pro-max-11.jpg',
    'Galaxy Z Fold8 Ultra':'https://cdn.shopify.com/s/files/1/0024/9803/5810/files/Fold8_Ultra_54d709ea-e61a-4d28-9814-ff49da2ede79.png?v=1784173266&width=1280',
    'Galaxy S26 Ultra':'https://cdn.shopify.com/s/files/1/0641/9388/8321/files/50097863_1045908.png?v=1772440243',
    'Galaxy Z Fold8':'https://shop.samsung.com/ie/images/products/30619/39368/2000x2000/H8Mid512.webp',
    'Galaxy Z Flip8':'https://t.vietgiaitri.com/2026/7/8/nhung-nang-cap-dang-chu-y-cua-samsung-galaxy-z-flip8-gia-tu-3199-trieu-tai-viet-nam-800x576-857-7739679.webp',
    'Galaxy Z Flip7':'https://ktstore.net/img/thumb/flip7_blue.png',
    'PlayStation 5':'https://gmedia.playstation.com/is/image/SIEPDC/ps5-slim-edition-left-image-block-01-en-24jun24?%24native%24=',
    'PS5 HD Camera':'https://gmedia.playstation.com/is/image/SIEPDC/hd-camera-video-block-ps5-01-en-14jul20?%24native%24=',
    'DJI Avata 2':'https://se-cdn.djiits.com/tpc/uploads/spu_bundle/cover/7b0aaa43cc6ad0897614e18434d8e10d%40small.png',
    'iPhone 17':'https://youget.pt/245640-large_default/apple-iphone-17-63-256gb-verde-salvia.jpg',
    'iPhone 17 Pro Max':'https://shopaz.vteximg.com.br/arquivos/ids/741984/-assets-vtex.catalog-images-products-8732184073ltclmZUaM5VUqorH67Dtfh3mAHxTsdbtZwqqJs___34d9314a05fc715eee14d5382788f364.jpg',
  };
  static const assets=<String,String>{
    'آبمیوه مخصوص سالن':'assets/image/imperial_fruit.webp',
    'دسر یا کیک کوچک':'assets/image/deal_dessert.png',
    'سورپرایز میز':'assets/image/rv_real_jardin.jpg',
    'ذهن‌خوانی دونفره':'assets/image/deal_live_music.png',
    'ارتقای VIP':'assets/image/rv_real_imperial.jpg',
    'Royal Gift Box':'assets/image/RC_Games_Luxury.png',
    'تجربه اختصاصی Royal Club':'assets/image/deal_vip_night.png',
    'دعوت اختصاصی':'assets/image/rv_real_grand.png',
    'RV Lounge Impérial Classique':'assets/image/rv_real_imperial.jpg',
    'ناهار دونفره':'assets/image/rv_real_grand.png',
    'اتاق Âme du Poète · ۲ نفر':'assets/image/rv_real_poete.jpg',
  };
  static const discountArt = <String,String>{
    '۴۰٪ تخفیف': 'assets/image/royal_rewards_discount40.webp',
    '۵۰٪ تخفیف': 'assets/image/royal_rewards_discount50.webp',
    '۷۰٪ تخفیف': 'assets/image/royal_rewards_discount70.webp',
  };

  Widget _image() {
    final discount = discountArt[reward.name];
    if (discount != null) {
      final percent = reward.name.split(' ').first;
      return Stack(fit: StackFit.expand, children: [
        Image.asset(discount, fit: BoxFit.cover, filterQuality: FilterQuality.high,
          excludeFromSemantics: true,
          errorBuilder: (_, __, ___) => const DecoratedBox(
            decoration: BoxDecoration(gradient: RcStyle.cardGradient))),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Colors.transparent, Color(0x08020D08), Color(0xEA020D08)],
          stops: [0, .46, 1],
        ))),
        Positioned(left: 5, right: 5, bottom: 8, child: Column(
          mainAxisSize: MainAxisSize.min, children: [
            FittedBox(fit: BoxFit.scaleDown, child: Text(percent,
              textDirection: TextDirection.rtl,
              style: const TextStyle(color: Color(0xFFFFDF94), fontSize: 35,
                fontFamily: 'serif', fontWeight: FontWeight.w900,
                shadows: [Shadow(color: Colors.black, blurRadius: 10)]))),
            const FittedBox(fit: BoxFit.scaleDown,
              child: Text('ROYAL MALL · 7 DAYS', maxLines: 1,
                style: TextStyle(color: Color(0xFFFFF0D8), fontSize: 9, letterSpacing: .6))),
          ],
        )),
      ]);
    }
    final url = remote[reward.name];
    final asset = assets[reward.name];
    final fallback = Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      RcLuxuryEmblem(icon: reward.icon, size: 48),
      const SizedBox(height: 4),
      const Text('تصویر در دسترس نیست', style: TextStyle(color: Colors.white70, fontSize: 10)),
    ]));
    if (url != null) {
      return Stack(fit: StackFit.expand, children: [
        const DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(
          center: Alignment(0, -.2), radius: 1.05,
          colors: [Color(0xFF305A45), Color(0xFF061B12), Color(0xFF020B07)],
        ))),
        Padding(padding: const EdgeInsets.all(7),
          child: ClipRRect(borderRadius: BorderRadius.circular(10),
            child: RoyalPrizePhoto(name: reward.name, url: url, fallback: fallback))),
      ]);
    }
    if (asset != null) return Image.asset(asset, fit: BoxFit.cover,
      filterQuality: FilterQuality.high, errorBuilder: (_, __, ___) => fallback);
    return fallback;
  }
  String get tariff=>reward.tickets.isEmpty?'تعرفه تعیین نشده':'${reward.tickets} RC TICKETS';
  void _details(BuildContext context)=>Navigator.of(context).push(MaterialPageRoute<void>(
    builder:(_)=>_RewardGoalPage(reward:reward,photo:_image()),
  ));
  @override
  Widget build(BuildContext context)=>CustomPaint(foregroundPainter:const RcJewelledFrame(),
    child:Material(color:Colors.transparent,borderRadius:BorderRadius.circular(20),child:Ink(
      decoration:RcStyle.panel(radius:20),child:InkWell(onTap:()=>_details(context),borderRadius:BorderRadius.circular(20),
        child:Padding(padding:const EdgeInsets.all(9),child:Column(children:[
          Expanded(child:ClipRRect(borderRadius:BorderRadius.circular(12),child:Container(
            width:double.infinity,
            decoration:const BoxDecoration(gradient:RadialGradient(colors:[Color(0xFF24543D),Color(0xFF06130D)])),
            child:_image()))),
          const SizedBox(height:6),
          Text(reward.brand,textAlign:TextAlign.center,maxLines:1,
            style:const TextStyle(color:RcStyle.gold,fontSize:9,letterSpacing:1)),
          Text(reward.name,textAlign:TextAlign.center,maxLines:2,overflow:TextOverflow.ellipsis,
            style:const TextStyle(color:Colors.white,fontSize:13,fontWeight:FontWeight.w700)),
          const SizedBox(height:3),
          Text(tariff,textAlign:TextAlign.center,maxLines:1,overflow:TextOverflow.ellipsis,
            style:const TextStyle(color:RcStyle.gold,fontSize:12,fontWeight:FontWeight.w800)),
        ]))))));
}

int? _rewardTarget(String value){
  const digits='۰۱۲۳۴۵۶۷۸۹';
  var ascii=value;
  for(var i=0;i<10;i++){ascii=ascii.replaceAll(digits[i],i.toString());}
  final n=int.tryParse(ascii.replaceAll('٬','').replaceAll(',','').trim());
  return n!=null&&n>0?n:null;
}
String _ticketNumber(int value){
  final raw=value.toString();
  return raw.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'),(_)=>',');
}

class _RewardGoalPage extends StatefulWidget {
  final _Reward reward;
  final Widget photo;
  const _RewardGoalPage({required this.reward,required this.photo});
  @override
  State<_RewardGoalPage> createState()=>_RewardGoalPageState();
}
class _RewardGoalPageState extends State<_RewardGoalPage>{
  int? _balance;
  int? _demo;
  String _status='در حال دریافت موجودی…';
  bool _busy=false;
  int _request=0;
  @override
  void initState(){super.initState();_refresh();}
  Future<void> _refresh()async{
    if(_busy)return;
    final request=++_request;
    setState((){_busy=true;_balance=null;_status='در حال دریافت موجودی…';});
    int? balance,demo;
    var status='موجودی در دسترس نیست؛ دوباره تلاش کنید.';
    try{demo=await RoyalScoreStore.ticketBalance();}catch(_){}
    try{
      final db=Supabase.instance.client;
      final user=db.auth.currentUser;
      if(user==null){status='برای مشاهده موجودی تأییدشده وارد حساب عضو شوید.';}
      else{
        final data=await db.rpc('rc_wallet');
        if(db.auth.currentUser?.id==user.id&&data is Map&&data['tickets'] is num){
          final n=data['tickets'] as num;
          if(n.isFinite&&n>=0&&n==n.toInt()){
            balance=n.toInt();status='موجودی کیف سرور';
          }
        }
      }
    }catch(_){}
    if(!mounted||request!=_request)return;
    setState((){_balance=balance;_demo=demo;_status=status;_busy=false;});
  }
  Widget _metric(String label,String value,{bool highlight=false})=>Expanded(
    child:Container(padding:const EdgeInsets.symmetric(vertical:14,horizontal:6),
      decoration:RcStyle.panel(radius:17),
      child:Column(children:[
        Text(label,textAlign:TextAlign.center,textDirection:TextDirection.rtl,
          style:const TextStyle(color:Colors.white70,fontSize:12)),
        const SizedBox(height:8),
        FittedBox(fit:BoxFit.scaleDown,child:Text(value,
          style:TextStyle(color:highlight?RcStyle.gold:Colors.white,fontSize:24,fontWeight:FontWeight.w900))),
      ])));
  @override
  Widget build(BuildContext context){
    final target=_rewardTarget(widget.reward.tickets);
    final balance=_balance;
    final remaining=target==null||balance==null?null:(target-balance).clamp(0,target).toInt();
    final progress=target==null||balance==null?null:(balance/target).clamp(0.0,1.0).toDouble();
    return RcScaffold(appBar:AppBar(title:const Text('ROYAL GOAL')),
      body:SafeArea(child:LayoutBuilder(builder:(context,box)=>Center(child:ConstrainedBox(
        constraints:const BoxConstraints(maxWidth:580),
        child:SingleChildScrollView(padding:const EdgeInsets.all(16),child:Column(
          crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            CustomPaint(foregroundPainter:const RcJewelledFrame(),
              child:Container(height:230,padding:const EdgeInsets.all(9),
                decoration:RcStyle.panel(radius:24),child:ClipRRect(
                  borderRadius:BorderRadius.circular(17),child:widget.photo))),
            const SizedBox(height:14),
            Text(widget.reward.name,textAlign:TextAlign.center,
              style:const TextStyle(color:RcStyle.gold,fontSize:23,fontWeight:FontWeight.w900)),
            Text(widget.reward.badge,textAlign:TextAlign.center,textDirection:TextDirection.rtl,
              style:const TextStyle(color:Colors.white70,fontSize:13)),
            const SizedBox(height:15),
            Row(children:[
              _metric('تیکت فعلی',balance==null?'—':_ticketNumber(balance)),
              const SizedBox(width:8),
              _metric('هدف تیکتی',target==null?'تعیین نشده':_ticketNumber(target),highlight:true),
            ]),
            const SizedBox(height:12),
            Container(padding:const EdgeInsets.all(16),decoration:RcStyle.panel(radius:20),
              child:Column(children:[
                const Text('ROYAL GOAL PROGRESS',style:TextStyle(color:RcStyle.gold,letterSpacing:1,fontWeight:FontWeight.bold)),
                const SizedBox(height:12),
                Text(progress==null?'—':'${(progress*100).toStringAsFixed(1)}%',
                  style:const TextStyle(color:RcStyle.gold,fontSize:32,fontWeight:FontWeight.w900)),
                const SizedBox(height:10),
                LinearProgressIndicator(value:progress??0,minHeight:9,
                  borderRadius:BorderRadius.circular(10),backgroundColor:Colors.white12,
                  valueColor:const AlwaysStoppedAnimation(RcStyle.gold)),
                const SizedBox(height:12),
                Text(remaining==null?'مانده تا هدف: نامشخص':remaining==0?'هدف عددی تکمیل شده':'${_ticketNumber(remaining)} تیکت تا هدف باقی مانده',
                  textDirection:TextDirection.rtl,textAlign:TextAlign.center,
                  style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w700)),
              ])),
            const SizedBox(height:10),
            Text(_status,textDirection:TextDirection.rtl,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white70)),
            if(_demo!=null)Text('تیکت سرگرمی این دستگاه: ${_ticketNumber(_demo!)} — جدا از موجودی سرور',
              textDirection:TextDirection.rtl,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white60,fontSize:11)),
            const SizedBox(height:8),
            OutlinedButton.icon(onPressed:_busy?null:_refresh,icon:const Icon(Icons.refresh),label:const Text('به‌روزرسانی موجودی')),
            const SizedBox(height:8),
            const Text('هدف کاتالوگ پیشنهادی است. رسیدن به عدد هدف به معنی امکان دریافت قطعی جایزه نیست؛ دریافت جایزه هنوز فعال نشده است.',
              textDirection:TextDirection.rtl,textAlign:TextAlign.center,style:TextStyle(color:Colors.white60,fontSize:12,height:1.6)),
          ])))))));
  }
}
