import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'rv_weekly_photo_vote.dart';

/// Only publish guest photographs after explicit permission.
/// Approved photos use the dedicated prefix; no salon or menu assets are read.
class RvGuestMemoriesPage extends StatefulWidget {
  const RvGuestMemoriesPage({super.key});
  static const assetPrefix = 'assets/image/rv_guest_approved_';

  @override
  State<RvGuestMemoriesPage> createState() => _RvGuestMemoriesPageState();
}

class _RvGuestMemoriesPageState extends State<RvGuestMemoriesPage> {
  static const bg = Color(0xFF061710);
  static const gold = Color(0xFFE7C77D);
  late Future<List<String>> photos = _load();

  Future<List<String>> _load() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final items = manifest.listAssets().where((p) =>
      p.startsWith(RvGuestMemoriesPage.assetPrefix) &&
      RegExp(r'\.(jpg|jpeg|png|webp)$', caseSensitive: false).hasMatch(p)
    ).toList()..sort();
    return items.reversed.toList();
  }

  void _view(String asset) => Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => Scaffold(
      backgroundColor: bg,
      appBar: AppBar(backgroundColor: bg, foregroundColor: gold,
        title: const Text('ROYAL MEMORIES')),
      body: Center(child: InteractiveViewer(minScale: 1, maxScale: 5,
        child: Image.asset(asset, fit: BoxFit.contain, filterQuality: FilterQuality.high))),
    ),
  ));

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: bg,
    appBar: AppBar(backgroundColor: bg, foregroundColor: gold,
      title: const Text('ROYAL MEMORIES', style: TextStyle(letterSpacing: 2, fontFamily: 'serif'))),
    body: SafeArea(child: ListView(children: [
      const Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 16), child: Column(children: [
        Icon(Icons.photo_camera_outlined, color: gold, size: 42),
        SizedBox(height: 12),
        Text('گالری مهمانان', textDirection: TextDirection.rtl,
          style: TextStyle(color: gold, fontSize: 24)),
        SizedBox(height: 8),
        Text('خاطرات شما در رویال ویلاژ؛ فقط تصاویر تأییدشده با رضایت مهمانان.',
          textDirection: TextDirection.rtl, textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, height: 1.7)),
      ])),
      FutureBuilder<List<String>>(
        future: photos,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: gold));
          }
          if (snapshot.hasError) {
            return Center(child: TextButton(
              onPressed: () => setState(() => photos = _load()),
              child: const Text('بارگذاری مجدد', style: TextStyle(color: gold))));
          }
          final items = snapshot.data ?? const <String>[];
          if (items.isEmpty) {
            return const Center(child: Padding(padding: EdgeInsets.all(24),
              child: Text('هنوز عکس یادگاری تأییدشده‌ای منتشر نشده است.',
                key: Key('rv:guest-memories-empty'), textDirection: TextDirection.rtl,
                textAlign: TextAlign.center, style: TextStyle(color: gold, height: 1.7))));
          }
          return GridView.builder(
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16), itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12),
            itemBuilder: (_, i) => Semantics(button: true, label: 'بزرگ‌نمایی عکس مهمان',
              child: InkWell(onTap: () => _view(items[i]),
                child: Container(
                  decoration: BoxDecoration(border: Border.all(color: gold),
                    borderRadius: BorderRadius.circular(16)),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(items[i], fit: BoxFit.cover, filterQuality: FilterQuality.high,
                    errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image_outlined, color: gold))),
                ))),
          );
        },
      ),
      const RvWeeklyPhotoVote(),
    ])),
  );
}
