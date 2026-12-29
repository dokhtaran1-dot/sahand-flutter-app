import 'dart:math' as math;
import 'package:flutter/material.dart';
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
  Widget build(BuildContext context)=>Scaffold(backgroundColor:_jade,
    body: SizedBox.expand(key:const Key('heritage:full-viewport'),
      child: SafeArea(child: CustomPaint(painter:const _Jade(),child: Stack(children:[
        Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:620),
          child:Directionality(textDirection:TextDirection.rtl,child:Padding(
            padding:const EdgeInsets.fromLTRB(26,35,26,32),child:Column(children:[
              Expanded(flex:5,child:Center(child:FittedBox(fit:BoxFit.scaleDown,child:Column(mainAxisSize:MainAxisSize.min,children:[
                const CustomPaint(painter:_Halo(),child:Image(image:AssetImage('assets/image/R1_sc_owner_logo.webp'),width:86)),
                const SizedBox(height:18),
                const Text('SAHAND CONSORTIUM',style:TextStyle(color:_gold,letterSpacing:2,fontFamily:'serif',fontSize:24)),
                const SizedBox(height:8),
                const Text('کنسرسیوم سهند',style:TextStyle(fontSize:19,color:Colors.white)),
              ])))),
              Expanded(flex:5,child:_portrait(context,true)),
              const SizedBox(height:10),
              Expanded(flex:5,child:_portrait(context,false)),
              Expanded(flex:4,child:FittedBox(fit:BoxFit.contain,child:SizedBox(width:340,child:Column(mainAxisSize:MainAxisSize.min,children:[
                _row(Icons.school_outlined,'تحصیلات و سوابق',()=>_open(context,const _Education())),
                _row(Icons.edit_note,'مجموعه اشعار',()=>_open(context,const PoetryIndexPage())),
              ])))),
            ]))))),
        const Positioned(left:15,top:15,child:BackButton(color:_gold)),
      ])))));
}
Widget _portrait(BuildContext context,bool founder) {
  final title=founder?'تاریخچهٔ سهند از ۱۳۵۱':'فلسفه مدیریت مرگ';
  final path=founder?'assets/image/heritage_founder_original.webp':'assets/image/heritage_president_original.webp';
  return Container(
    padding:const EdgeInsets.all(2),
    decoration:BoxDecoration(gradient:_metal,borderRadius:BorderRadius.circular(22)),
    child:ClipRRect(borderRadius:BorderRadius.circular(20),child:Stack(fit:StackFit.expand,children:[
      const ColoredBox(color:_jade),
      LayoutBuilder(builder:(context,box){
        // Keep the entire head inside the card even when the fold opens.
        final width=math.min(box.maxWidth*.545,box.maxHeight*1.22);
        return Align(alignment:Alignment.centerRight,child:SizedBox(width:width,height:box.maxHeight,
          child:ShaderMask(blendMode:BlendMode.dstIn,
            shaderCallback:(r)=>const LinearGradient(colors:[Colors.transparent,Colors.white,Colors.white],stops:[0,.28,1]).createShader(r),
            child:Image.asset(path,fit:BoxFit.cover,
              key:Key(founder?'sc:father-photo':'sc:president-photo'),
              alignment:founder?const Alignment(-.35,-.84):const Alignment(.2,-.92)))));
      }),
      Align(alignment:const Alignment(-.92,0),child:FractionallySizedBox(widthFactor:.48,
        child:FittedBox(fit:BoxFit.scaleDown,child:Column(mainAxisSize:MainAxisSize.min,children:[
          Text(title,style:const TextStyle(color:_gold,fontSize:23,fontWeight:FontWeight.bold)),
          Container(height:1,width:100,color:_gold,margin:const EdgeInsets.symmetric(vertical:10)),
          Text(founder?'میراث سهند':'از فروپاشی تا احیا · ۹ فصل',style:const TextStyle(fontSize:16,color:Colors.white)),
          const Icon(Icons.chevron_left,color:_gold),
        ])))),
      Material(color:Colors.transparent,child:InkWell(key:Key(founder?'sc:history':'sc:book'),
        onTap:()=>_open(context,founder?const _Origins():const ManuscriptIndexPage()),
        child:Semantics(button:true,label:title))),
    ])));
}

class _Education extends StatelessWidget {
  const _Education();

  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:_jade,
    appBar:AppBar(backgroundColor:_jade,foregroundColor:_gold,title:const Text('تحصیلات و سوابق')),
    body:SafeArea(child:Directionality(textDirection:TextDirection.rtl,child:Center(
      child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:660),child:ListView(
        padding:const EdgeInsets.fromLTRB(19,12,19,36),children:const [
          _Record(Icons.school_outlined,'تحصیلات',[
            'دکترای زبان فرانسه (PhD)',
            'کارشناسی ارشد مدیریت کسب‌وکار (MBA)\nدانشگاه ولونگون در دبی\nUniversity of Wollongong in Dubai',
          ]),
          _Record(Icons.language,'زبان‌ها و مدارک',[
            'فرانسه · دیپلم عالی زبان فرانسه (DALF C2)',
            'انگلیسی · آیلتس ۸٫۵',
            'عربی · مسلط',
          ]),
          _Record(Icons.business_center_outlined,'سوابق حرفه‌ای',[
            'ریاست کنسرسیوم سهند\nراهبری فعالیت‌های تجاری مجموعه و توسعهٔ شبکهٔ نمایندگی‌های برند سهند.',
            'مالکیت و مدیریت رویال مال تبریز\nسرمایه‌گذاری و مدیریت بازسازی مجموعه در نصف‌راه تبریز، با تمرکز بر بهبود فضای خرید و گسترش خدمات رفاهی و تفریحی.',
            'فعالیت‌های بین‌المللی\nدبی و فرانسه',
          ]),
        ]))))));
}

class _Record extends StatelessWidget {
  const _Record(this.icon,this.title,this.lines);
  final IconData icon;
  final String title;
  final List<String> lines;
  @override
  Widget build(BuildContext context)=>Container(
    margin:const EdgeInsets.only(bottom:16),padding:const EdgeInsets.all(18),
    decoration:BoxDecoration(border:Border.all(color:const Color(0x999D834C)),
      borderRadius:BorderRadius.circular(20),gradient:const LinearGradient(
      begin:Alignment.topRight,end:Alignment.bottomLeft,colors:[_panel,_jade])),
    child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[Icon(icon,color:_gold),const SizedBox(width:10),Expanded(child:Text(title,
        style:const TextStyle(color:_gold,fontSize:21,fontWeight:FontWeight.bold)))]),
      for(final line in lines)...[
        const Divider(height:25,color:Color(0x556F633E)),
        Text(line.split('\n').first,style:const TextStyle(color:Color(0xFFFFF3DB),fontSize:17,height:1.75,fontWeight:FontWeight.w600)),
        for(final detail in line.split('\n').skip(1))
          Text(detail,textAlign:TextAlign.right,style:const TextStyle(color:Color(0xFFCEE0D7),fontSize:16,height:1.85)),
      ],
    ]));
}

Widget _row(IconData icon,String title,VoidCallback tap,{Key? key})=>Container(
  decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:Color(0x99BC904F)))),
  child:ListTile(key:key,minVerticalPadding:15,leading:Container(width:39,height:39,padding:const EdgeInsets.all(1.6),decoration:const BoxDecoration(shape:BoxShape.circle,gradient:_metal),
      child:DecoratedBox(decoration:const BoxDecoration(shape:BoxShape.circle,gradient:RadialGradient(colors:[Color(0xFF19614D),Color(0xFF001911)])),child:Icon(icon,color:_gold,size:23))),
    title:Text(title,style:const TextStyle(fontSize:18,color:Color(0xFFFFE6A8))),
    trailing:const Icon(Icons.chevron_left,color:_gold),onTap:tap));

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

class ManuscriptIndexPage extends StatelessWidget {
  const ManuscriptIndexPage({super.key});
  static const chapters = [
    'فلسفه مدیریت مرگ', 'مسیر سقوط', 'مدیریت مرگ چیست', 'مراحل مدیریت مرگ',
    'اصول شخصی من در مدیریت مرگ', 'تفاوت مدیریت بحران و مدیریت مرگ',
    'کاربرد مدیریت مرگ', 'نتیجه', 'سخن پایانی',
  ];
  @override
  Widget build(BuildContext context) => _ArchivePage(title: 'فلسفه مدیریت مرگ', children: [
    const Text('اثر ۰۱ / فلسفه مدیریت مرگ', style: TextStyle(color: _gold, fontSize: 24)),
    const SizedBox(height: 8),
    const Text('از فروپاشی تا احیا\nنظریه شخصی در تجارت و زندگی\nبه قلم حامد صفر', style: TextStyle(color: Colors.white70, height: 2, fontSize: 17)),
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
    const Text('فهرست اشعار', style: TextStyle(color: _gold, fontSize: 21)),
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
          ClipRRect(borderRadius:BorderRadius.circular(15),child:Image.asset('assets/heritage/factory.webp',
            fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.factory_outlined,size:85,color:_gold))),
          const Text('تصویرسازی از روزگار آغاز سهند',textAlign:TextAlign.center,style:TextStyle(color:Colors.white70,fontSize:12,height:2)),
          const Text('۱۳۵۱',textAlign:TextAlign.center,style:TextStyle(color:_gold,fontSize:38,height:1.6)),
          const Text('کارخانهٔ صنایع غذایی سهند',textAlign:TextAlign.center,style:TextStyle(color:_gold,fontSize:23,fontWeight:FontWeight.bold)),
          const Divider(color:_gold,height:32),
          const Text('در سال ۱۳۵۱، داستان سهند از صنعت کیک در تهران آغاز شد. آنچه در کارخانهٔ صنایع غذایی سهند پا گرفت، با آموختن و کارِ نسل‌هایی از صنعتگران گسترش یافت. بسیاری از آن‌ها بعدها خود صاحب کارخانه شدند.',style:TextStyle(color:Colors.white,fontSize:17,height:2)),
          const Text('«اینجا کارخانه نیست، دانشگاه سهند است.»',textAlign:TextAlign.center,style:TextStyle(color:_gold,fontSize:20,height:2.2)),
          const Text('امروز، کنسرسیوم سهند',textAlign:TextAlign.center,style:TextStyle(color:_gold,fontSize:22,height:2.5)),
          const Text('کارخانهٔ صنایع غذایی سهند در گذر سال‌ها به کنسرسیوم سهند تبدیل شد. امروز ده شاخهٔ این مجموعه، از صنایع غذایی و کشاورزی تا ساخت‌وساز، تجارت و مهمان‌نوازی، ادامهٔ همان راه‌اند.',style:TextStyle(color:Colors.white,fontSize:17,height:2)),
        ])))))));
}

