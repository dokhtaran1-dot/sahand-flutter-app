import 'package:flutter/material.dart';
import 'royal_club_style.dart';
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

  void _heritage(BuildContext context) => _open(context, const _ArchivePage(title: 'OUR HERITAGE', children: [
    Text('از پدر به پسر', style: TextStyle(color: _gold, fontSize: 28)),
    SizedBox(height: 16),
    Text('سهند از سال ۱۳۵۱ با تأسیس کارخانه توسط پدر آغاز شد؛ نامی که میراث آن در مسیر توسعه کنسرسیوم سهند ادامه یافت.', style: TextStyle(color: Colors.white70, height: 2, fontSize: 18)),
    SizedBox(height: 24),
    Text('ریشه من، پدرم است؛ و ستون من، همان ریشه.', style: TextStyle(color: _gold, height: 2)),
  ]));
  void _branches(BuildContext context) => _open(context, const _HeritageBranchesPage());

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: RcArtworkViewport(
      key: const Key('heritage:full-viewport'), artWidth: 941, artHeight: 1672,
      fitScreen: true, backdropAsset: 'assets/image/heritage_gala_approved.png',
      child: Stack(children: [
        const Positioned.fill(child: Image(
          image: AssetImage('assets/image/heritage_gala_approved.png'),
          fit: BoxFit.fill, filterQuality: FilterQuality.high)),
        // These are direct crops of the owner's supplied photos, never generated portraits.
        const Positioned(left: 0, top: 78, width: 316, height: 332,
          child: _OriginalPortrait(asset: 'assets/image/heritage_founder_original.webp',
            source: Size(1536, 1350), crop: Rect.fromLTWH(145, 105, 940, 988))),
        const Positioned(left: 618, top: 78, width: 323, height: 332,
          child: _OriginalPortrait(asset: 'assets/image/heritage_president_original.webp',
            source: Size(1152, 1536), crop: Rect.fromLTWH(365, 75, 710, 730))),
        Positioned(left: 0, top: 78, width: 316, height: 425,
          child: Semantics(button: true, label: 'Founder · Our Heritage',
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => _heritage(context)))),
        Positioned(left: 618, top: 78, width: 323, height: 425,
          child: Semantics(button: true, label: 'President portrait',
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => _open(context, const PresidentPage())))),
        Positioned(left: 0, top: 530, width: 941, height: 730,
          child: Semantics(button: true, label: 'Business branches',
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => _branches(context)))),
        Positioned(left: 26, right: 26, bottom: 30, height: 109,
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF103D32), Color(0xFF03110D)]),
              border: Border.all(color: _gold, width: 2.5), borderRadius: BorderRadius.circular(54),
              boxShadow: const [BoxShadow(color: Color(0x88E7C77D), blurRadius: 16)]),
            child: Row(children: [
              _HeritageNav(label: 'President', icon: Icons.person_outline, onTap: () => _open(context, const PresidentPage())),
              _HeritageNav(label: 'Our Heritage', icon: Icons.auto_stories_outlined, onTap: () => _heritage(context)),
              _HeritageNav(label: 'Branches', icon: Icons.hub_outlined, onTap: () => _branches(context)),
              _HeritageNav(label: 'Media', icon: Icons.play_circle_outline, onTap: () => _open(context, const _ArchivePage(title: 'MEDIA', children: [_EmptyArchive()]))),
              _HeritageNav(label: 'Contact Us', icon: Icons.phone_outlined, onTap: () => _open(context, const _ArchivePage(title: 'CONTACT US', children: [
                Text('SAHAND CONSORTIUM', textAlign: TextAlign.center, style: TextStyle(color: _gold, fontSize: 22)),
                SizedBox(height: 20),
                SelectableText('sahand-consortium.com', textDirection: TextDirection.ltr, textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
              ]))),
            ]),
          )),
      ]),
    ),
  );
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

class _HeritageNav extends StatelessWidget {
  const _HeritageNav({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Expanded(child: Material(
    color: Colors.transparent,
    child: InkWell(key: ValueKey('heritage:target:$label'), onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 39, color: _gold),
        const SizedBox(height: 5),
        Text(label, maxLines: 1, style: const TextStyle(color: _gold, fontFamily: 'serif', fontSize: 19)),
      ])),
  ));
}

class _HeritageBranchesPage extends StatelessWidget {
  const _HeritageBranchesPage();
  static const names = [
    'Royal Mall · Tabriz', 'Royal Village Café', 'UAE Construction & Development',
    'Shirin Sahand Azerbaijan', 'Agriculture · Stone Fruits', 'Iberchem Representation',
    'Lova Coffee', 'Export & Import', 'Media Advertising Studio HQ', '1800 m² Project · Floor 3',
  ];
  @override
  Widget build(BuildContext context) => _ArchivePage(title: 'BRANCHES', children: [
    for (final name in names) Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(name, textDirection: TextDirection.ltr, style: const TextStyle(color: _gold, fontSize: 17)),
    ),
  ]);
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
    appBar: AppBar(backgroundColor: _jade, foregroundColor: _gold, title: const Text('PRESIDENT')),
    body: Directionality(textDirection: TextDirection.rtl, child: ListView(padding: const EdgeInsets.all(20), children: [
      Center(child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset('assets/image/heritage_president_original.webp', height: 220, fit: BoxFit.contain))),
      const SizedBox(height: 18),
      const Text('HAMED GHANBARI DARVISH', textDirection: TextDirection.ltr, textAlign: TextAlign.center, style: TextStyle(color: _gold, fontSize: 23, fontFamily: 'serif', letterSpacing: 1.5)),
      const Text('THIRD HEIR OF SAHAND', textAlign: TextAlign.center, style: TextStyle(color: _gold, letterSpacing: 2, height: 2)),
      const Divider(height: 40, color: _gold),
      const Text('Personal Manuscripts & Poetry', textDirection: TextDirection.ltr, textAlign: TextAlign.center, style: TextStyle(color: _gold, fontSize: 18, fontFamily: 'serif')),
      const SizedBox(height: 16),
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
