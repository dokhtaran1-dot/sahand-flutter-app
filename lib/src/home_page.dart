import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'royal_loyalty_page.dart';
import 'royal_club_style.dart';
import 'royal_mall_page.dart';
import 'royal_village_page.dart';
import 'royal_club_game_page.dart';
import 'royal_signature_page.dart';
import 'ettehad_page.dart';
import 'royal_harmonia_page.dart';
import 'heritage_page.dart';
import 'royal_club_profile_page.dart';
import 'sc_crystal_clock.dart';

/// Approved artwork is retained verbatim. The viewport excludes only the
/// captured phone system bars; all controls share the artwork coordinate space.
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const art = 'assets/image/R1_home_palace_live.png';
  static const width = 998.0, height = 1576.0;
  String language = 'FA';
  final pages = const <Widget>[
    RoyalMallPage(), RoyalClubGamePage(), RoyalVillagePage(),
    EttehadPage(), RoyalSignaturePage(), RoyalHarmoniaPage(), HeritagePage(),
  ];
  static const names = {
    'FA': ['رویال مال', 'رویال کلاب', 'رویال ویلاژ کافه', 'اتحاد', 'سیگنچر', 'هارمونیا', 'کنسرسیوم سهند'],
    'EN': ['Royal Mall', 'Royal Club', 'Royal Village Café', 'Ettehad', 'Signature', 'Harmonia', 'Sahand Consortium'],
    'AR': ['رويال مول', 'رويال كلوب', 'رويال فيلاج كافيه', 'اتحاد', 'سيغنتشر', 'هارمونيا', 'إرث سهند'],
  };
  void open(int index) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => pages[index]));

  void menu() => showModalBottomSheet<void>(
    context: context, backgroundColor: const Color(0xFF071711),
    builder: (sheet) => SafeArea(child: SingleChildScrollView(child: Column(
      mainAxisSize: MainAxisSize.min, children: [
        const Padding(padding: EdgeInsets.all(16), child: Text('ROYAL ONE · 1.0.60', style: TextStyle(color: Color(0xFFE7C77D), letterSpacing: 3))),
        const RoyalLoyaltyLink(),
        for (var i = 0; i < pages.length; i++) ListTile(
          title: Text(names[language]![i]), trailing: const Icon(Icons.chevron_right, color: Color(0xFFE7C77D)),
          onTap: () { Navigator.pop(sheet); open(i); },
        ),
      ],
    ))),
  );

  void languages() => showModalBottomSheet<void>(
    context: context, backgroundColor: const Color(0xFF071711),
    builder: (sheet) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      for (final code in names.keys) ListTile(title: Text({'FA':'فارسی', 'EN':'English', 'AR':'العربية'}[code]!),
        trailing: language == code ? const Icon(Icons.check, color: Color(0xFFE7C77D)) : null,
        onTap: () { setState(() => language = code); Navigator.pop(sheet); menu(); }),
    ])),
  );

  Widget zone(double x, double y, double w, double h, String label, VoidCallback tap, {bool glow = false, double radius = 24}) => Positioned(
    left: x, top: y, width: w, height: h,
    child: RoyalTouchTarget(label: label, onTap: tap, glow: glow, radius: radius),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF030B08),
    body: DecoratedBox(
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xFF020A07), Color(0xFF063923), Color(0xFF031C12), Color(0xFF010906)],
      )),
      child: RcArtworkViewport(
      key: const Key('home:full-viewport'), artWidth: width, artHeight: height,
      fitScreen: true,
      child: ClipRect(child: Stack(children: [
        const Positioned.fill(child: Image(image: AssetImage(art),
          fit: BoxFit.fill, filterQuality: FilterQuality.high, excludeFromSemantics: true)),
        const _VerticalSpinningSc(left: 367, top: 755, size: 260),
        _OrbPortal(label: 'RM', left: 40, top: 490, size: 270, phase: 0.0, onTap: () => open(0)),
        _OrbPortal(label: 'RC', left: 307, top: 390, size: 382, phase: 0.14, onTap: () => open(1)),
        _OrbPortal(label: 'RV', left: 687, top: 490, size: 270, phase: 0.28, onTap: () => open(2)),
        _OrbPortal(label: 'SC', left: 374, top: 762, size: 246, phase: 0.42, onTap: () => open(6)),
        _OrbPortal(label: 'RE', left: 106, top: 1058, size: 208, phase: 0.56, onTap: () => open(3)),
        _OrbPortal(label: 'RS', left: 392, top: 1058, size: 208, phase: 0.70, onTap: () => open(4)),
        _OrbPortal(label: 'RH', left: 679, top: 1058, size: 208, phase: 0.84, onTap: () => open(5)),
        Positioned(left: 751, top: 75, width: 213, height: 52,
          child: OutlinedButton.icon(onPressed: languages,
            style: OutlinedButton.styleFrom(backgroundColor: const Color(0xCC03160E),
              foregroundColor: const Color(0xFFFFDC91), side: const BorderSide(color: Color(0xFFE7C77D))),
            icon: const Icon(Icons.language, size: 26), label: Text(language, style: const TextStyle(fontSize: 24)))),
        Positioned(left: 30, top: 75, width: 65, height: 65,
          child: IconButton(tooltip: 'Menu', onPressed: menu,
            icon: const Icon(Icons.menu, color: Color(0xFFFFDC91), size: 43))),
        zone(28, 1415, 185, 124, 'Home', () {}),
        Positioned(left: 226, top: 1433, width: 174, height: 89,
          child: _HomeStoreLink(key: const Key('home:riyal-store'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const RoyalLoyaltyPage())))),
        zone(403, 1415, 188, 124, 'Royal Club', () => open(1)),
        zone(593, 1415, 188, 124, 'Reservations', () => open(2)),
        zone(782, 1415, 185, 124, 'Profile', () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RoyalClubProfilePage()))),
      ])),
    )),
  );
}

class RoyalTouchTarget extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool glow;
  final double radius;
  const RoyalTouchTarget({super.key, required this.label, required this.onTap, this.glow = false, this.radius = 24});
  @override
  State<RoyalTouchTarget> createState() => _RoyalTouchTargetState();
}
class _RoyalTouchTargetState extends State<RoyalTouchTarget> with SingleTickerProviderStateMixin {
  late final AnimationController pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations || !widget.glow) { pulse.stop(); } else { pulse.repeat(reverse: true); }
  }
  @override
  void dispose() { pulse.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Semantics(button: true, label: widget.label,
    child: Tooltip(message: widget.label, child: AnimatedBuilder(animation: pulse,
      builder: (_, child) => DecoratedBox(decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.radius),
        border: widget.glow ? Border.all(color: Color.lerp(const Color(0x22E7C77D), const Color(0xAAFFE5A0), pulse.value)!, width: 2) : null,
        boxShadow: widget.glow ? [BoxShadow(color: Color.lerp(Colors.transparent, const Color(0x44FFD577), pulse.value)!, blurRadius: 14)] : [],
      ), child: child),
      child: Material(color: Colors.transparent, borderRadius: BorderRadius.circular(widget.radius), clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: widget.onTap, splashColor: const Color(0x66E7C77D), highlightColor: const Color(0x33E7C77D))),
    )),
  );
}


/// Only an invisible circular tap region and a tiny 22-second moving rim glint.
/// The seven spheres and their text are preserved in the approved image.
class _OrbPortal extends StatelessWidget {
  final String label;
  final double left, top, size, phase;
  final VoidCallback onTap;
  const _OrbPortal({required this.label, required this.left, required this.top,
    required this.size, required this.phase, required this.onTap});
  @override
  Widget build(BuildContext context) => Positioned(
    key: Key('orb:' + label), left: left, top: top, width: size, height: size,
    child: Semantics(button: true, label: label, child: GestureDetector(
      behavior: HitTestBehavior.opaque, onTap: onTap,
      child: const SizedBox.expand(),
    )),
  );
}

/// Animate the approved globe surface and overlay the owner's original SC logo
/// and a live crystal clock, leaving the rest of the palace unchanged. The source is a stylized
/// front hemisphere; the opposite side is mirrored, not a geographic atlas.
class _VerticalSpinningSc extends StatefulWidget {
  final double left, top, size;
  const _VerticalSpinningSc({required this.left, required this.top, required this.size});
  @override
  State<_VerticalSpinningSc> createState() => _VerticalSpinningScState();
}
class _VerticalSpinningScState extends State<_VerticalSpinningSc> with TickerProviderStateMixin {
  late final AnimationController turn = AnimationController(vsync: this, duration: const Duration(seconds: 22));
  late final AnimationController hover = AnimationController(vsync: this, duration: const Duration(seconds: 8));
  ui.Image? texture, logo;
  Timer? reducedMotionClock;
  @override
  void initState() {
    super.initState();
    load('assets/image/R1_sc_atlas.png', isLogo: false);
    load('assets/image/R1_sc_owner_logo.webp', isLogo: true);
  }
  Future<void> load(String asset, {required bool isLogo}) async {
    try {
      final bytes = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
      try {
        final image = (await codec.getNextFrame()).image;
        if (!mounted) { image.dispose(); return; }
        setState(() {
          if (isLogo) { logo?.dispose(); logo = image; }
          else { texture?.dispose(); texture = image; }
        });
      } finally { codec.dispose(); }
    } catch (e) { debugPrint('SC clock artwork unavailable: $asset: $e'); }
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      turn.stop(); hover.stop(); turn.value = 0; hover.value = 0;
      // Reduced motion still keeps the real time correct, without 60fps animation.
      reducedMotionClock ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else {
      reducedMotionClock?.cancel(); reducedMotionClock = null;
      if (!turn.isAnimating) turn.repeat();
      if (!hover.isAnimating) hover.repeat();
    }
  }
  @override
  void dispose() { reducedMotionClock?.cancel(); turn.dispose(); hover.dispose(); texture?.dispose(); logo?.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Positioned(
    key: const Key('sc:vertical-spin'), left: widget.left, top: widget.top,
    width: widget.size, height: widget.size,
    child: IgnorePointer(child: RepaintBoundary(child: AnimatedBuilder(
      animation: Listenable.merge([turn, hover]), builder: (_, __) => CustomPaint(
        painter: _VerticalScSpherePainter(texture, logo, turn.value * math.pi * 2, math.sin(hover.value * math.pi * 2) * 11, DateTime.now()),
        child: const SizedBox.expand())))));
}

class _VerticalScSpherePainter extends CustomPainter {
  final ui.Image? texture, logo;
  final double turn, lift;
  final DateTime clockTime;
  const _VerticalScSpherePainter(this.texture, this.logo, this.turn, this.lift, this.clockTime);
  @override
  void paint(Canvas canvas, Size size) {
    final image = texture;
    if (image == null) return;
    final center = size.center(Offset(0, -lift));
    final front = Rect.fromCenter(center: center, width: 236, height: 222);
    // Keep the approved thin green rim, not the former oversized solid disk.
    canvas.drawImageRect(image, const Rect.fromLTWH(0, 0, 236, 222), front,
      Paint()..filterQuality = FilterQuality.high);
    // Paint the clean hemisphere even at turn zero, so the former SC letters
    // never appear below the owner's authentic medallion.
    const rx = 104.0, ry = 98.0;
    final globe = Rect.fromCenter(center: center, width: rx*2, height: ry*2);
    canvas.save();
    canvas.clipPath(Path()..addOval(globe), doAntiAlias: true);
    const segments = 48;
    final vertices = <Offset>[], uv = <Offset>[];
    final indices = <int>[];
    for (var row = 0; row <= segments; row++) {
      final y = -1.0 + 2.0*row/segments;
      final latitudeRadius = math.sqrt(math.max(0.0, 1-y*y));
      for (var col = 0; col <= segments; col++) {
        final x = -1.0 + 2.0*col/segments;
        final z = math.sqrt(math.max(0.0, 1-x*x-y*y));
        final longitude = math.atan2(x,z);
        final shifted = math.sin(longitude + turn);
        vertices.add(Offset(center.dx+x*rx,center.dy+y*ry));
        uv.add(Offset(342+99*shifted*latitudeRadius,111+94*y));
        if (row < segments && col < segments) {
          final n = row*(segments+1)+col;
          indices.addAll([n,n+1,n+segments+1,n+1,n+segments+2,n+segments+1]);
        }
      }
    }
    canvas.drawVertices(ui.Vertices(ui.VertexMode.triangles,vertices,
      textureCoordinates: uv,indices:indices),BlendMode.srcOver,
      Paint()..filterQuality=FilterQuality.high
        ..shader=ui.ImageShader(image,ui.TileMode.clamp,ui.TileMode.clamp,Matrix4.identity().storage));
    canvas.drawOval(globe,Paint()..shader=ui.Gradient.radial(
      center-const Offset(23,22),136,
      const [Color(0x00000000),Color(0x00000000),Color(0x9900150B)],
      const [0,.48,1]));
    canvas.restore();
    paintScCrystalClock(canvas, center, clockTime, logo);
  }
  @override
  bool shouldRepaint(covariant _VerticalScSpherePainter old) =>
    old.turn != turn || old.lift != lift || old.texture != texture ||
    old.logo != logo || old.clockTime != clockTime;
}

class _HomeStoreLink extends StatelessWidget {
  const _HomeStoreLink({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true, label: 'Royal Store', excludeSemantics: true, onTap: onTap,
    child: ShaderMask(blendMode: BlendMode.dstIn, shaderCallback: (rect) => const LinearGradient(
      // Match the green under the baked-in Explore label, feathering all edges.
        begin: Alignment.centerLeft, end: Alignment.centerRight,
        colors: [Colors.transparent, Colors.black, Colors.black, Colors.transparent],
        stops: [0, .065, .935, 1],
      ).createShader(rect),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => const LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black, Colors.black, Colors.transparent],
          stops: [0, .09, .90, 1],
        ).createShader(rect),
        child: Material(color: Colors.transparent, child: Ink(
          decoration: const BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFF013B0D), Color(0xFF002208), Color(0xFF000B01), Color(0xFF000C01)],
            stops: [0, .37, .77, 1],
          )),
          child: InkWell(onTap: onTap, highlightColor: const Color(0x27FFE19C),
            splashColor: const Color(0x40FFE19C),
            child: const Column(children: [
              SizedBox(height: 4),
              Icon(Icons.card_giftcard_outlined, size: 49, color: Color(0xFFFFDB86)),
              SizedBox(height: 3),
              FittedBox(fit: BoxFit.scaleDown, child: Text('ROYAL STORE',
                textScaler: TextScaler.noScaling,
                style: TextStyle(fontFamily: 'serif', fontSize: 19, height: 1.14,
                  fontWeight: FontWeight.w600, color: Color(0xFFFFFBF2)))),
            ]),
          ),
        )),
      ),
    ),
  );
}
