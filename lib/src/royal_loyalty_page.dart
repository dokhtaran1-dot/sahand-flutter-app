import 'package:flutter/material.dart';
import 'royal_club_style.dart';
import 'royal_club_membership_page.dart';

/// Draft catalog only: live offers must be enabled and validated by the server.
class RoyalLoyaltyPage extends StatefulWidget {
  const RoyalLoyaltyPage({super.key});
  static const int discountPercent = 10;
  static const packs = <(String, int?, int?)>[
    ('SILVER', 59000, 5),
    ('GOLD', 119000, 10),
    ('BLACK VIP', 229000, 20),
    ('DIAMOND', null, null),
  ];
  static int memberPrice(int amount) => amount * (100 - discountPercent) ~/ 100;
  static String money(int amount) {
    final digits = amount.toString();
    final formatted = digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '٬');
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    return formatted.replaceAllMapped(RegExp(r'[0-9]'), (m) => fa[int.parse(m[0]!)]);
  }
  @override
  State<RoyalLoyaltyPage> createState() => _RoyalLoyaltyPageState();
}

class _RoyalLoyaltyPageState extends State<RoyalLoyaltyPage> {
  int tab = 0;
  static const benefits = [
    ('RM · ROYAL MALL','خرید از فروشگاه‌های طرف قرارداد',Icons.shopping_bag_outlined),
    ('RV · ROYAL VILLAGE','خرید و خدمات مشمول در کافه',Icons.restaurant_outlined),
    ('RC · ROYAL CLUB','پک‌های دیجیتال و خدمات مشمول',Icons.card_membership_outlined),
    ('RE / RS / RH / SC','پیشنهادهای مشمول سایر بخش‌ها',Icons.diamond_outlined),
  ];

  @override
  Widget build(BuildContext context) => RcScaffold(
    appBar: AppBar(title: const Text('ROYAL STORE')),
    body: SafeArea(child: LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth > 640 && box.maxWidth > box.maxHeight;
      return Center(child: FittedBox(fit: BoxFit.contain,
        child: SizedBox(width: wide ? 920 : 400, height: wide ? 600 : 820,
          child: Padding(padding: const EdgeInsets.all(14), child: Column(children: [
            const _StoreHeader(),
            const SizedBox(height: 12),
            Row(children: [
              for (final item in const [(0, 'پک‌های تیکت'), (1, 'مزایای اعضا')])
                Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _StoreTab(label: item.$2, selected: tab == item.$1,
                    onTap: () => setState(() => tab = item.$1)))),
            ]),
            const SizedBox(height: 14),
            Expanded(child: tab == 0 ? (wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (int i=0; i<RoyalLoyaltyPage.packs.length; i++) ...[
                    if(i>0) const SizedBox(width: 10),
                    Expanded(child: _PackCard(index: i, wide: true)),
                  ],
                ])
              : Column(children: [
                  for (int i=0; i<RoyalLoyaltyPage.packs.length; i++) ...[
                    if(i>0) const SizedBox(height: 10),
                    Expanded(child: _PackCard(index: i, wide: false)),
                  ],
                ]))
              : Column(children: [
                for(final item in benefits)
                  Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 8),
                    child: Container(decoration: RcStyle.panel(radius: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(children: [
                        RcLuxuryEmblem(icon: item.$3, size: 44),
                        const SizedBox(width: 12),
                        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(item.$1, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: RcStyle.gold, fontWeight: FontWeight.w700)),
                            Text(item.$2, textDirection: TextDirection.rtl, maxLines: 2,
                              style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ])),
                      ])))),
                SizedBox(width: double.infinity, child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const RoyalClubMembershipPage())),
                  icon: const Icon(Icons.workspace_premium_outlined),
                  label: const Text('عضویت در باشگاه مشتریان'))),
              ])),
            const SizedBox(height: 12),
            const Text('تعرفه و تخفیف پیشنهادی · خرید هنوز فعال نیست',
              textDirection: TextDirection.rtl, textAlign: TextAlign.center,
              style: TextStyle(color: RcStyle.gold, fontSize: 12)),
            const SizedBox(height: 4),
            const Text('تیکت سرگرمی قابل تبدیل به جایزه واقعی نیست.',
              textDirection: TextDirection.rtl, textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 11)),
          ])),
        ),
      ));
    })),
  );
}

class _StoreHeader extends StatelessWidget {
  const _StoreHeader();
  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter:const RcJewelledFrame(),
    child:Container(
      padding:const EdgeInsets.fromLTRB(17,12,17,12),
      decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),
        gradient:const RadialGradient(center:Alignment(-.8,-1),radius:1.7,
          colors:[Color(0xFF225E40),Color(0xFF071F15),Color(0xFF010906)])),
      child:const Row(children:[
        RcLuxuryEmblem(icon:Icons.card_giftcard_rounded,size:72),
        SizedBox(width:13),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('ROYAL STORE',style:TextStyle(color:RcStyle.gold,fontFamily:'serif',fontSize:23,letterSpacing:2)),
          Text('THE PRIVATE COLLECTION',style:TextStyle(color:Color(0xFFF0E0BD),fontSize:10,letterSpacing:1.4)),
          SizedBox(height:5),
          Text('فروشگاه اختصاصی رویال',textDirection:TextDirection.rtl,style:TextStyle(color:Colors.white,fontSize:14)),
          Text('۱۰٪ تخفیف پیشنهادی اعضا',textDirection:TextDirection.rtl,style:TextStyle(color:RcStyle.gold,fontSize:11)),
        ])),
      ]),
    ),
  );
}

class _StoreTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _StoreTab({required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(color: Colors.transparent,
    child: Ink(decoration: BoxDecoration(
      gradient: selected ? const LinearGradient(colors: [Color(0xFFFFE6A3),Color(0xFFB88B3D)]) : RcStyle.cardGradient,
      border: Border.all(color: RcStyle.gold), borderRadius: BorderRadius.circular(14)),
      child: InkWell(onTap: onTap,borderRadius: BorderRadius.circular(14),
        child: Padding(padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(label,textAlign: TextAlign.center,
            style: TextStyle(color: selected ? RcStyle.dark : RcStyle.gold,fontWeight: FontWeight.w700))))));
}

class _PackCard extends StatelessWidget {
  final int index;
  final bool wide;
  const _PackCard({required this.index, required this.wide});
  static const accents = [Color(0xFFDCE7E8),Color(0xFFF0CB73),Color(0xFFE9CB8D),Color(0xFFB7F1FF)];
  static const palettes = [
    [Color(0xFF44585B),Color(0xFF16272B),Color(0xFF0A1114)],
    [Color(0xFF584016),Color(0xFF292009),Color(0xFF120D04)],
    [Color(0xFF27282D),Color(0xFF08090C),Color(0xFF17140D)],
    [Color(0xFF19547A),Color(0xFF071831),Color(0xFF113754)],
  ];
  @override
  Widget build(BuildContext context) {
    final pack = RoyalLoyaltyPage.packs[index];
    final accent = accents[index];
    final icon = [Icons.confirmation_number_outlined,Icons.workspace_premium_outlined,Icons.diamond_outlined,Icons.diamond_rounded][index];
    final identity = Column(mainAxisAlignment:MainAxisAlignment.center,children:[
      RcLuxuryEmblem(icon:icon,size:wide?90:58,accent:accent),
      const SizedBox(height:5),
      FittedBox(fit:BoxFit.scaleDown,child:Text(pack.$1,style:TextStyle(
        color:accent,fontFamily:'serif',fontSize:16,fontWeight:FontWeight.w700,letterSpacing:1.4))),
      Text('ROYAL EDITION',style:TextStyle(color:accent.withOpacity(.85),fontSize:7,letterSpacing:1.1)),
    ]);
    final prices=pack.$2==null ? Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.end,children:[
      Text('به‌زودی',style:TextStyle(color:accent,fontSize:19,fontWeight:FontWeight.bold)),
      const Text('بستهٔ تیکت الماس',textDirection:TextDirection.rtl,style:TextStyle(color:Colors.white70,fontSize:13)),
    ]) : Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.end,children:[
      Row(mainAxisAlignment:MainAxisAlignment.end,children:[
        Text('تیکت سرگرمی',style:TextStyle(color:accent,fontSize:10,letterSpacing:.8)),
        const SizedBox(width:7),
        Text(RoyalLoyaltyPage.money(pack.$3!),style:TextStyle(color:accent,fontFamily:'serif',fontSize:28,fontWeight:FontWeight.w800,height:1)),
      ]),
      const SizedBox(height:4),
      Text('قیمت عادی: ${RoyalLoyaltyPage.money(pack.$2!)} تومان',textDirection:TextDirection.rtl,
        style:const TextStyle(color:Colors.white70,fontSize:11)),
      const SizedBox(height:4),
      Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),
        decoration:BoxDecoration(borderRadius:BorderRadius.circular(7),
          gradient:LinearGradient(colors:[accent.withOpacity(.18),const Color(0x88000000)]),
          border:Border.all(color:accent.withOpacity(.5),width:.7)),
        child:Text('اعضا: ${RoyalLoyaltyPage.money(RoyalLoyaltyPage.memberPrice(pack.$2!))} تومان',
          textDirection:TextDirection.rtl,style:TextStyle(color:accent,fontSize:14,fontWeight:FontWeight.w800))),
    ]);
    return CustomPaint(foregroundPainter:RcJewelledFrame(metal:accent),
      child:Container(key:ValueKey('store:pack:${pack.$1}'),
        decoration:BoxDecoration(
          borderRadius:BorderRadius.circular(20),
          gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:palettes[index]),
          boxShadow:[BoxShadow(color:accent.withOpacity(.23),blurRadius:11),
            const BoxShadow(color:Color(0xCC000000),blurRadius:13,offset:Offset(0,5))]),
        child:ClipRRect(borderRadius:BorderRadius.circular(20),child:Stack(fit:StackFit.expand,children:[
          const CustomPaint(painter:RcMarblePainter()),
          Padding(padding:const EdgeInsets.all(12),
            child:wide?Column(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[
              Flexible(child:FittedBox(fit:BoxFit.scaleDown,child:SizedBox(width:186,child:identity))),Divider(color:accent.withOpacity(.55)),Flexible(child:FittedBox(fit:BoxFit.scaleDown,child:SizedBox(width:186,child:prices))),
            ]):Row(children:[
              SizedBox(width:96,child:FittedBox(fit:BoxFit.scaleDown,child:SizedBox(width:96,child:identity))),
              Container(width:1,height:70,decoration:BoxDecoration(gradient:LinearGradient(
                begin:Alignment.topCenter,end:Alignment.bottomCenter,
                colors:[Colors.transparent,accent,Colors.transparent]))),
              const SizedBox(width:10),Expanded(child:FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerRight,child:SizedBox(width:241,child:prices))),
            ])),
        ])),
      ),
    );
  }
}

class RoyalLoyaltyLink extends StatelessWidget {
  const RoyalLoyaltyLink({super.key});
  @override
  Widget build(BuildContext context) => Container(
    decoration: RcStyle.panel(radius: 18),
    child: ListTile(
      leading: const RcLuxuryEmblem(icon: Icons.card_giftcard_outlined, size: 42),
      title: const Text('ROYAL STORE', style: TextStyle(color: RcStyle.gold,fontWeight: FontWeight.w700,fontFamily: 'serif')),
      subtitle: const Text('فروشگاه و تخفیف اعضا',textDirection: TextDirection.rtl),
      trailing: const Icon(Icons.chevron_right,color: RcStyle.gold),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RoyalLoyaltyPage())),
    ),
  );
}

