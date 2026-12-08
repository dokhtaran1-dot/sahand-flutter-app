import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'royal_club_style.dart';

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
    _Reward('iPhone 18 Pro Max', '۹۰٬۰۰۰', Icons.phone_iphone_rounded, 'APPLE', 'جایزه بزرگ'),
    _Reward('Galaxy Z Fold8 Ultra', '۸۰٬۰۰۰', Icons.tablet_android_rounded, 'SAMSUNG', 'جایزه بزرگ'),
    _Reward('Galaxy S26 Ultra', '۶۵٬۰۰۰', Icons.smartphone_rounded, 'SAMSUNG', 'جایزه ویژه'),
    _Reward('Galaxy Z Flip7', '۴۵٬۰۰۰', Icons.flip_to_front_rounded, 'SAMSUNG', 'جایزه ویژه'),
    _Reward('PlayStation 5', '۳۰٬۰۰۰', Icons.sports_esports_rounded, 'SONY', 'جایزه ویژه'),
    _Reward('Galaxy Z Fold8', '', Icons.tablet_android_rounded, 'SAMSUNG', 'تعرفه تعیین نشده'),
    _Reward('Galaxy Z Flip8', '', Icons.flip_to_front_rounded, 'SAMSUNG', 'تعرفه تعیین نشده'),
    _Reward('iPhone 17', '', Icons.phone_iphone_rounded, 'APPLE', 'تعرفه تعیین نشده'),
    _Reward('iPhone 17 Pro Max', '', Icons.phone_iphone_rounded, 'APPLE', 'تعرفه تعیین نشده'),
    _Reward('PS5 HD Camera', '', Icons.camera_alt_outlined, 'SONY', 'تعرفه تعیین نشده'),
    _Reward('DJI Avata 2', '', Icons.flight_outlined, 'DJI', 'تعرفه تعیین نشده'),
  ];

  static const List<_Reward> more = [
    _Reward('آبمیوه مخصوص سالن', '۱۰۰', Icons.local_drink_outlined,
        'ROYAL VILLAGE', 'پذیرایی'),
    _Reward('دسر یا کیک کوچک', '۲۰۰', Icons.cake_outlined,
        'ROYAL VILLAGE', 'پذیرایی'),
    _Reward('سورپرایز میز', '۳۵۰', Icons.celebration_outlined,
        'ROYAL VILLAGE', 'تجربه'),
    _Reward('ذهن‌خوانی دونفره', '۵۰۰', Icons.auto_awesome_rounded,
        'ROYAL VILLAGE', 'تجربه'),
    _Reward('ارتقای VIP', '۷۵۰', Icons.star_border_rounded,
        'ROYAL CLUB', 'VIP'),
    _Reward('Royal Gift Box', '۱٬۰۰۰', Icons.card_giftcard_rounded,
        'ROYAL CLUB', 'هدیه'),
    _Reward('تجربه اختصاصی Royal Club', '۱٬۵۰۰',
        Icons.workspace_premium_outlined, 'ROYAL CLUB', 'VIP'),
    _Reward('دعوت اختصاصی', '۲٬۵۰۰', Icons.diamond_outlined,
        'ROYAL CLUB', 'VIP'),
  ];

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length:3,
    child:RcScaffold(
      appBar:AppBar(title:const Text('ROYAL REWARDS')),
      body:SafeArea(child:Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(12,6,12,8),
          child:CustomPaint(foregroundPainter:const RcJewelledFrame(),
            child:Container(decoration:RcStyle.panel(radius:19),padding:const EdgeInsets.all(12),
              child:const Row(children:[
                RcLuxuryEmblem(icon:Icons.diamond_outlined,size:48),
                SizedBox(width:12),
                Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text('THE ROYAL TREASURY',style:TextStyle(color:RcStyle.gold,fontFamily:'serif',fontSize:18,letterSpacing:1)),
                  Text('گنجینه اختصاصی رویال',textDirection:TextDirection.rtl,style:TextStyle(color:Colors.white,fontSize:13)),
                ])),
              ])))),
        const TabBar(labelColor:RcStyle.gold,unselectedLabelColor:Colors.white70,
          indicatorColor:RcStyle.gold,dividerColor:Color(0x55E8C36A),tabs:[
            Tab(text:'جوایز بزرگ'),Tab(text:'تجربه‌ها'),Tab(text:'قهرمان ماه'),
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
        const RcLuxuryEmblem(icon:Icons.emoji_events_rounded,size:72),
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


class _RewardGallery extends StatefulWidget {
  final List<_Reward> items;
  final bool products;
  const _RewardGallery({required this.items,required this.products});
  @override
  State<_RewardGallery> createState()=>_RewardGalleryState();
}
class _RewardGalleryState extends State<_RewardGallery> {
  int page=0;
  @override
  Widget build(BuildContext context)=>LayoutBuilder(builder:(context,box){
    final wide=box.maxWidth>650;
    final cols=wide?3:2;
    final count=cols*2;
    final pages=(widget.items.length/count).ceil();
    final current=page.clamp(0,pages-1).toInt();
    return Padding(padding:const EdgeInsets.fromLTRB(12,9,12,4),child:Column(children:[
      Text(widget.products?'محصولات منتخب · کاتالوگ پیشنهادی':'تجربه‌های اختصاصی · تصاویر نمایشی',
        textDirection:TextDirection.rtl,textAlign:TextAlign.center,
        style:const TextStyle(color:RcStyle.gold,fontSize:11)),
      const SizedBox(height:8),
      Expanded(child:Column(children:[
        for(int row=0;row<2;row++)
          Expanded(child:Padding(padding:const EdgeInsets.only(bottom:8),child:Row(children:[
            for(int col=0;col<cols;col++)...[
              if(col>0)const SizedBox(width:8),
              Expanded(child:current*count+row*cols+col<widget.items.length
                ?_RewardPhotoCard(reward:widget.items[current*count+row*cols+col])
                :const SizedBox.shrink()),
            ],
          ]))),
      ])),
      Row(mainAxisAlignment:MainAxisAlignment.center,children:[
        IconButton(onPressed:current>0?()=>setState(()=>page=current-1):null,
          tooltip:'صفحه قبل',icon:const Icon(Icons.chevron_left),color:RcStyle.gold),
        Text('${current+1} / $pages',style:const TextStyle(color:RcStyle.gold,fontWeight:FontWeight.bold)),
        IconButton(onPressed:current+1<pages?()=>setState(()=>page=current+1):null,
          tooltip:'صفحه بعد',icon:const Icon(Icons.chevron_right),color:RcStyle.gold),
      ]),
      const Text('دریافت جایزه هنوز فعال نیست؛ موجودی و شرایط باید تأیید شوند.',
        textDirection:TextDirection.rtl,textAlign:TextAlign.center,style:TextStyle(color:Colors.white60,fontSize:10)),
    ]));
  });
}

class _RewardPhotoCard extends StatelessWidget {
  final _Reward reward;
  const _RewardPhotoCard({required this.reward});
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
  };
  Widget _image(){
    final url=remote[reward.name];
    final asset=assets[reward.name];
    final fallback=Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
      RcLuxuryEmblem(icon:reward.icon,size:48),
      const SizedBox(height:4),
      const Text('تصویر در دسترس نیست',style:TextStyle(color:Colors.white70,fontSize:10)),
    ]));
    if(url!=null)return Image.network(url,fit:BoxFit.contain,filterQuality:FilterQuality.high,
      errorBuilder:(_,__,___)=>fallback,
      loadingBuilder:(_,child,progress)=>progress==null?child:const Center(child:CircularProgressIndicator(color:RcStyle.gold,strokeWidth:1.5)));
    if(asset!=null)return Image.asset(asset,fit:BoxFit.cover,filterQuality:FilterQuality.high,
      errorBuilder:(_,__,___)=>fallback);
    return fallback;
  }
  String get tariff=>reward.tickets.isEmpty?'تعرفه تعیین نشده':'${reward.tickets} RC TICKETS';
  void _details(BuildContext context)=>showDialog<void>(context:context,builder:(ctx)=>AlertDialog(
    backgroundColor:RcStyle.dark,
    title:Text(reward.name,style:const TextStyle(color:RcStyle.gold)),
    content:Column(mainAxisSize:MainAxisSize.min,children:[
      SizedBox(height:160,width:260,child:_image()),
      const SizedBox(height:12),Text(tariff,style:const TextStyle(color:RcStyle.gold,fontWeight:FontWeight.bold)),
      const SizedBox(height:8),
      Text(reward.name=='ذهن‌خوانی دونفره'
        ?'اجرای نمایشی ذهن‌خوانی (منتالیسم) برای دو نفر، پس از هماهنگی با مدیریت؛ تصویر نمایشی است.'
        :'این گزینه در کاتالوگ پیشنهادی است. دریافت جایزه پس از تأیید شرایط و موجودی ممکن خواهد بود.',
        textDirection:TextDirection.rtl,textAlign:TextAlign.center),
    ]),
    actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('بستن'))]));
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
