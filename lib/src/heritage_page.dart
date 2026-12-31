import 'dart:math' as math;
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

const _jade = Color(0xFF071711);
const _panel = Color(0xFF103D32);
const _gold = Color(0xFFE7C77D);

void _open(BuildContext context, Widget page) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

class HeritagePage extends StatelessWidget {
  const HeritagePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _jade,
    body: Stack(fit: StackFit.expand, children: [
      const Positioned.fill(child: _HeritageCover()),
      Positioned(left: 2, top: MediaQuery.of(context).viewPadding.top + 2, child: IconButton(
        tooltip: 'بازگشت', color: _gold,
        style: IconButton.styleFrom(backgroundColor: const Color(0xB3071711)),
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.maybePop(context))),
    ]),
  );
}

const _father = 'assets/image/heritage_founder_original.webp';
const _son = 'assets/image/heritage_president_original.webp';
const _seal = 'assets/image/R1_sc_owner_logo.webp';

void _siteMenu(BuildContext context) => showModalBottomSheet<void>(
  context:context,backgroundColor:_jade,builder:(sheet)=>SafeArea(child:Column(
    mainAxisSize:MainAxisSize.min,children:[
      for(final entry in const {'home':'سایت کنسرسیوم سهند','branches':'ده شاخهٔ سهند','heritage':'میراث سهند'}.entries)
        ListTile(textColor:_gold,title:Text(entry.value,textAlign:TextAlign.right),
          onTap:(){Navigator.pop(sheet);_open(context,_ConsortiumSite(entry.key));}),
    ])));

class _HeritageCover extends StatelessWidget {
  const _HeritageCover();
  @override
  Widget build(BuildContext context) => SizedBox.expand(key:const Key('heritage:full-viewport'),
    child:Stack(fit:StackFit.expand,children:[
      const Image(image:AssetImage('assets/image/heritage_gala_approved.png'),fit:BoxFit.cover),
      const ColoredBox(color:Color(0xFA031C15)),const SafeArea(child:CustomPaint(painter:_Jade())),
      SafeArea(child:Center(child:ConstrainedBox(
        constraints:const BoxConstraints(maxWidth:620),
        child:Padding(padding:const EdgeInsets.fromLTRB(26,18,26,18),child:Column(children:[
          Expanded(flex:4,child:Center(child:TextButton(
            onPressed:()=>_siteMenu(context),child:const FittedBox(child:Column(mainAxisSize:MainAxisSize.min,children:[
              CustomPaint(painter:_Halo(),child:Image(image:AssetImage(_seal),width:88)),
              SizedBox(height:8),
              Text('SAHAND CONSORTIUM',style:TextStyle(color:_gold,letterSpacing:2,fontFamily:'serif',fontSize:20)),
              SizedBox(height:6),
              Text('کنسرسیوم سهند · از سال ۱۳۵۱',style:TextStyle(color:Colors.white,fontSize:15)),
            ]))))),
          for(final founder in [true,false])
            Expanded(flex:4,child:Padding(padding:const EdgeInsets.only(top:12),
              child:Container(padding:const EdgeInsets.all(2.4),decoration:BoxDecoration(gradient:_metal,borderRadius:BorderRadius.circular(26)),child:_PortraitCard(founder:founder)))),
          Expanded(flex:3,child:Center(child:FittedBox(fit:BoxFit.scaleDown,child:Column(mainAxisSize:MainAxisSize.min,children:[
            const SizedBox(height:14),
            DecoratedBox(decoration:BoxDecoration(gradient:_metal,borderRadius:BorderRadius.circular(40)),child:FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:Colors.transparent,foregroundColor:_jade,minimumSize:const Size(270,48)),
              onPressed:()=>_open(context,const _ConsortiumSite('branches')),icon:const Icon(Icons.public),label:const Text('۱۰ شاخهٔ کنسرسیوم'))),
            const SizedBox(height:6),
            TextButton.icon(onPressed:()=>_open(context,const _Origins()),icon:const Icon(Icons.factory_outlined,color:_gold,size:31),
              label:const Column(mainAxisSize:MainAxisSize.min,children:[
                Text('کارخانهٔ صنایع غذایی سهند · ۱۳۵۱',style:TextStyle(color:_gold,fontSize:17,fontWeight:FontWeight.bold)),
                Text('از کارخانه تا کنسرسیوم سهند',style:TextStyle(color:Colors.white,fontSize:13)),
              ])),
          ])))),
        ]))))),
    ]));
}

class _PortraitCard extends StatelessWidget {
  const _PortraitCard({required this.founder});
  final bool founder;
  @override
  Widget build(BuildContext context) {
    final tag=founder?'Founder':'President';
    final label=founder?'میراث پدر':'ریاست کنسرسیوم';
    return Material(color:_jade,clipBehavior:Clip.antiAlias,
      shape:RoundedRectangleBorder(side:const BorderSide(color:Color(0xFF704118),width:1.3),
        borderRadius:BorderRadius.circular(24)),
      child:Stack(fit:StackFit.expand,children:[
        Align(alignment:Alignment.centerRight,child:FractionallySizedBox(widthFactor:.74,heightFactor:1,
          child:Hero(tag:tag,child:_OriginalPortrait(founder:founder)))),
        const DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(
          colors:[_jade,Color(0xF9031711),Color(0x00031711)],stops:[0,.30,.62]))),
        Align(alignment:Alignment.centerLeft,child:FractionallySizedBox(widthFactor:.53,
          child:Padding(padding:const EdgeInsets.all(10),child:FittedBox(fit:BoxFit.scaleDown,
            child:Row(textDirection:TextDirection.ltr,children:[
              const Icon(Icons.chevron_left,color:_gold,size:32),
              Column(mainAxisSize:MainAxisSize.min,children:[
                Text(label,style:const TextStyle(color:_gold,fontWeight:FontWeight.bold,fontSize:26)),
                const SizedBox(height:8),
                Text(founder?'HERITAGE':'PRESIDENT',style:const TextStyle(color:_gold,letterSpacing:3,fontFamily:'serif')),
              ]),
            ]))))),
        Material(color:Colors.transparent,child:InkWell(key:ValueKey('heritage:target:$tag'),
          onTap:()=>_open(context,founder?const _FatherPage():const PresidentPage()),
          child:Semantics(button:true,label:label))),
      ]));
  }
}

class _OriginalPortrait extends StatelessWidget {
  const _OriginalPortrait({required this.founder});
  final bool founder;
  @override
  Widget build(BuildContext context) => FittedBox(fit:BoxFit.cover,clipBehavior:Clip.hardEdge,
    child:SizedBox(width:founder?1340:760,height:founder?1160:830,
      child:Stack(children:[
        Positioned(left:founder?0:-355,top:founder?-54:-38,
          width:founder?1536:1152,height:founder?1350:1536,
          child:Image.asset(founder?_father:_son,fit:BoxFit.fill,filterQuality:FilterQuality.high)),
      ])));
}

Widget _heading(BuildContext context,bool founder)=>SizedBox(
  height:(MediaQuery.sizeOf(context).height*.33).clamp(185.0,335.0).toDouble(),
  child:Stack(fit:StackFit.expand,children:[
    Align(alignment:Alignment.centerRight,child:FractionallySizedBox(widthFactor:.68,heightFactor:1,
      child:Hero(tag:founder?'Founder':'President',child:_OriginalPortrait(founder:founder)))),
    const DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(colors:[_jade,Color(0xF6071711),Colors.transparent],stops:[0,.33,.66]))),
    const DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,_jade],stops:[.81,1]))),
    Positioned(left:6,top:6,child:BackButton(color:_gold)),
    Positioned(right:8,top:6,child:IconButton(tooltip:'سایت سهند',onPressed:()=>_siteMenu(context),icon:Image.asset(_seal,width:40))),
    Align(alignment:const Alignment(-.92,.22),child:FractionallySizedBox(widthFactor:.46,child:FittedBox(fit:BoxFit.scaleDown,child:Column(mainAxisSize:MainAxisSize.min,children:[
      Text(founder?'میراث پدر':'حامد صفر',style:const TextStyle(fontSize:30,color:Colors.white,fontWeight:FontWeight.bold)),
      const SizedBox(height:7),
      Text(founder?'HERITAGE':'HAMED SAFAR',style:const TextStyle(color:_gold,fontFamily:'serif',letterSpacing:2,fontSize:17)),
      Container(height:1,width:100,color:_gold,margin:const EdgeInsets.symmetric(vertical:13)),
      Text(founder?'از سال ۱۳۵۱':'P R E S I D E N T',style:const TextStyle(color:_gold,fontFamily:'serif',fontSize:14)),
    ])))),
  ]));

Widget _row(IconData icon,String title,VoidCallback tap,{Key? key})=>Container(
  decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:Color(0x99BC904F)))),
  child:ListTile(key:key,minVerticalPadding:15,leading:Container(width:39,height:39,padding:const EdgeInsets.all(1.6),decoration:const BoxDecoration(shape:BoxShape.circle,gradient:_metal),
      child:DecoratedBox(decoration:const BoxDecoration(shape:BoxShape.circle,gradient:RadialGradient(colors:[Color(0xFF19614D),Color(0xFF001911)])),child:Icon(icon,color:_gold,size:23))),
    title:Text(title,style:const TextStyle(fontSize:18,color:Color(0xFFFFE6A8))),
    trailing:const Icon(Icons.chevron_left,color:_gold),onTap:tap));

Widget _profile(List<Widget> children)=>Scaffold(backgroundColor:_jade,body:SafeArea(
  child:CustomPaint(painter:const _Jade(),child:Directionality(textDirection:TextDirection.rtl,child:Center(child:ConstrainedBox(
    constraints:const BoxConstraints(maxWidth:660),child:ListView(padding:const EdgeInsets.fromLTRB(17,18,17,42),children:children)))))));

class _FatherPage extends StatelessWidget {
  const _FatherPage();
  @override
  Widget build(BuildContext context)=>_profile([
    _heading(context,true),
    _row(Icons.history,'تاریخچه سهند',()=>_open(context,const _Origins())),
    _row(Icons.photo_library_outlined,'تصاویر و خاطرات',()=>_open(context,_ArchivePage(
      title:'تصاویر و خاطرات',children:[
        InteractiveViewer(child:Image.asset(_father,fit:BoxFit.contain)),
        _row(Icons.menu_book,'روزی که پدرم را شناختم',()=>_open(context,const _Reader(8))),
      ]))),
  ]);
}

class _Reader extends StatefulWidget {
  final int start;
  final bool president;
  const _Reader(this.start,{this.president=false});
  @override
  State<_Reader> createState()=>_ReaderState();
}
class _ReaderState extends State<_Reader> {
  late int chapter=widget.start;
  double size=18;
  List<(String,String)> book=[];
  bool failed=false;
  @override
  void initState(){super.initState();loadBook();}
  Future<void> loadBook() async {
    try {
      final data=jsonDecode(await rootBundle.loadString('assets/heritage/volumes.json'));
      final rows=data[widget.president?'president':'founder'] as List;
      final items=rows.map((r)=>(r[0] as String,r[1] as String)).toList();
      if(items.isEmpty) throw const FormatException();
      if(mounted)setState((){book=items;if(chapter>=items.length)chapter=0;});
    } catch(_){if(mounted)setState(()=>failed=true);}
  }
  String label(int i)=>widget.president?'حامد صفر':i>0&&i<=10?'فصل '+['','اول','دوم','سوم','چهارم','پنجم','ششم','هفتم','هشتم','نهم','دهم'][i]:book[i].$1;
  Future<void> index() async {
    final i=await showModalBottomSheet<int>(context:context,backgroundColor:_jade,
      builder:(sheet)=>SafeArea(child:Directionality(textDirection:TextDirection.rtl,
        child:ListView.builder(itemCount:book.length,itemBuilder:(_,n)=>ListTile(
          title:Text(book[n].$1,style:TextStyle(color:n==chapter?_gold:Colors.white)),
          onTap:()=>Navigator.pop(sheet,n))))));
    if(i!=null&&mounted)setState(()=>chapter=i);
  }
  @override
  Widget build(BuildContext context){
    if(book.isEmpty)return Scaffold(backgroundColor:_jade,appBar:AppBar(backgroundColor:_jade,foregroundColor:_gold,
      actions:[IconButton(tooltip:'اندازه متن',onPressed:null,icon:const Icon(Icons.format_size)),IconButton(tooltip:'فهرست',onPressed:null,icon:const Icon(Icons.list))]),
      body:Center(child:Text(failed?'خطا در خواندن کتاب':'در حال بارگذاری…',style:const TextStyle(color:_gold))));
    final item=book[chapter];
    return Directionality(textDirection:TextDirection.rtl,child:Scaffold(backgroundColor:_jade,
      appBar:AppBar(backgroundColor:_jade,foregroundColor:_gold,title:Text(label(chapter)),
        actions:[IconButton(tooltip:'اندازه متن',icon:const Icon(Icons.format_size),onPressed:()=>setState(()=>size=size>=24?18:size+3)),
          IconButton(tooltip:'فهرست',icon:const Icon(Icons.list),onPressed:index)]),
      body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:690),
        child:ListView(key:ValueKey(chapter),padding:const EdgeInsets.fromLTRB(23,16,23,36),children:[
          if(widget.president||(chapter>0&&chapter<=10))Text(item.$1,textAlign:TextAlign.center,
            style:TextStyle(fontSize:size+6,color:_gold,height:1.7,fontWeight:FontWeight.bold)),
          const Divider(height:32,color:Color(0x66E7C77D)),
          for(final line in item.$2.trim().split('\n'))
            Padding(padding:const EdgeInsets.only(bottom:16),child:Text(line.replaceFirst(RegExp('^#'),''),
              textAlign:line.startsWith('#')?TextAlign.center:TextAlign.start,
              style:TextStyle(fontSize:size+(line.startsWith('#')?3:0),height:1.95,
                fontWeight:line.startsWith('#')?FontWeight.bold:FontWeight.normal,
                color:line.startsWith('#')?_gold:const Color(0xFFF6F0DD)))),
          Wrap(alignment:WrapAlignment.spaceBetween,children:[
            if(chapter>0)TextButton(onPressed:()=>setState(()=>chapter--),child:const Text('بخش قبل',style:TextStyle(color:_gold))),
            if(chapter+1<book.length)FilledButton(onPressed:()=>setState(()=>chapter++),
              style:FilledButton.styleFrom(backgroundColor:_gold,foregroundColor:_jade),child:const Text('بخش بعد'))
            else TextButton(onPressed:()=>Navigator.pop(context),child:Text(widget.president?'بازگشت به ریاست کنسرسیوم':'بازگشت به میراث پدر',style:const TextStyle(color:_gold))),
          ]),
        ]))))));
  }
}
class _ConsortiumSite extends StatefulWidget {
  const _ConsortiumSite(this.section);
  final String section;
  @override
  State<_ConsortiumSite> createState() => _ConsortiumSiteState();
}

class _ConsortiumSiteState extends State<_ConsortiumSite> {
  static final home = Uri.parse('https://www.sahand-consortium.com/');
  late final WebViewController web;
  bool failed = false, opened = false;
  bool trusted(Uri uri) => uri.scheme == 'https' &&
    (uri.host == home.host || uri.host == 'sahand-consortium.com');
  Future<void> external(Uri uri) async {
    try {
      if (await launchUrl(uri,mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('امکان باز کردن پیوند وجود ندارد')));
  }
  @override
  void initState() {
    super.initState();
    web=WebViewController();
    configure();
  }
  Future<void> configure() async {
    try {
      await web.setJavaScriptMode(JavaScriptMode.unrestricted);
      await web.setNavigationDelegate(NavigationDelegate(
        onNavigationRequest:(r) {
          final uri=Uri.tryParse(r.url);
          if(uri==null) return NavigationDecision.prevent;
          if(trusted(uri)) return NavigationDecision.navigate;
          if(r.isMainFrame && ['https','mailto','tel'].contains(uri.scheme)) external(uri);
          return NavigationDecision.prevent;
        },
        onWebResourceError:(e){
          if(e.isForMainFrame==true && mounted) setState(()=>failed=true);
        },
        onPageFinished:(url) async {
          if(!mounted || opened || !trusted(Uri.parse(url)) || widget.section=='home') return;
          final selector = switch(widget.section) {

            'branches' => 'button[aria-label="Open chapter index"]',
            _ => '',
          };
          try {
            final result=await web.runJavaScriptReturningResult("""
              (() => {
                const buttons=Array.from(document.querySelectorAll('button'));
                const target='$selector' ? document.querySelector('$selector') :
                  buttons.find(b=>b.textContent.includes('از پدر به پسر'));
                if (!target) return false;
                const enter=buttons.find(b=>b.textContent.includes('ورود به جهان سهند'));
                if(enter && enter.getClientRects().length) enter.click();
                setTimeout(()=>target.click(),650);
                return true;
              })()
            """);
            opened=result.toString()=='true';
          } catch (_) { /* Keep the native site menu available. */ }
        },
      ));
      if(mounted) await web.loadRequest(home);
    } catch (_) { if(mounted) setState(()=>failed=true); }
  }
  @override
  Widget build(BuildContext context)=>Scaffold(backgroundColor:_jade,
    appBar: AppBar(backgroundColor:_jade, foregroundColor:_gold,
      title:const Text('SAHAND',style:TextStyle(letterSpacing:3,fontFamily:'serif')),
      actions:[IconButton(icon:const Icon(Icons.open_in_browser),tooltip:'مرورگر',
        onPressed:()=>external(home))]),
    body:SafeArea(child:failed ? Center(child:FilledButton(
      onPressed:(){ setState((){failed=false;opened=false;});configure(); },
      child:const Text('تلاش دوباره برای اتصال به سهند'))) : WebViewWidget(controller:web)));

}
class _ArchiveTile extends StatelessWidget {
  const _ArchiveTile({super.key, required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.symmetric(vertical: 6),
    color: _panel,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: _gold, width: .7)),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      leading: Icon(icon, color: _gold, size: 28),
      title: Text(title, style: const TextStyle(color: _gold, fontSize: 18)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white70, height: 1.6)),
      trailing: const Icon(Icons.chevron_left, color: _gold),
      onTap: onTap,
    ),
  );
}

class _EducationPage extends StatelessWidget {
  const _EducationPage();

  @override
  Widget build(BuildContext context) {
    const entries = [
      ('کارشناسی ارشد مدیریت کسب‌وکار (MBA)', 'University of Wollongong in Dubai'),
      ('دکتری زبان فرانسه', 'PhD in French'),
      ('کارشناسی ارشد حسابداری', 'Master’s in Accounting'),
      ('زبان فرانسه', 'DALF C2'),
      ('زبان انگلیسی', 'IELTS 8.5 / 9'),
      ('زبان عربی', 'تسلط کامل'),
    ];
    return _ArchivePage(title: 'تحصیلات', children: [
      for (final (i, item) in entries.indexed) ...[
        if (i == 3)
          const Padding(padding: EdgeInsets.only(top: 16, bottom: 10),
            child: Text('مهارت‌های زبانی', style: TextStyle(color: _gold, fontSize: 21))),
        Semantics(container: true, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(item.$1, style: const TextStyle(color: Colors.white, height: 1.7, fontSize: 17)),
          Text(item.$2, textAlign: TextAlign.right,
            textDirection: i == 5 ? TextDirection.rtl : TextDirection.ltr,
            style: const TextStyle(color: _gold, height: 1.7, fontSize: 15)),
        ])),
        const Divider(color: Color(0x557C693F), height: 28),
      ],
    ]);
  }
}

class PresidentPage extends StatelessWidget {
  const PresidentPage({super.key});
  @override
  Widget build(BuildContext context)=>_profile([
    _heading(context,false),
    _row(Icons.school_outlined,'تحصیلات',()=>_open(context,const _EducationPage())),
    _row(Icons.auto_stories_outlined,'فلسفه مدیریت مرگ',()=>_open(context,const ManuscriptIndexPage()),key:const Key('president:philosophy')),
    _row(Icons.edit_note,'دست‌نوشته‌ها و اشعار',()=>_open(context,_ArchivePage(title:'دست‌نوشته‌ها و اشعار',children:[
      _row(Icons.book,'دست‌نوشته‌ها',()=>_open(context,const ManuscriptIndexPage())),
      _row(Icons.edit,'اشعار',()=>_open(context,const PoetryIndexPage()),key:const Key('president:poetry')),
    ]))),
    _row(Icons.extension_outlined,'مدیریت و استراتژی',()=>_open(context,const _Reader(5,president:true))),
    _row(Icons.public,'فعالیت‌های اقتصادی',()=>_open(context,const _ConsortiumSite('branches'))),
    _row(Icons.photo_library_outlined,'گالری شخصی',()=>_open(context,_ArchivePage(title:'گالری شخصی',
      children:[InteractiveViewer(child:Image.asset(_son,fit:BoxFit.contain))]))),
  ]);
}
class ManuscriptIndexPage extends StatelessWidget {
  const ManuscriptIndexPage({super.key});
  static const chapters = [
    'فلسفه مدیریت مرگ', 'مسیر سقوط', 'مدیریت مرگ چیست', 'مراحل مدیریت مرگ',
    'اصول شخصی من در مدیریت مرگ', 'تفاوت مدیریت بحران و مدیریت مرگ',
    'کاربرد مدیریت مرگ', 'نتیجه', 'سخن پایانی',
  ];
  @override
  Widget build(BuildContext context) => _ArchivePage(title: 'دست‌نوشته‌های من', children: [
    const Text('اثر ۰۱ / فلسفه مدیریت مرگ', style: TextStyle(color: _gold, fontSize: 24)),
    const SizedBox(height: 8),
    const Text('از فروپاشی تا احیا\nنظریه شخصی در تجارت و زندگی\nبه قلم رئیس کنسرسیوم', style: TextStyle(color: Colors.white70, height: 2, fontSize: 17)),
    const SizedBox(height: 18),
    _ArchiveTile(icon: Icons.auto_stories_outlined, title: 'مطالعه دست‌نوشته کامل', subtitle: 'Read manuscript · ۹ فصل', onTap: () => _open(context, const PhilosophyBookPage())),
    const Divider(height: 35, color: _gold),
    const Text('فهرست فصل‌ها', style: TextStyle(color: _gold, fontSize: 20)),
    for (var i = 0; i < chapters.length; i++)
      ListTile(title: Text(chapters[i], style: const TextStyle(color: Colors.white70)), leading: Text('${i + 1}', style: const TextStyle(color: _gold)), trailing: const Icon(Icons.chevron_left, color: _gold), onTap: () => _open(context, PhilosophyBookPage(chapter: i))),
  ]);
}

// Add author-approved poems here, preserving their exact text.
class _Poem {
  const _Poem(this.title, this.text);
  final String title;
  final String text;
}
class PoetryIndexPage extends StatelessWidget {
  const PoetryIndexPage({super.key});
  static const poems = <_Poem>[];
  @override
  Widget build(BuildContext context) => _ArchivePage(title: 'مجموعه اشعار', children: [
    const Text('POETRY COLLECTION', textAlign: TextAlign.center, style: TextStyle(color: _gold, letterSpacing: 2)),
    const SizedBox(height: 20),
    const Text('فهرست اشعار · Hamed Safar', style: TextStyle(color: _gold, fontSize: 21)),
    if (poems.isEmpty) const _EmptyArchive(),
    for (final poem in poems) _ArchiveTile(icon: Icons.menu_book, title: poem.title, subtitle: 'Hamed Safar', onTap: () => _open(context, _ArchivePage(title: poem.title, children: [
      Text(poem.text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 19, height: 2.3)),
      const SizedBox(height: 32), const Text('Hamed Safar', textAlign: TextAlign.center, style: TextStyle(color: _gold, fontStyle: FontStyle.italic)),
    ]))),
  ]);
}

class _EmptyArchive extends StatelessWidget {
  const _EmptyArchive();
  @override
  Widget build(BuildContext context) => const Padding(padding: EdgeInsets.symmetric(vertical: 40), child: Text('هنوز اثری در این فهرست منتشر نشده است.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 2)));
}
class _ArchivePage extends StatelessWidget {
  const _ArchivePage({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _jade,
    appBar: AppBar(backgroundColor: _jade, foregroundColor: _gold, title: Text(title)),
    body: Directionality(textDirection: TextDirection.rtl, child: ListView(padding: const EdgeInsets.all(24), children: children)),
  );
}

class PhilosophyBookPage extends StatefulWidget {
  const PhilosophyBookPage({super.key, this.chapter});
  final int? chapter;

  @override
  State<PhilosophyBookPage> createState() => _PhilosophyBookPageState();
}

class _PhilosophyBookPageState extends State<PhilosophyBookPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF071E1B))
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) async {
        final chapter = widget.chapter;
        if (chapter != null) {
          await _controller.runJavaScript("document.getElementById('chapter-$chapter')?.scrollIntoView();");
        }
      }))
      ..loadFlutterAsset('assets/heritage/philosophy_book.html');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF071E1B),
    appBar: AppBar(
      backgroundColor: const Color(0xFF071E1B),
      foregroundColor: const Color(0xFFE7C77D),
      title: const Text('فلسفه مدیریت مرگ'),
    ),
    body: WebViewWidget(controller: _controller),
  );
}

const _metal=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFBC8131),Color(0xFFFFF1BC),Color(0xFFCF9941),Color(0xFFFFEBAE),Color(0xFFAF7428)]);
class _Halo extends CustomPainter {
  const _Halo();
  @override
  void paint(Canvas canvas, Size size){
    canvas.translate(size.width/2,size.height/2);
    final pen=Paint()..color=const Color(0x88DAAA51)..strokeWidth=.5..style=PaintingStyle.stroke;
    for(int i=0;i<80;i++){
      canvas.drawOval(Rect.fromCenter(center:const Offset(20,0),width:88,height:52),pen);
      canvas.rotate(math.pi/40);
    }
  }
  @override
  bool shouldRepaint(_Halo old)=>false;
}
class _Jade extends CustomPainter {
  const _Jade();
  @override
  void paint(Canvas c,Size s){
    final r=Offset.zero&s;
    c.save();c.clipRect(r);
    c.drawRect(r,Paint()..shader=const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF03150F),Color(0xFF0A382D),Color(0xFF00150F),Color(0xFF05251C),Color(0xFF00100A)]).createShader(r));
    final rand=math.Random(1351);
    for(int i=0;i<50;i++){
      double y=rand.nextDouble()*s.height*1.6;
      final path=Path()..moveTo(0,y);
      for(double x=0;x<s.width;x+=7){
        y+=rand.nextDouble()*12-10;path.lineTo(x,y);
      }
      c.drawPath(path,Paint()..style=PaintingStyle.stroke..color=(i%9==0?const Color(0x429F8547):const Color(0x0C6DB697))..strokeWidth=(i%9==0 ? 0.7 : 2.2));
    }
    final pen=Paint()..shader=_metal.createShader(r)..style=PaintingStyle.stroke..strokeWidth=.8;
    for(final d in [5.0,8.0]){c.drawRect(r.deflate(d),pen);}
    for(int i=0;i<4;i++){
      c.save();c.translate(i.isOdd?s.width:0,i>1?s.height:0);
      c.scale(i.isOdd?-1.0:1.0,i>1?-1.0:1.0);
      c.translate(9,9);
      for(int j=0;j<=10;j++){
        final a=j*math.pi/20;
        c.drawLine(const Offset(6,6),Offset(6+22*math.cos(a),6+22*math.sin(a)),pen);
      }
      c.drawPath(Path()..moveTo(0,39)..lineTo(17,39)..lineTo(17,30)..lineTo(30,30)..lineTo(30,17)..lineTo(39,17)..lineTo(39,0),pen);
      c.drawCircle(const Offset(6,6),3,Paint()..color=const Color(0xFFFFEDBA));c.restore();
    }
    c.restore();
  }
  @override
  bool shouldRepaint(_Jade old)=>false;
}

class _Origins extends StatelessWidget {
  const _Origins();
  @override
  Widget build(BuildContext context)=>Scaffold(backgroundColor:_jade,
    appBar:AppBar(backgroundColor:_jade,foregroundColor:_gold,title:const Text('تاریخچهٔ سهند')),
    body:SafeArea(child:CustomPaint(painter:const _Jade(),child:Directionality(textDirection:TextDirection.rtl,
      child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:660),child:ListView(
        padding:const EdgeInsets.fromLTRB(30,40,30,46),children:[
          ClipRRect(borderRadius:BorderRadius.circular(15),child:Image.asset('assets/heritage/factory.jpg',
            fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.factory_outlined,size:85,color:_gold))),
          const Text('تصویرسازی از روزگار آغاز سهند',textAlign:TextAlign.center,style:TextStyle(color:Colors.white70,fontSize:12,height:2)),
          const Text('۱۳۵۱',textAlign:TextAlign.center,style:TextStyle(color:_gold,fontSize:38,height:1.6)),
          const Text('کارخانهٔ صنایع غذایی سهند',textAlign:TextAlign.center,style:TextStyle(color:_gold,fontSize:23,fontWeight:FontWeight.bold)),
          const Divider(color:_gold,height:32),
          const Text('در سال ۱۳۵۱، داستان سهند از صنعت کیک در تهران آغاز شد. آنچه در کارخانهٔ صنایع غذایی سهند پا گرفت، با آموختن و کارِ نسل‌هایی از صنعتگران گسترش یافت. بسیاری از آن‌ها بعدها خود صاحب کارخانه شدند.',style:TextStyle(color:Colors.white,fontSize:17,height:2)),
          const Text('«اینجا کارخانه نیست، دانشگاه سهند است.»',textAlign:TextAlign.center,style:TextStyle(color:_gold,fontSize:20,height:2.2)),
          const Text('امروز، کنسرسیوم سهند',textAlign:TextAlign.center,style:TextStyle(color:_gold,fontSize:22,height:2.5)),
          const Text('کارخانهٔ صنایع غذایی سهند در گذر سال‌ها به کنسرسیوم سهند تبدیل شد. امروز ده شاخهٔ این مجموعه، از صنایع غذایی و کشاورزی تا ساخت‌وساز، تجارت و مهمان‌نوازی، ادامهٔ همان راه‌اند.',style:TextStyle(color:Colors.white,fontSize:17,height:2)),
          _row(Icons.auto_stories_outlined,'روایت آغاز سهند',()=>_open(context,const _Reader(3))),
          _row(Icons.public,'۱۰ شاخهٔ کنسرسیوم',()=>_open(context,const _ConsortiumSite('branches'))),
        ])))))));
}
