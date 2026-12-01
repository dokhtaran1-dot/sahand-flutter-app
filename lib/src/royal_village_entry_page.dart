import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'imperial_black_diamond_page.dart';
import 'reservation_page.dart';
import 'royal_club_game_page.dart';
import 'rv_gallery_page.dart';
import 'rv_guest_memories_page.dart';
import 'salon_detail_page.dart';
import 'rv_booking_poster_page.dart';

class RoyalVillageEntryPage extends StatelessWidget {
  const RoyalVillageEntryPage({super.key});

  static const String _art = 'assets/image/Rv_page2.png';
  static const double _designWidth = 1144;
  static const double _designHeight = 1536;
  static const Color _gold = Color(0xFFD6B15E);

  void _openSalon(BuildContext context, String name) {
    if (name == imperialSalonName) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ImperialBlackDiamondPage()));
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const {
        'Salon Doré', 'Salon Jardin', 'Salon Noir', 'Salon Âme du Poète',
        'Salon Royal', 'Salon Privé', 'RV Lounge Impérial Classique', 'Salon Lumière', 'Grand Salon',
      }.contains(name)
        ? RvBookingPosterPage(salonName: name)
        : SalonDetailPage(salonName: name)),
    );
  }

  void _openGallery(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RvGalleryPage()),
    );
  }

  void _openReservation(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ReservationPage(salonName: 'Royal Village'),
      ),
    );
  }

  void _openRoyalClub(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RoyalClubGamePage()),
    );
  }

  void _info(BuildContext context, String title, String body) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF03110D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: _gold),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _gold,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    height: 1.8,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // These are store searches, not claims that an official app listing
  // is already published. Replace them with verified product URLs when live.
  static const String _bazaarSearch =
      'https://cafebazaar.ir/search?q=ROYAL%20ONE';
  static const String _playSearch =
      'https://play.google.com/store/search?q=ROYAL%20ONE&c=apps';
  static const String _appStoreSearch =
      'https://apps.apple.com/us/search?term=ROYAL%20ONE';
  static const String _instagram =
      'https://www.instagram.com/the_royalmall/';

  // Previously supplied Royal Village contact number. Confirm with the
  // business before publishing externally.
  static const String _whatsAppNumber = '989145353530';

  Future<void> _openLink(
    BuildContext context,
    String link, {
    required String title,
  }) async {
    final uri = Uri.parse(link);
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      if (await launchUrl(uri, mode: LaunchMode.platformDefault)) return;
    } catch (_) {
      // Show a usable fallback instead of silently ignoring the tap.
    }
    if (!context.mounted) return;
    _info(context, title, 'باز کردن لینک ممکن نشد.\\n$link');
  }

  Future<void> _openWhatsApp(BuildContext context) async {
    final message = Uri.encodeComponent(
      'سلام، برای رزرو سالن‌های رویال ویلیج راهنمایی می‌خواهم.',
    );
    await _openLink(
      context,
      'https://wa.me/$_whatsAppNumber?text=$message',
      title: 'ارتباط با رویال ویلیج در واتساپ',
    );
  }

  void _openStoreChooser(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF07150F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        side: BorderSide(color: _gold),
      ),
      builder: (sheetContext) => SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 17, 18, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('ROYAL ONE',
                    style: TextStyle(color: _gold,
                        fontSize: 24, fontWeight: FontWeight.w900)),
                const SizedBox(height: 5),
                const Text(
                  'انتخاب فروشگاه برای جستجوی اپلیکیشن؛ '
                  'این لینک‌ها تأیید انتشار اپ نیستند.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, height: 1.5),
                ),
                const SizedBox(height: 15),
                ListTile(
                  leading: const Icon(Icons.storefront_rounded,
                      color: _gold),
                  title: const Text('کافه بازار',
                      style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openLink(context, _bazaarSearch,
                        title: 'جستجو در کافه بازار');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.shop_rounded,
                      color: _gold),
                  title: const Text('Google Play',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openLink(context, _playSearch,
                        title: 'جستجو در Google Play');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.phone_iphone_rounded,
                      color: _gold),
                  title: const Text('App Store',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openLink(context, _appStoreSearch,
                        title: 'جستجو در App Store');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const _salons = ['Salon Lumière', 'Salon Noir', 'Salon Jardin', 'Salon Privé', 'RV Lounge Impérial Classique', 'Salon Doré', 'Salon Âme du Poète', 'Salon Royal'];
  static const _photos = ['Salon_lumiere.png', 'Salon_noir.png', 'salon_jardin.png', 'Salon_prive.png', 'rv_lounge_imperial_classique.png', 'salon_dore.png', 'salon_ame_du_poete.png', 'Salon_royal.png'];

  static const _realPhotos = ['rv_real_lumiere.jpg', 'rv_real_noir.jpg', 'rv_real_jardin.jpg', 'rv_real_prive.png', 'rv_real_imperial.jpg', 'rv_real_dore.jpg', 'rv_real_poete.jpg', 'rv_real_royal.jpg'];
  static const _grand = 'assets/image/RV_grand_salon_header.png';

  static String _fallback(String name) {
    final i = _salons.indexOf(name);
    return i < 0 ? _grand : 'assets/image/${_realPhotos[i]}';
  }

  void _showFullPhoto(BuildContext context, String title, String asset) {
    if (title == imperialSalonName) { _openSalon(context, title); return; }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => Scaffold(
      backgroundColor: const Color(0xFF03120E),
      appBar: AppBar(backgroundColor: const Color(0xFF03120E), foregroundColor: _gold, title: Text(title)),
      body: Center(child: InteractiveViewer(
        minScale: 1, maxScale: 5,
        child: Image.asset(asset, fit: BoxFit.contain, filterQuality: FilterQuality.high, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.photo_outlined, color: _gold))),
      )),
      bottomNavigationBar: SafeArea(child: Padding(
        padding: const EdgeInsets.all(14),
        child: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: const Color(0xFF061710)),
          onPressed: () => _openSalon(context, title),
          child: const Text('مشاهده جزئیات و رزرو سالن'),
        ),
      )),
    )));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF03150E),
    body: Stack(fit: StackFit.expand, children: [
      const DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(
        center: Alignment(0, .16), radius: 1.05,
        colors: [Color(0xFF125B40), Color(0xFF05251A), Color(0xFF010C08)]))),
      const CustomPaint(painter: _RvGoldBackdrop()),
      SafeArea(child: LayoutBuilder(builder: (context, bounds) {
        final w = bounds.maxWidth, h = bounds.maxHeight;
        final scale = math.min(w / 400, h / 740);
        // Keep the entire screen live, with no scroll or duplicated cards.
        return Column(children: [
          SizedBox(height: h * .075, child: Row(children: [
            IconButton(tooltip: 'بازگشت', color: _gold,
              onPressed: () => Navigator.maybePop(context), icon: const Icon(Icons.arrow_back)),
            Expanded(child: FittedBox(fit: BoxFit.scaleDown,
              child: Text('LE ROYAL VILLAGE CAFÉ', style: TextStyle(
                color: _gold, fontFamily: 'serif', fontSize: 22 * scale,
                fontWeight: FontWeight.w600, letterSpacing: .7)))),
            IconButton(tooltip: 'گالری سالن‌ها', color: _gold,
              onPressed: () => _openGallery(context), icon: const Icon(Icons.photo_library_outlined)),
          ])),
          Container(height: h * .218, width: w,
            decoration: const BoxDecoration(border: Border(
              top: BorderSide(color: Color(0xFFF9DA8C), width: 1.5),
              bottom: BorderSide(color: Color(0xFFF9DA8C), width: 1.5)),
              boxShadow: [BoxShadow(color: Color(0x66F4C457), blurRadius: 16)]),
            child: Image.asset('assets/image/RV_grand_salon_header.png',
              fit: BoxFit.cover, alignment: Alignment.center, filterQuality: FilterQuality.high)),
          SizedBox(height: h * .075, child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14 * scale, vertical: 5 * scale),
            child: Row(children: [
              Expanded(flex: 7, child: _RvGoldButton(
                icon: Icons.calendar_month, label: 'رزرو میز و سالن', solid: true,
                onTap: () => _openReservation(context))),
              SizedBox(width: 8 * scale),
              Expanded(flex: 3, child: _RvGoldButton(icon: Icons.call_outlined,
                label: 'ارتباط', onTap: () => _openWhatsApp(context))),
            ]))),
          SizedBox(height: h * .066, child: Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center, children: [
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text('OUR PRIVATE SALONS',
                style: TextStyle(fontFamily: 'serif', color: _gold, fontWeight: FontWeight.bold,
                  fontSize: 21 * scale, letterSpacing: 1.4)))),
              Container(width: w * .52, height: 1, margin: const EdgeInsets.only(top: 5),
                decoration: const BoxDecoration(gradient: LinearGradient(colors: [
                  Colors.transparent, Color(0xFFF9D784), Colors.transparent]))),
            ]))),
          Expanded(child: _RvLuxuryOrbit(
            images: _realPhotos.map((p) => 'assets/image/$p').toList(),
            labels: _salons, grand: _grand,
            onGrand: () => _showFullPhoto(context, 'Grand Salon', _grand),
            onSelected: (i) => _showFullPhoto(context, _salons[i], 'assets/image/${_realPhotos[i]}'))),
          SizedBox(height: h * .084, child: Padding(
            padding: EdgeInsets.fromLTRB(w * .12, 4, w * .12, 5),
            child: _RvGoldButton(key: const Key('rv:guest-memories'),
              icon: Icons.photo_camera_outlined, label: 'گالری مهمانان · ROYAL MEMORIES',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const RvGuestMemoriesPage()))))),
          SizedBox(height: h * .028, child: Center(child: FittedBox(fit: BoxFit.scaleDown,
            child: Text('POWERED BY SAHAND CONSORTIUM', style: TextStyle(
              color: _gold, fontSize: 8 * scale, letterSpacing: 2))))),
        ]);
      })),
    ]),
  );
}

class _RvGoldButton extends StatelessWidget {
  const _RvGoldButton({super.key, required this.icon, required this.label,
    required this.onTap, this.solid = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool solid;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(30),
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: solid ? const [Color(0xFFFFEDB1), Color(0xFFC28A26), Color(0xFFF9DB8D)]
          : const [Color(0xFF175039), Color(0xFF03150F)]),
      border: Border.all(color: const Color(0xFFF1CA72), width: 1.3),
      boxShadow: const [BoxShadow(color: Color(0x66F5C45A), blurRadius: 9)]),
    child: Material(color: Colors.transparent, borderRadius: BorderRadius.circular(30),
      child: InkWell(borderRadius: BorderRadius.circular(30), onTap: onTap,
        child: Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8),
          child: FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 20, color: solid ? const Color(0xFF15251B) : const Color(0xFFF1CA72)),
            const SizedBox(width: 7),
            Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
              color: solid ? const Color(0xFF15251B) : const Color(0xFFFFE6B1))),
          ])))))),
  );
}

class _RvLuxuryOrbit extends StatefulWidget {
  const _RvLuxuryOrbit({required this.images, required this.labels, required this.grand,
    required this.onGrand, required this.onSelected});
  final List<String> images, labels;
  final String grand;
  final VoidCallback onGrand;
  final ValueChanged<int> onSelected;
  @override
  State<_RvLuxuryOrbit> createState() => _RvLuxuryOrbitState();
}
class _RvLuxuryOrbitState extends State<_RvLuxuryOrbit> with SingleTickerProviderStateMixin {
  late final AnimationController spin = AnimationController(vsync: this, duration: const Duration(seconds: 90));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) { spin.stop(); }
    else if (!spin.isAnimating) { spin.repeat(); }
  }
  @override
  void dispose() { spin.dispose(); super.dispose(); }

  Widget orb(String path, double size, String label, VoidCallback tap, {bool center = false, bool locked = false}) {
    return Semantics(button: true, label: label, child: GestureDetector(onTap: tap,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: size, height: size, padding: EdgeInsets.all(center ? 3 : 2),
          decoration: const BoxDecoration(shape: BoxShape.circle,
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFFFFF3C0), Color(0xFFBD8421), Color(0xFFFFE3A0), Color(0xFF936118)]),
            boxShadow: [BoxShadow(color: Color(0x99FBC64B), blurRadius: 12, spreadRadius: 1),
              BoxShadow(color: Color(0x55000000), blurRadius: 9, offset: Offset(0, 5))]),
          child: ClipOval(child: Stack(fit: StackFit.expand, children: [
            Image.asset(path, fit: BoxFit.cover, filterQuality: FilterQuality.high),
            if (center) const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.center, end: Alignment.bottomCenter,
              colors: [Colors.transparent, Color(0xBB03150E)]))),
            if (center) Align(alignment: const Alignment(0,.65), child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FittedBox(fit: BoxFit.scaleDown, child: Text('GRAND SALON',
                style: TextStyle(color: const Color(0xFFFFE2A0), fontFamily: 'serif',
                  fontWeight: FontWeight.bold, fontSize: size * .12))))),
            if (locked) const Center(child: CircleAvatar(radius: 13, backgroundColor: Color(0xDD03150E),
              child: Icon(Icons.lock_outline, color: Color(0xFFFFD978), size: 17))),
          ]))),
        if (!center) SizedBox(height: size * .30, width: size * 1.17,
          child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Text(label,
            textAlign: TextAlign.center, style: TextStyle(fontFamily: 'serif', fontSize: size * .15,
              color: const Color(0xFFFFD98A), fontWeight: FontWeight.w600,
              shadows: const [Shadow(color: Colors.black, blurRadius: 5)]))))),
      ])));
  }
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
    final w = box.maxWidth, h = box.maxHeight;
    final d = math.min(w * .205, h * .205);
    final cd = math.min(w * .37, h * .36);
    final rx = (w - d * 1.17) / 2 - 3;
    final ry = (h - d * 1.30) / 2 - 6;
    return AnimatedBuilder(animation: spin, builder: (_, __) => Stack(
      alignment: Alignment.center, children: [
        Container(width: rx * 2, height: ry * 2,
          decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.elliptical(rx, ry)),
            border: Border.all(color: const Color(0xFFD8B063), width: 1.2),
            boxShadow: const [BoxShadow(color: Color(0x44FFCC55), blurRadius: 12)])),
        orb(widget.grand, cd, 'Grand Salon', widget.onGrand, center: true),
        for (var i = 0; i < widget.images.length; i++) Positioned(
          left: w / 2 + math.cos(i * 2 * math.pi / widget.images.length - math.pi / 2 + spin.value * 2 * math.pi) * rx - d * .585,
          top: h / 2 + math.sin(i * 2 * math.pi / widget.images.length - math.pi / 2 + spin.value * 2 * math.pi) * ry - d * .65,
          width: d * 1.17, height: d * 1.30,
          child: orb(widget.images[i], d,
            widget.labels[i] == imperialSalonName ? 'BLACK DIAMOND' : widget.labels[i].replaceFirst('Salon ', ''),
            () => widget.onSelected(i), locked: widget.labels[i] == imperialSalonName)),
      ]));
  });
}

class _RvGoldBackdrop extends CustomPainter {
  const _RvGoldBackdrop();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2
      ..color = const Color(0x66D9B25E);
    for (final y in [0.0, .94]) {
      final path = Path()..moveTo(0,h*y)..quadraticBezierTo(w*.5,h*(y+.075),w,h*y);
      canvas.drawPath(path, Paint()..style=PaintingStyle.stroke..strokeWidth=5
        ..color=const Color(0x44D9B25E)..maskFilter=const MaskFilter.blur(BlurStyle.normal, 7));
      canvas.drawPath(path,p);
    }
    final random = math.Random(1351);
    for (var i=0;i<28;i++) {
      final x = random.nextDouble()*w;
      final y = random.nextDouble()*h;
      final path = Path()..moveTo(x,y)..lineTo(x+w*.045,y+h*.018)
        ..lineTo(x+w*.075,y+h*.009)..lineTo(x+w*.13,y+h*.038);
      canvas.drawPath(path, Paint()..style=PaintingStyle.stroke..strokeWidth=.5
        ..color=const Color(0x226FCD92));
    }
  }
  @override
  bool shouldRepaint(covariant _RvGoldBackdrop oldDelegate) => false;
}

class _SalonCard extends StatelessWidget {
  final String name, image;
  final String? fallbackImage;
  final VoidCallback onTap;
  const _SalonCard({required this.name, required this.image, required this.onTap, this.fallbackImage});
  @override
  Widget build(BuildContext context) => Semantics(button: true, label: name, child: Material(
    color: const Color(0xFF10291D), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0xFF806B40))), clipBehavior: Clip.antiAlias,
    child: InkWell(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AspectRatio(aspectRatio: 1.6, child: Image.asset(image, fit: BoxFit.cover, filterQuality: FilterQuality.high, alignment: Alignment.center, errorBuilder: (_, __, ___) => fallbackImage == null ? const ColoredBox(color: Color(0xFF10291D)) : Image.asset(fallbackImage!, fit: BoxFit.cover, filterQuality: FilterQuality.high))),
      if (name == imperialSalonName) const Padding(padding: EdgeInsets.fromLTRB(10, 10, 10, 0), child: Row(children: [Icon(Icons.lock_outline, color: Color(0xFFE7C77D), size: 16), SizedBox(width: 5), Expanded(child: Text('BLACK DIAMOND', style: TextStyle(color: Color(0xFFE7C77D), fontSize: 12)))])),
      Padding(padding: const EdgeInsets.all(12), child: Text(name, style: const TextStyle(color: Color(0xFFE7C77D), fontFamily: 'serif', fontSize: 16))),
      const Padding(padding: EdgeInsets.fromLTRB(12, 0, 12, 14), child: Row(children: [Expanded(child: Text('بزرگ‌نمایی تصویر', textDirection: TextDirection.rtl, style: TextStyle(fontSize: 12))), Icon(Icons.arrow_forward, size: 18, color: Color(0xFFE7C77D))])),
    ])),
  ));
}
