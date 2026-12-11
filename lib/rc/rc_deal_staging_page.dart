import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Staging-only client. All monetary/redeemable awards are server-authoritative.
/// Do not expose this page in production until compliance approval.
class RcDealStagingPage extends StatefulWidget {
  const RcDealStagingPage({super.key});
  @override
  State<RcDealStagingPage> createState() => _RcDealStagingPageState();
}

class _RcDealStagingPageState extends State<RcDealStagingPage> {
  static const gold = Color(0xFFE8C36A);
  final client = Supabase.instance.client;
  String? roundId;
  int? selected;
  final Map<int, int> opened = {};
  String status = 'برای شروع وارد حساب آزمایشی شوید';
  bool busy = false;
  int? finalAward;
  int? bankerOffer;
  final Set<int> rejectedStages = {};
  static const offerStages = <int>{6,11,15,18,20,21,22,23,24};
  int? tickets;
  int? points;
  List<dynamic> leaderboard = [];
  String? skillRound;
  String? skillGame;
  final Set<int> skillGuesses = {};
  int? skillTarget;
  bool skillFinished = false;
  int section = 0;

  Future<void> _call(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => status = error is PostgrestException && error.code == '23505'
        ? 'دور قبلی هنوز فعال است؛ دوباره ادامه بازی را بزنید.'
        : 'عملیات انجام نشد؛ اتصال یا موجودی را بررسی کنید.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void initState() { super.initState(); Future.microtask(_refresh); }

  Future<bool> _restoreDeal() async {
    final data = await client.rpc('rc_resume_deal');
    if (data is! Map || !mounted) return false;
    final values = data['opened'];
    setState(() {
      roundId = data['id'] as String;
      selected = (data['selected_case'] as num?)?.toInt();
      opened.clear();
      if (values is Map) {
        for (final entry in values.entries) {
          opened[int.parse(entry.key.toString())] = (entry.value as num).toInt();
        }
      }
      finalAward = null;
      bankerOffer = (data['banker_offer'] as num?)?.toInt();
      rejectedStages.clear();
      final stages = data['rejected_stages'];
      if (stages is List) rejectedStages.addAll(stages.whereType<num>().map((n) => n.toInt()));
      status = 'دور قبلی بازی بازیابی شد؛ بدون کسر تیکت مجدد.';
    });
    return true;
  }

  Future<void> _refresh() => _call(() async {
    final wallet = await client.rpc('rc_wallet');
    await _restoreDeal();
    final top = await client.rpc('rc_weekly_top10');
    if (mounted) setState(() {
      if (wallet is Map) {
        tickets = (wallet['tickets'] as num).toInt();
        points = (wallet['royal_points'] as num).toInt();
      }
      leaderboard = top is List ? top : [];
    });
  });

  Future<void> _startSkill(String game) => _call(() async {
    final id = await client.rpc('rc_start_skill',params:{'p_game':game});
    if (mounted) setState(() {
      skillRound = id as String; skillGame = game;
      skillGuesses.clear(); skillTarget = null; skillFinished = false;
      tickets = tickets == null ? null : tickets! - (game=='crown'?2:1);
      status = game=='crown' ? 'تاج را در ۹ صندوق پیدا کن' : 'نماد متفاوت را پیدا کن';
    });
  });

  Future<void> _guessSkill(int cell) => _call(() async {
    final result = await client.rpc('rc_guess_skill',params:{'p_round':skillRound,'p_cell':cell}) as Map;
    if (mounted) setState(() {
      skillGuesses.add(cell);
      skillFinished = result['finished']==true;
      if (skillFinished) {
        skillTarget = (result['target'] as num).toInt();
        points = (points ?? 0)+(result['award'] as num).toInt();
      }
      status = skillFinished ? 'پایان بازی · ${(result['award'] as num).toInt()} RP' : 'تلاش بعدی را انتخاب کن';
    });
  });

  Future<void> _claim() => _call(() async {
    final data = await client.rpc('rc_claim_daily') as Map;
    if (mounted) setState(() {
      tickets = (data['tickets'] as num).toInt();
      points = (data['royal_points'] as num).toInt();
      status = 'کیف پول آزمایشی به‌روزرسانی شد';
    });
  });

  Future<void> _start() => _call(() async {
    if (await _restoreDeal()) return;
    final id = await client.rpc('rc_start_deal') as String;
    if (mounted) setState(() {
      roundId = id;
      selected = null;
      opened.clear();
      finalAward = null;
      bankerOffer = null;
      rejectedStages.clear();
      tickets = tickets == null ? null : tickets! - 3;
      status = 'یکی از ۲۶ چمدان را برای خودت انتخاب کن';
    });
  });

  Future<void> _tap(int number) => _call(() async {
    final id = roundId;
    if (id == null || finalAward != null) return;
    if (selected == null) {
      await client.rpc('rc_select_deal_case', params: {
        'p_round': id, 'p_case': number,
      });
      if (mounted) setState(() {
        selected = number;
        status = 'چمدان $number مال شماست؛ حالا بقیه را باز کن';
      });
    } else if (number != selected && !opened.containsKey(number)) {
      final value = await client.rpc('rc_open_deal_case', params: {
        'p_round': id, 'p_case': number,
      });
      if (mounted) setState(() {
        opened[number] = (value as num).toInt();
        status = 'چمدان $number: $value RP';
      });
    }
  });

  Future<void> _offer() => _call(() async {
    if (roundId == null) return;
    final offer = await client.rpc('rc_banker_offer', params: {
      'p_round': roundId,
    });
    if (mounted) setState(() {
      bankerOffer = (offer as num).toInt();
      status = 'پیشنهاد بانکدار: $bankerOffer RP';
    });
  });

  Future<void> _decision(bool accept) => _call(() async {
    if (roundId == null || bankerOffer == null) return;
    final result = await client.rpc('rc_banker_decision', params: {
      'p_round': roundId, 'p_accept': accept,
    }) as Map;
    if (mounted) setState(() {
      if (result['settled'] == true) {
        finalAward = (result['royal_points'] as num).toInt();
        points = points == null ? null : points! + finalAward!;
        status = 'DEAL! $finalAward RP در کیف پول آزمایشی ثبت شد';
      } else {
        rejectedStages.add(opened.length);
        status = 'NO DEAL! بازی ادامه دارد';
      }
      bankerOffer = null;
    });
  });

  Future<void> _settle() => _call(() async {
    final id = roundId;
    if (id == null || opened.length != 25) return;
    final award = await client.rpc('rc_settle_final_case', params: {
      'p_round': id,
    });
    if (mounted) setState(() {
      finalAward = (award as num).toInt();
      points = points == null ? null : points! + finalAward!;
      status = 'برنده شدی: $finalAward RP — ثبت‌شده در سرور آزمایشی';
    });
  });

  Widget _button(String label, VoidCallback? action, {bool filled = false}) {
    final child = FittedBox(fit: BoxFit.scaleDown, child: Text(label,
      textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)));
    return SizedBox(height: 40, child: filled
      ? FilledButton(onPressed: action, child: child)
      : OutlinedButton(onPressed: action, child: child));
  }

  Widget _case(int n) {
    final isSelected = selected == n;
    final value = opened[n];
    final enabled = !busy && roundId != null && finalAward == null &&
      bankerOffer == null && !isSelected && value == null &&
      !(selected != null && offerStages.contains(opened.length) &&
        !rejectedStages.contains(opened.length));
    return Material(color: Colors.transparent, child: Ink(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: gold.withOpacity(.8)),
        gradient: LinearGradient(colors: isSelected
          ? const [Color(0xFF80511A),Color(0xFFBE923B)]
          : const [Color(0xFF1E4F3A),Color(0xFF061710)])),
      child: InkWell(onTap: enabled ? () => _tap(n) : null,
        borderRadius: BorderRadius.circular(9),
        child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Column(
          mainAxisSize: MainAxisSize.min, children: [
            Icon(value == null ? Icons.work_outline : Icons.lock_open,color:gold,size:20),
            Text(value == null ? '$n' : '$value RP',
              style: const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:13)),
            if (isSelected) const Text('MY CASE',style:TextStyle(color:Colors.white,fontSize:9)),
          ],
        ))),
      ),
    ));
  }

  Widget _dealPanel() {
    final needsOffer = selected != null && bankerOffer == null &&
      offerStages.contains(opened.length) && !rejectedStages.contains(opened.length) &&
      finalAward == null;
    return Column(children: [
      Row(children: [
        Expanded(child:_button('دریافت تیکت روزانه',busy?null:_claim)),
        const SizedBox(width:8),
        Expanded(child:_button(roundId != null && finalAward == null
          ? 'ادامه بازی' : 'شروع بازی · ۳ تیکت',busy?null:_start,filled:true)),
      ]),
      const SizedBox(height:8),
      Expanded(child: Column(children: [
        for (int row=0; row<5;row++)
          Expanded(child: Padding(padding: const EdgeInsets.only(bottom:5),
            child:Row(children: [
              for(int col=0;col<6;col++) ...[
                if(col>0)const SizedBox(width:5),
                Expanded(child:row*6+col<26 ? _case(row*6+col+1):const SizedBox.shrink()),
              ],
            ]))),
      ])),
      if (bankerOffer != null) ...[
        Text('BANKER OFFER: $bankerOffer RP',style:const TextStyle(color:gold,fontSize:20)),
        Row(children:[
          Expanded(child:_button('DEAL',busy?null:()=>_decision(true),filled:true)),
          const SizedBox(width:8),
          Expanded(child:_button('NO DEAL',busy?null:()=>_decision(false))),
        ]),
      ] else if(needsOffer)
        SizedBox(width:double.infinity,child:_button('تماس بانکدار · دریافت پیشنهاد',busy?null:_offer,filled:true))
      else
        SizedBox(width:double.infinity,child:_button('بازکردن چمدان نهایی و ثبت RP',
          busy || opened.length !=25 || finalAward !=null ? null : _settle)),
    ]);
  }

  Widget _skillPanel()=>Column(children:[
    Row(children:[
      Expanded(child:_button('CROWN · 2 TICKETS',busy || (skillRound!=null&&!skillFinished)?null:()=>_startSkill('crown'))),
      const SizedBox(width:8),
      Expanded(child:_button('FIND DIFFERENCE · 1 TICKET',busy || (skillRound!=null&&!skillFinished)?null:()=>_startSkill('difference'))),
    ]),
    const SizedBox(height:12),
    if(skillRound==null) const Expanded(child:Center(child:Text('بازی را انتخاب کنید',textDirection:TextDirection.rtl)))
    else Expanded(child:Column(children:[
      Text(skillGame=='crown'?'تاج پنهان':'نماد متفاوت',style:const TextStyle(color:gold)),
      const SizedBox(height:8),
      for(int row=0;row<3;row++)
        Expanded(child:Padding(padding:const EdgeInsets.only(bottom:8),child:Row(children:[
          for(int col=0;col<3;col++) ...[
            if(col>0)const SizedBox(width:8),
            Expanded(child: SizedBox.expand(child:OutlinedButton(
              onPressed:busy||skillFinished||skillGuesses.contains(row*3+col+1)?null:()=>_guessSkill(row*3+col+1),
              child:Icon(skillFinished&&skillTarget==row*3+col+1?Icons.workspace_premium:
                skillGuesses.contains(row*3+col+1)?Icons.close:Icons.inventory_2_outlined,color:gold)))),
          ],
        ]))),
    ])),
  ]);

  Widget _rankingPanel()=>Column(children:[
    SizedBox(width:double.infinity,child:_button('به‌روزرسانی رتبه‌بندی آزمایشی هفتگی',busy?null:_refresh)),
    const SizedBox(height:8),
    Expanded(child:leaderboard.isEmpty?const Center(child:Text('هنوز نتیجه‌ای ثبت نشده است')):
      Column(children:[
        for(int i=0;i<leaderboard.length&&i<10;i++)
          Expanded(child:Row(children:[
            Text('#${i+1}',style:const TextStyle(color:gold)),
            const SizedBox(width:12),
            Expanded(child:Text('${leaderboard[i]['display_name']}',maxLines:1,overflow:TextOverflow.ellipsis)),
            Text('${leaderboard[i]['weekly_points']} RP',style:const TextStyle(color:gold)),
          ])),
      ])),
  ]);

  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:const Color(0xFF061B15),
    body:SafeArea(child:LayoutBuilder(builder:(context,box){
      // A fixed design canvas scales proportionally within the safe viewport.
      // All 26 cases, controls and navigation are visible without scrolling.
      return Center(child:FittedBox(fit:BoxFit.contain,child:SizedBox(
        width:420,height:680,
        child:Padding(padding:const EdgeInsets.all(14),child:Column(children:[
          const Text('ROYAL ONE · RC TEST',style:TextStyle(color:gold,fontSize:18,letterSpacing:1)),
          const SizedBox(height:6),
          const Text('ROYAL POINTS',style:TextStyle(color:gold,fontSize:25,fontWeight:FontWeight.bold)),
          Text('تیکت: ${tickets??"—"}     RP: ${points??"—"}',
            style:const TextStyle(color:Colors.white,fontSize:18)),
          const Text('آزمایشی · جوایز واقعی غیرفعال',style:TextStyle(color:Colors.white70,fontSize:12)),
          SizedBox(height:44,child:Center(child:Text(status,maxLines:2,overflow:TextOverflow.ellipsis,
            textAlign:TextAlign.center,textDirection:TextDirection.rtl,style:const TextStyle(color:gold,fontSize:13)))),
          Row(children:[
            for(final item in const [(0,'DEAL'),(1,'GAMES'),(2,'TOP 10')])
              Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:3),
                child:_button(item.$2,()=>setState(()=>section=item.$1),filled:section==item.$1))),
          ]),
          const SizedBox(height:10),
          Expanded(child:switch(section){1=>_skillPanel(),2=>_rankingPanel(),_=>_dealPanel()}),
        ])),
      )));
    })),
  );
}
