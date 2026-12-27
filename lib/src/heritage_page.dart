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

class _HeritageCover extends StatelessWidget {
  const _HeritageCover();
  @override
  Widget build(BuildContext context) {
    void site(String section) => _open(context, _ConsortiumSite(section));
    Widget portrait(String label, String caption, Widget photo, VoidCallback tap) =>
      Expanded(child: InkWell(key: ValueKey('heritage:target:$label'), onTap: tap,
        child: Column(children: [
          Expanded(child: SizedBox.expand(child: photo)),
          const SizedBox(height: 12),
          Text(caption, style: const TextStyle(color: Colors.white, fontSize: 18)),
        ])));
    return SizedBox.expand(key: const Key('heritage:full-viewport'),
      child: Stack(fit: StackFit.expand, children: [
        const Image(image: AssetImage('assets/image/heritage_gala_approved.png'), fit: BoxFit.cover),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xE8051B15), Color(0xFA03120F), Color(0xFF03120F)]))),
        SafeArea(child: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620, maxHeight: 790),
          child: Padding(padding: const EdgeInsets.fromLTRB(26,44,26,18),
            child: FittedBox(fit: BoxFit.contain, child: SizedBox(width: 350,height: 562,
              child: Column(children: [
                IconButton(padding: EdgeInsets.zero, iconSize: 68,
                  onPressed: () => site('home'), tooltip: 'سایت کنسرسیوم سهند',
                  icon: Image.asset('assets/image/R1_sc_owner_logo.webp',width:68)),
                const SizedBox(height: 16),
                const Text('SAHAND CONSORTIUM',style: TextStyle(color: _gold,
                  fontSize: 22,fontFamily: 'serif',letterSpacing: 2)),
                const SizedBox(height: 6),
                const Text('کنسرسیوم سهند  ·  از سال ۱۳۵۱',style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 32),
                Expanded(child: Row(textDirection: TextDirection.ltr,children: [
                  portrait('Founder','میراث سهند',const _OriginalPortrait(
                    asset:'assets/image/heritage_founder_original.webp',
                    source:Size(1536,1350),crop:Rect.fromLTWH(145,105,940,988)),()=>site('heritage')),
                  const SizedBox(width:16),
                  portrait('President','ریاست کنسرسیوم',const _OriginalPortrait(
                    asset:'assets/image/heritage_president_original.webp',
                    source:Size(1152,1536),crop:Rect.fromLTWH(365,75,710,730)),
                    ()=>_open(context,const PresidentPage())),
                ])),
                const SizedBox(height: 30),
                SizedBox(width:double.infinity,height:54,child:FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor:_gold,foregroundColor:_jade),
                  onPressed:()=>site('branches'),icon:const Icon(Icons.public),
                  label:const Text('۱۰ شاخهٔ کنسرسیوم',style: TextStyle(fontSize:17)))),
                const SizedBox(height: 10),
                TextButton.icon(onPressed:()=>site('contact'),icon:const Icon(Icons.mail_outline),
                  style:TextButton.styleFrom(foregroundColor:_gold),label:const Text('تماس با سهند')),
              ]))))))),
      ]));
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
            'contact' => 'button[aria-label="Contact Us"]',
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
class _OriginalPortrait extends StatelessWidget {
  const _OriginalPortrait({required this.asset, required this.source, required this.crop});
  final String asset;
  final Size source;
  final Rect crop;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: _jade, borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFB88C45), width: 2)),
    child: Padding(padding: const EdgeInsets.all(2), child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: SizedBox(
        width: crop.width, height: crop.height,
        child: Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned(left: -crop.left, top: -crop.top,
            width: source.width, height: source.height,
            child: Image.asset(asset, fit: BoxFit.fill, filterQuality: FilterQuality.high)),
        ]),
      )),
    )),
  );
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

class PresidentPage extends StatelessWidget {
  const PresidentPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _jade,
    appBar: AppBar(backgroundColor: _jade, foregroundColor: _gold, title: const Text('PRESIDENT'), actions:[IconButton(tooltip:'سایت سهند',icon:const Icon(Icons.public),onPressed:()=>_open(context,const _ConsortiumSite('heritage')))]),
    body: Directionality(textDirection: TextDirection.rtl, child: ListView(padding: const EdgeInsets.all(20), children: [
      Center(child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset('assets/image/heritage_president_original.webp', height: 220, fit: BoxFit.contain))),
      const SizedBox(height: 18),
      const Text('HAMED GHANBARI DARVISH', textDirection: TextDirection.ltr, textAlign: TextAlign.center, style: TextStyle(color: _gold, fontSize: 23, fontFamily: 'serif', letterSpacing: 1.5)),
      const Text('THIRD HEIR OF SAHAND', textAlign: TextAlign.center, style: TextStyle(color: _gold, letterSpacing: 2, height: 2)),
      const Divider(height: 40, color: _gold),
      const Text('Personal Manuscripts & Poetry', textDirection: TextDirection.ltr, textAlign: TextAlign.center, style: TextStyle(color: _gold, fontSize: 18, fontFamily: 'serif')),
      const SizedBox(height: 16),
      _ArchiveTile(icon: Icons.public, title: 'میراث سهند در سایت کنسرسیوم', subtitle: 'SAHAND CONSORTIUM', onTap: () => _open(context, const _ConsortiumSite('heritage'))),
      _ArchiveTile(icon: Icons.person_outline, title: 'زندگی‌نامه و سوابق', subtitle: 'Biography', onTap: () => _open(context, const _ArchivePage(title: 'زندگی‌نامه و سوابق', children: [
        Text('حامد قنبری درویش', style: TextStyle(color: _gold, fontSize: 26)),
        SizedBox(height: 16),
        Text('رئیس کنسرسیوم سهند؛ سومین وارث و ادامه‌دهنده نام سهند.', style: TextStyle(color: Colors.white70, height: 2, fontSize: 18)),
        SizedBox(height: 20),
        Text('MBA · UOWD Dubai\nDALF C2 · Français', textDirection: TextDirection.ltr, style: TextStyle(color: _gold, height: 2)),
      ]))),
      _ArchiveTile(icon: Icons.edit_note, title: 'دست‌نوشته‌های من', subtitle: 'Personal Manuscripts · فهرست آثار', onTap: () => _open(context, const ManuscriptIndexPage())),
      _ArchiveTile(key: const Key('president:philosophy'), icon: Icons.auto_stories_outlined, title: 'فلسفه مدیریت مرگ', subtitle: 'دست‌نوشته شخصی · از فروپاشی تا احیا · ۹ فصل', onTap: () => _open(context, const ManuscriptIndexPage())),
      _ArchiveTile(key: const Key('president:poetry'), icon: Icons.menu_book, title: 'مجموعه اشعار', subtitle: 'Poetry Collection · فهرست آثار', onTap: () => _open(context, const PoetryIndexPage())),
      _ArchiveTile(icon: Icons.format_quote, title: 'جملات و اندیشه‌های من', subtitle: 'Personal Reflections', onTap: () => _open(context, const _ArchivePage(title: 'جملات و اندیشه‌های من', children: [_EmptyArchive()]))),
      _ArchiveTile(icon: Icons.photo_library_outlined, title: 'آلبوم خاطرات', subtitle: 'Personal Archive', onTap: () => _open(context, const _ArchivePage(title: 'آلبوم خاطرات', children: [_EmptyArchive()]))),
      const SizedBox(height: 32),
      const Text('H. Darvish', textAlign: TextAlign.center, style: TextStyle(color: _gold, fontFamily: 'serif', fontStyle: FontStyle.italic, fontSize: 24)),
    ])),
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
  Widget build(BuildContext context) => _ArchivePage(title: 'دست‌نوشته‌های من', children: [
    const Text('اثر ۰۱ / فلسفه مدیریت مرگ', style: TextStyle(color: _gold, fontSize: 24)),
    const SizedBox(height: 8),
    const Text('از فروپاشی تا احیا\nنظریه شخصی در تجارت و زندگی\nبه قلم حامد قنبری درویش', style: TextStyle(color: Colors.white70, height: 2, fontSize: 17)),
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
    const Text('فهرست اشعار · H. Darvish', style: TextStyle(color: _gold, fontSize: 21)),
    if (poems.isEmpty) const _EmptyArchive(),
    for (final poem in poems) _ArchiveTile(icon: Icons.menu_book, title: poem.title, subtitle: 'H. Darvish', onTap: () => _open(context, _ArchivePage(title: poem.title, children: [
      Text(poem.text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 19, height: 2.3)),
      const SizedBox(height: 32), const Text('H. Darvish', textAlign: TextAlign.center, style: TextStyle(color: _gold, fontStyle: FontStyle.italic)),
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
