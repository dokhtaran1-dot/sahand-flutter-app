import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'royal_loyalty_page.dart';
import 'package:url_launcher/url_launcher.dart';

import 'photo_orbit.dart';
import 'imperial_black_diamond_page.dart';
import 'reservation_page.dart';
import 'royal_club_game_page.dart';
import 'rv_gallery_page.dart';
import 'rv_guest_memories_page.dart';
import 'salon_detail_page.dart';
import 'rv_booking_poster_page.dart';
import 'rv_digital_menu_card.dart';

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
    backgroundColor: const Color(0xFF061710),
    appBar: AppBar(backgroundColor: const Color(0xFF061710), foregroundColor: _gold,
      title: const Text('LE ROYAL VILLAGE CAFÉ', style: TextStyle(fontFamily: 'serif', fontSize: 17)),
      actions: [IconButton(tooltip: 'گالری سالن‌ها', icon: const Icon(Icons.photo_library_outlined), onPressed: () => _openGallery(context))]),
    body: ListView(children: [
      const RoyalLoyaltyLink(),
      AspectRatio(aspectRatio: 4 / 3, child: Image.asset(
        'assets/image/RV_grand_salon_header.png',
        fit: BoxFit.contain, filterQuality: FilterQuality.high,
      )),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8), child: Row(children: [
        Expanded(child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: const Color(0xFF061710)), onPressed: () => _openReservation(context), icon: const Icon(Icons.calendar_month), label: const Text('رزرو میز و سالن'))),
        const SizedBox(width: 12),
        OutlinedButton(onPressed: () => _openWhatsApp(context), child: const Text('ارتباط')),
      ])),
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 5, 16, 15),
        child: RvDigitalMenuCard(),
      ),
      _RoyalSalonBackdrop(child: Column(children: [
        const SizedBox(height: 24),
        const Text('OUR PRIVATE SALONS', textAlign: TextAlign.center, style: TextStyle(color: _gold, letterSpacing: 3, fontSize: 17, fontFamily: 'serif')),
        const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Icon(Icons.auto_awesome, color: _gold, size: 22)),
        PhotoOrbit(royalLuxury: true, images: _realPhotos.map((p) => 'assets/image/$p').toList(),
        labels: _salons, center: 'Grand Salon', centerImage: _grand,
        onCenterSelected: () => _showFullPhoto(context, 'Grand Salon', _grand),
        onSelected: (i) => _showFullPhoto(context, _salons[i], 'assets/image/${_realPhotos[i]}')),
        const SizedBox(height: 22),
      ])),
      const Padding(padding: EdgeInsets.only(top: 18), child: Text('THE ROYAL SALON COLLECTION', textAlign: TextAlign.center, style: TextStyle(color: _gold, letterSpacing: 2, fontSize: 15))),
      Padding(padding: const EdgeInsets.all(20), child: LayoutBuilder(builder: (context, constraints) => Wrap(spacing: 12, runSpacing: 16, children: [
        for (var i = 0; i < _salons.length; i++) SizedBox(width: (constraints.maxWidth - 12) / 2, child: _SalonCard(name: _salons[i], image: 'assets/image/${_realPhotos[i]}', onTap: () => _showFullPhoto(context, _salons[i], 'assets/image/${_realPhotos[i]}'))),
        SizedBox(width: constraints.maxWidth, child: _SalonCard(name: 'Grand Salon', image: 'assets/image/RV_grand_salon_header.png', onTap: () => _showFullPhoto(context, 'Grand Salon', 'assets/image/RV_grand_salon_header.png'))),
      ]))),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: OutlinedButton(
          key: const Key('rv:guest-memories'),
          style: OutlinedButton.styleFrom(foregroundColor: _gold,
            side: const BorderSide(color: _gold), padding: const EdgeInsets.all(18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => const RvGuestMemoriesPage())),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.photo_camera_outlined, size: 28),
            SizedBox(width: 14),
            Flexible(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('گالری مهمانان', textDirection: TextDirection.rtl, style: TextStyle(fontSize: 17)),
              Text('ROYAL MEMORIES', style: TextStyle(fontFamily: 'serif', letterSpacing: 2)),
            ])),
          ]),
        ),
      ),
      const Padding(padding: EdgeInsets.only(bottom: 32), child: Text('POWERED BY SAHAND CONSORTIUM', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, letterSpacing: 2, color: _gold))),
    ]),
  );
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

 
/// A photographic emerald backdrop with a subtle marble/gold finish. All
/// salon photographs, labels and tap targets remain separate Flutter widgets.
class _RoyalSalonBackdrop extends StatelessWidget {
  final Widget child;
  const _RoyalSalonBackdrop({required this.child});
  @override
  Widget build(BuildContext context) => ClipRect(child: Stack(children: [
    Positioned.fill(child: DecoratedBox(decoration: const BoxDecoration(
      gradient: RadialGradient(center: Alignment(.35, -.15), radius: 1.05,
        colors: [Color(0xFF124C36), Color(0xFF062C20), Color(0xFF020D09)])))),
    // User-approved emerald marble / French gold décor. The raster is
    // only a background: all salon photos, labels, orbit and taps stay live.
    Positioned.fill(child: IgnorePointer(child: Image.asset(
      'assets/image/rv_approved_emerald_backdrop.webp',
      fit: BoxFit.fill,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Stack(fit: StackFit.expand, children: [
        Opacity(opacity: .15, child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 9, sigmaY: 9),
          child: Image.asset('assets/image/RV_grand_salon_header.png',
            fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink()))),
        const CustomPaint(painter: _RoyalMarblePainter()),
      ]),
    ))),
    child,
  ]));
}

class _RoyalMarblePainter extends CustomPainter {
  const _RoyalMarblePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(1367);
    final w = size.width, h = size.height;
    for (var i = 0; i < 13; i++) {
      final x = random.nextDouble() * w;
      final y = random.nextDouble() * h;
      final p = Path()..moveTo(x - w * .27, y - h * .14);
      for (var j = 0; j < 5; j++) {
        final t = j / 5;
        p.quadraticBezierTo(x + w * (t - .18) + random.nextDouble() * 20,
          y + h * (t * .36 - .10), x + w * (t - .13),
          y + h * (t * .36 - .07) + random.nextDouble() * 22);
      }
      canvas.drawPath(p, Paint()..style = PaintingStyle.stroke
        ..strokeWidth = i % 4 == 0 ? 1.0 : .45
        ..color = i % 4 == 0 ? const Color(0x557E632E) : const Color(0x334AB884));
    }
    for (final c in [Offset(w*.93,h*.09), Offset(w*.08,h*.92), Offset(w*.90,h*.84)]) {
      final r = w*.28;
      canvas.drawCircle(c,r,Paint()..shader=ui.Gradient.radial(c,r,
        const [Color(0x44E7C77D),Color(0x11E7C77D),Colors.transparent],
        const [0,.38,1]));
    }
    final gold = Paint()..color=const Color(0xAAE7C77D)..style=PaintingStyle.stroke..strokeWidth=1.1;
    final corner = Path()..moveTo(0,h*.15)..quadraticBezierTo(w*.18,h*.10,w*.23,0);
    final bottom = Path()..moveTo(w*.77,h)..quadraticBezierTo(w*.82,h*.90,w,h*.85);
    canvas.drawPath(corner,gold);
    canvas.drawPath(bottom,gold);
    canvas.drawLine(Offset(w*.16,h-1),Offset(w*.84,h-1),gold);
  }
  @override
  bool shouldRepaint(covariant _RoyalMarblePainter oldDelegate) => false;
}
