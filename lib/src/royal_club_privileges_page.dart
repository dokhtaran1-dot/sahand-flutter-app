import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'royal_loyalty_page.dart';
import 'royal_club_style.dart';
import 'royal_club_membership_page.dart';
import 'royal_village_page.dart';

import 'royal_games_page.dart';
import 'royal_rewards_page.dart';
import 'royal_score_store.dart';

class RoyalClubPrivilegesPage extends StatefulWidget {
  const RoyalClubPrivilegesPage({super.key});

  @override
  State<RoyalClubPrivilegesPage> createState() =>
      _RoyalClubPrivilegesPageState();
}

class _RoyalClubPrivilegesPageState extends State<RoyalClubPrivilegesPage> {
  static const gold = Color(0xFFE8C36A);

  int balance = 0;
  int lifetime = 0;
  bool loading = true;
  StreamSubscription<Map<String, int>>? _liveTickets;

  @override
  void initState() {
    super.initState();
    _load();
    RoyalScoreStore.revision.addListener(_reload);
    _liveTickets = RoyalScoreStore.liveTicketStats().listen((stats) {
      if (!mounted) return;
      setState(() {
        balance = stats['balance'] ?? 0;
        lifetime = stats['lifetime'] ?? 0;
        loading = false;
      });
    });
  }

  void _reload() => _load();

  Future<void> _load() async {
    final values = await Future.wait([
      RoyalScoreStore.ticketBalance(),
      RoyalScoreStore.lifetimeTickets(),
    ]);
    if (!mounted) return;
    setState(() {
      balance = values[0];
      lifetime = values[1];
      loading = false;
    });
  }

  @override
  void dispose() {
    RoyalScoreStore.revision.removeListener(_reload);
    _liveTickets?.cancel();
    super.dispose();
  }

  String get level {
    if (lifetime >= 15000) return 'DIAMOND';
    if (lifetime >= 5000) return 'BLACK';
    if (lifetime >= 1000) return 'GOLD';
    return 'SILVER';
  }

  int get nextTarget {
    if (lifetime < 1000) return 1000;
    if (lifetime < 5000) return 5000;
    if (lifetime < 15000) return 15000;
    return lifetime;
  }

  @override
  Widget build(BuildContext context) {
    final progress = nextTarget <= 0
        ? 1.0
        : (lifetime / nextTarget).clamp(0.0, 1.0).toDouble();

    return RcScaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF041B12),
        foregroundColor: gold,
        centerTitle: true,
        title: const Text(
          'ROYAL PRIVILEGES',
          style: TextStyle(letterSpacing: 1.6, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: RcStyle.panel(radius: 26),
              child: Column(
                children: [
                  const RcLuxuryEmblem(icon: Icons.workspace_premium_rounded, size: 70),
                  const SizedBox(height: 8),
                  Text(
                    loading ? '...' : level,
                    style: const TextStyle(
                      color: gold,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _Metric(
                          title: 'تیکت آزمایشی دستگاه',
                          value: loading ? '...' : '$balance',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Metric(
                          title: 'کل تیکت آزمایشی',
                          value: loading ? '...' : '$lifetime',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  LinearProgressIndicator(
                    value: loading ? 0 : progress,
                    minHeight: 7,
                    borderRadius: BorderRadius.circular(10),
                    backgroundColor: Colors.white12,
                    valueColor: const AlwaysStoppedAnimation(gold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    lifetime >= 15000
                        ? 'بالاترین سطح عضویت فعال است'
                        : 'تا سطح بعدی: ${nextTarget - lifetime} تیکت',
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const _ServerWalletPanel(),
            const SizedBox(height: 12),
            const RoyalLoyaltyLink(),
            const SizedBox(height: 22),
            const Text(
              'مزایای رویال کلاب',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            const _Privilege(
              icon: Icons.event_available_rounded,
              title: 'رزرو اولویت‌دار',
              body: 'دسترسی سریع‌تر به رزروها و تجربه‌های ویژه.',
              kind: 'priority_reservation',
              image: 'assets/image/rv_real_royal.jpg',
              detail: 'درخواست رزرو میز یا سالن با اولویت بررسی اعضا. تاریخ، ساعت، تعداد مهمان و سالن دلخواه را در توضیحات بنویسید. رزرو فقط پس از تأیید مدیریت قطعی است.',
            ),
            const _Privilege(
              icon: Icons.local_offer_rounded,
              title: 'پیشنهادهای اختصاصی',
              body: 'پیشنهادهای مخصوص اعضا و کمپین‌های محدود.',
              kind: 'exclusive_offer',
              image: 'assets/image/royal_club_explore_luxury.png',
              detail: 'درخواست استفاده از پیشنهادهای RC، RM و RV. تخفیف ثابت ۱۰٪ پیشنهادی است و فقط پس از فعال‌سازی کمپین و تأیید شرایط خرید اعمال می‌شود.',
            ),
            const _Privilege(
              icon: Icons.diamond_outlined,
              title: 'ارتقای تجربه VIP',
              body: 'مزایای ویژه متناسب با سطح عضویت و تیکت‌های کسب‌شده.',
              kind: 'vip_upgrade',
              image: 'assets/image/rv_real_imperial.jpg',
              detail: 'درخواست تجربه VIP، سالن خصوصی یا خدمات اختصاصی. سطح عضویت، ظرفیت سالن و شرایط خدمات توسط مدیریت بررسی می‌شود؛ ارتقا خودکار نیست.',
            ),
            const _Privilege(
              icon: Icons.celebration_outlined,
              title: 'رویدادها و سورپرایزها',
              body: 'دسترسی به رویدادها، بازی‌ها و جوایز Royal Club.',
              kind: 'event_surprise',
              image: 'assets/image/rv_real_grand.png',
              detail: 'درخواست سورپرایز میز، جشن تولد، هدیه اختصاصی، اجرای نمایشی ذهن‌خوانی یا سایر تجربه‌ها. نوع مراسم و تاریخ مدنظر را وارد کنید؛ هزینه و موجودی پس از تأیید مدیریت مشخص می‌شود.',
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RoyalRewardsPage(),
                      ),
                    ),
                    icon: const Icon(Icons.card_giftcard_rounded),
                    label: const Text('جوایز'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF13503A),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(54),
                      side: const BorderSide(color: gold),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RoyalGamesPage(),
                      ),
                    ),
                    icon: const Icon(Icons.sports_esports_rounded),
                    label: const Text('بازی‌ها'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF09281D),
                      foregroundColor: gold,
                      minimumSize: const Size.fromHeight(54),
                      side: const BorderSide(color: gold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String title;
  final String value;
  const _Metric({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(.35),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _RoyalGold.value),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFE8C36A),
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _Privilege extends StatelessWidget {
  final IconData icon;
  final String title,body,kind,image,detail;
  const _Privilege({required this.icon,required this.title,required this.body,required this.kind,
    required this.image,required this.detail});
  @override
  Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.only(bottom:12),
    child:CustomPaint(foregroundPainter:const RcJewelledFrame(),
      child:Material(color:Colors.transparent,borderRadius:BorderRadius.circular(20),child:Ink(
        decoration:RcStyle.panel(radius:20),
        child:InkWell(borderRadius:BorderRadius.circular(20),
          onTap:()=>Navigator.of(context).push(MaterialPageRoute<void>(
            builder:(_)=>_PrivilegeDetail(title:title,kind:kind,image:image,detail:detail,icon:icon))),
          child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            ClipRRect(borderRadius:const BorderRadius.vertical(top:Radius.circular(19)),
              child:SizedBox(height:118,child:Stack(fit:StackFit.expand,children:[
                Image.asset(image,fit:BoxFit.cover,filterQuality:FilterQuality.high),
                const DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(
                  begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Color(0xE6000905)]))),
                Positioned(right:13,bottom:9,child:Row(children:[
                  Text(title,style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w700)),
                  const SizedBox(width:8),RcLuxuryEmblem(icon:icon,size:43),
                ])),
              ]))),
            Padding(padding:const EdgeInsets.fromLTRB(12,10,12,12),child:Row(children:[
              const Icon(Icons.chevron_left,color:RcStyle.gold),
              const Text('جزئیات و درخواست',style:TextStyle(color:RcStyle.gold,fontSize:11)),
              const SizedBox(width:8),
              Expanded(child:Text(body,textDirection:TextDirection.rtl,textAlign:TextAlign.right,
                style:const TextStyle(color:Colors.white70,fontSize:12))),
            ])),
          ]))))));

}

class _PrivilegeDetail extends StatefulWidget {
  final String title,kind,image,detail;
  final IconData icon;
  const _PrivilegeDetail({required this.title,required this.kind,required this.image,
    required this.detail,required this.icon});
  @override
  State<_PrivilegeDetail> createState()=>_PrivilegeDetailState();
}
class _PrivilegeDetailState extends State<_PrivilegeDetail>{
  final note=TextEditingController();
  bool busy=false;
  String? latest;
  String message='';
  bool get signedIn {
    try{return Supabase.instance.client.auth.currentUser!=null;}catch(_){return false;}
  }
  @override
  void initState(){super.initState();_load();}
  @override
  void dispose(){note.dispose();super.dispose();}
  Future<void> _load() async {
    if(!signedIn)return;
    try{
      final rows=await Supabase.instance.client.from('rc_privilege_requests')
        .select('status').eq('kind',widget.kind).order('created_at',ascending:false).limit(1);
      if(mounted)setState(()=>latest=rows.isEmpty?null:rows.first['status'] as String?);
    }catch(_){if(mounted)setState(()=>message='دریافت وضعیت درخواست ممکن نیست.');}
  }
  Future<void> _send()async{
    if(busy||latest=='pending')return;
    if(!signedIn){
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder:(_)=>const RoyalClubMembershipPage()));
      if(mounted){setState((){});await _load();}
      return;
    }
    setState((){busy=true;message='';});
    try{
      await Supabase.instance.client.from('rc_privilege_requests').insert({
        'kind':widget.kind,'note':note.text.trim(),
      });
      if(mounted)setState((){latest='pending';message='درخواست روی سرور ثبت شد؛ در انتظار بررسی مدیریت.';});
    }on PostgrestException catch(e){
      if(mounted)setState(()=>message=e.code=='23505'
        ?'درخواست مشابه در انتظار بررسی است.'
        :e.code=='42501'?'ابتدا عضویت رویال کلاب را تکمیل کنید.':'ثبت درخواست انجام نشد؛ دوباره تلاش کنید.');
      if(e.code=='23505')await _load();
    }catch(_){if(mounted)setState(()=>message='ارتباط برقرار نشد؛ درخواست تأیید نشده است.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  String get status=>switch(latest){
    'pending'=>'در انتظار بررسی مدیریت','approved'=>'تأیید مدیریت','declined'=>'رد شده','fulfilled'=>'انجام شده',_=>'درخواستی ثبت نشده',
  };
  void _browse(){
    final Widget page=widget.kind=='exclusive_offer'?const RoyalLoyaltyPage()
      :widget.kind=='event_surprise'?const RoyalRewardsPage():const RoyalVillagePage();
    Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>page));
  }
  @override
  Widget build(BuildContext context)=>RcScaffold(
    appBar:AppBar(title:const Text('ROYAL PRIVILEGES')),
    body:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
      CustomPaint(foregroundPainter:const RcJewelledFrame(),child:ClipRRect(
        borderRadius:BorderRadius.circular(20),child:Image.asset(widget.image,height:165,fit:BoxFit.cover))),
      const SizedBox(height:15),
      Center(child:RcLuxuryEmblem(icon:widget.icon,size:66)),
      const SizedBox(height:8),
      Text(widget.title,textDirection:TextDirection.rtl,textAlign:TextAlign.center,
        style:const TextStyle(color:RcStyle.gold,fontSize:22,fontWeight:FontWeight.bold)),
      const SizedBox(height:12),
      Text(widget.detail,textDirection:TextDirection.rtl,textAlign:TextAlign.right,
        style:const TextStyle(color:Colors.white,height:1.8,fontSize:14)),
      const SizedBox(height:14),
      Text('وضعیت: $status',textDirection:TextDirection.rtl,textAlign:TextAlign.right,
        style:const TextStyle(color:RcStyle.gold,fontWeight:FontWeight.bold)),
      const SizedBox(height:12),
      TextField(controller:note,maxLines:3,maxLength:500,textDirection:TextDirection.rtl,
        decoration:const InputDecoration(labelText:'توضیحات درخواست (اختیاری)')),
      FilledButton.icon(onPressed:busy||latest=='pending'?null:_send,
        icon:const Icon(Icons.send_outlined),
        label:Text(busy?'در حال ثبت…':signedIn?'ثبت درخواست':'ورود و تکمیل عضویت')),
      if(message.isNotEmpty)Padding(padding:const EdgeInsets.all(9),child:Text(message,
        textDirection:TextDirection.rtl,textAlign:TextAlign.center,style:const TextStyle(color:RcStyle.gold))),
      const SizedBox(height:8),
      OutlinedButton(onPressed:_browse,child:Text(widget.kind=='exclusive_offer'?'مشاهده ROYAL STORE':
        widget.kind=='event_surprise'?'مشاهده جوایز':'مشاهده سالن‌های رویال ویلیج')),
    ])),
  );
}

class _RoyalGold {
  static const value = Color(0x66E8C36A);
}

class _ServerWalletPanel extends StatefulWidget {
  const _ServerWalletPanel();
  @override
  State<_ServerWalletPanel> createState() => _ServerWalletPanelState();
}
class _ServerWalletPanelState extends State<_ServerWalletPanel> {
  late final Stream<String> _wallet;
  @override
  void initState(){
    super.initState();
    _wallet=_poll();
  }
  Stream<String> _poll() async* {
    while(mounted){
      try{
        final db=Supabase.instance.client;
        if(db.auth.currentUser==null){
          yield 'برای مشاهده وارد حساب شوید';
        }else{
          final data=await db.rpc('rc_wallet');
          yield data is Map && data['tickets'] is num ? '${data['tickets']}' : 'هنوز ایجاد نشده';
        }
      }catch(_){yield 'ارتباط برقرار نیست';}
      await Future<void>.delayed(const Duration(seconds:10));
    }
  }
  @override
  Widget build(BuildContext context)=>Container(
    decoration:RcStyle.panel(),padding:const EdgeInsets.all(18),
    child:Column(children:[
      const Icon(Icons.account_balance_wallet_outlined,color:RcStyle.gold,size:32),
      const SizedBox(height:8),
      const Text('موجودی تأییدشده کیف سرور',textDirection:TextDirection.rtl,
        style:TextStyle(color:RcStyle.gold,fontSize:18,fontWeight:FontWeight.w700)),
      StreamBuilder<String>(stream:_wallet,builder:(context,snap)=>Text(snap.data??'در حال دریافت…',
        textDirection:TextDirection.rtl,textAlign:TextAlign.center,
        style:const TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.bold))),
      const Text('تیکت آزمایشی دستگاه با اعتبار سرور جمع نمی‌شود.',textDirection:TextDirection.rtl,
        textAlign:TextAlign.center,style:TextStyle(color:Colors.white70,fontSize:12)),
    ]),
  );
}
