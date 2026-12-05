import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'royal_mall_page.dart';
import 'royal_village_page.dart';
import 'royal_club_game_page.dart';
import 'royal_signature_page.dart';
import 'ettehad_page.dart';
import 'royal_harmonia_page.dart';
import 'heritage_page.dart';
import 'royal_club_profile_page.dart';

/// Approved artwork is retained verbatim. The viewport excludes only the
/// captured phone system bars; all controls share the artwork coordinate space.
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const art = 'assets/image/ROYAL_ONE_PALACE_CROWNLESS.png';
  static const width = 941.0, height = 1672.0;
  String language = 'FA';
  final pages = const <Widget>[
    RoyalMallPage(), RoyalClubGamePage(), RoyalVillagePage(),
    EttehadPage(), RoyalSignaturePage(), RoyalHarmoniaPage(), HeritagePage(),
  ];
  static const names = {
    'FA': ['رویال مال', 'رویال کلاب', 'رویال ویلیج کافه', 'اتحاد', 'سیگنچر', 'هارمونیا', 'میراث سهند'],
    'EN': ['Royal Mall', 'Royal Club', 'Royal Village Café', 'Ettehad', 'Signature', 'Harmonia', 'Sahand Heritage'],
    'AR': ['رويال مول', 'رويال كلوب', 'رويال فيلاج كافيه', 'اتحاد', 'سيغنتشر', 'هارمونيا', 'إرث سهند'],
  };
  void open(int index) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => pages[index]));

  void menu() => showModalBottomSheet<void>(
    context: context, backgroundColor: const Color(0xFF071711),
    builder: (sheet) => SafeArea(child: SingleChildScrollView(child: Column(
      mainAxisSize: MainAxisSize.min, children: [
        const Padding(padding: EdgeInsets.all(16), child: Text('ROYAL ONE', style: TextStyle(color: Color(0xFFE7C77D), letterSpacing: 3))),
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
    body: SizedBox.expand(child: FittedBox(fit: BoxFit.fill, child: SizedBox(
      key: const Key('home:full-viewport'), width: width, height: height,
      child: ClipRect(child: Stack(children: [
        const Positioned.fill(child: Image(image: AssetImage(art),
          fit: BoxFit.fill, filterQuality: FilterQuality.high, excludeFromSemantics: true)),
        const _VerticalSpinningSc(left: 313, top: 778, size: 315),
        _OrbPortal(label: 'RM', left: 18, top: 451, size: 302, phase: 0.0, onTap: () => open(0)),
        _OrbPortal(label: 'RC', left: 291, top: 416, size: 361, phase: 0.14, onTap: () => open(1)),
        _OrbPortal(label: 'RV', left: 630, top: 451, size: 303, phase: 0.28, onTap: () => open(2)),
        _OrbPortal(label: 'SC', left: 352.55, top: 820.55, size: 235.9, phase: 0.42, onTap: () => open(6)),
        _OrbPortal(label: 'RE', left: 24, top: 1090, size: 295, phase: 0.56, onTap: () => open(3)),
        _OrbPortal(label: 'RS', left: 323, top: 1090, size: 295, phase: 0.70, onTap: () => open(4)),
        _OrbPortal(label: 'RH', left: 620, top: 1090, size: 295, phase: 0.84, onTap: () => open(5)),
        zone(698, 24, 225, 57, 'FA / EN / AR', languages),
        Positioned(left: 30, top: 87, width: 65, height: 65,
          child: IconButton(tooltip: 'Menu', onPressed: menu,
            icon: const Icon(Icons.menu, color: Color(0xFFFFDC91), size: 43))),
        zone(32, 1510, 170, 130, 'Home', () {}),
        zone(205, 1510, 172, 130, 'Explore', () => open(6)),
        zone(378, 1510, 178, 130, 'Royal Club', () => open(1)),
        zone(558, 1510, 175, 130, 'Reservations', () => open(2)),
        zone(735, 1510, 174, 130, 'Profile', () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RoyalClubProfilePage()))),
      ])),
    ))),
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

/// Animate the crownless artwork's globe surface while keeping the SC emblem
/// legible and the rest of the palace unchanged. The source is a stylized
/// front hemisphere; the opposite side is mirrored, not a geographic atlas.
class _VerticalSpinningSc extends StatefulWidget {
  final double left, top, size;
  const _VerticalSpinningSc({required this.left, required this.top, required this.size});
  @override
  State<_VerticalSpinningSc> createState() => _VerticalSpinningScState();
}
class _VerticalSpinningScState extends State<_VerticalSpinningSc> with SingleTickerProviderStateMixin {
  late final AnimationController turn = AnimationController(vsync: this, duration: const Duration(seconds: 22));
  ui.Image? texture;
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    try {
      final bytes = await rootBundle.load('assets/image/ROYAL_ONE_PALACE_CROWNLESS.png');
      final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
      try {
        final image = (await codec.getNextFrame()).image;
        if (!mounted) { image.dispose(); return; }
        setState(() => texture = image);
      } finally { codec.dispose(); }
    } catch (e) { debugPrint('SC globe texture unavailable: $e'); }
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) { turn.stop(); turn.value = 0; }
    else if (!turn.isAnimating) { turn.repeat(); }
  }
  @override
  void dispose() { turn.dispose(); texture?.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Positioned(
    key: const Key('sc:vertical-spin'), left: widget.left, top: widget.top,
    width: widget.size, height: widget.size,
    child: IgnorePointer(child: RepaintBoundary(child: AnimatedBuilder(
      animation: turn, builder: (_, __) => CustomPaint(
        painter: _VerticalScSpherePainter(texture, turn.value * math.pi * 2),
        child: const SizedBox.expand())))));
}

class _VerticalScSpherePainter extends CustomPainter {
  final ui.Image? texture;
  final double turn;
  const _VerticalScSpherePainter(this.texture, this.turn);
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final image = texture;
    if (image != null) {
      // Cover the baked-in large globe, then redraw its original artwork at 70%.
      final mask = size.shortestSide * .57;
      canvas.drawCircle(center, mask, Paint()..shader=ui.Gradient.radial(center, mask,
        const [Color(0xFF041811), Color(0xFF092C20), Color(0x00092C20)],
        const [0, .88, 1]));
      final src = Rect.fromLTWH(313 * image.width / 941, 778 * image.height / 1672,
        315 * image.width / 941, 315 * image.height / 1672);
      final dst = Rect.fromCenter(center: center, width: size.width * .7, height: size.height * .7);
      canvas.save();
      canvas.clipPath(Path()..addOval(dst), doAntiAlias: true);
      canvas.drawImageRect(image, src, dst, Paint()..filterQuality=FilterQuality.high);
      canvas.restore();
    }
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(.7);
    canvas.translate(-center.dx, -center.dy);
    final r = size.shortestSide * .46;
    final globe = Rect.fromCircle(center: center, radius: r);
    if (image != null && turn != 0) {
      canvas.save();
      canvas.clipPath(Path()..addOval(globe), doAntiAlias: true);
      const segments = 48;
      final vertices = <Offset>[], uv = <Offset>[];
      final indices = <int>[];
      for (var row = 0; row <= segments; row++) {
        final y = -1.0 + 2.0 * row / segments;
        final latitudeRadius = math.sqrt(math.max(0.0, 1-y*y));
        for (var col = 0; col <= segments; col++) {
          final x = -1.0 + 2.0 * col / segments;
          final z = math.sqrt(math.max(0.0, 1-x*x-y*y));
          final longitude = math.atan2(x, z);
          final shifted = math.sin(longitude + turn);
          vertices.add(Offset(center.dx+x*r, center.dy+y*r));
          uv.add(Offset((470 + 132*shifted*latitudeRadius)*image.width/941,
            (921 + 126*y)*image.height/1672));
          if (row < segments && col < segments) {
            final n = row*(segments+1)+col;
            indices.addAll([n,n+1,n+segments+1,n+1,n+segments+2,n+segments+1]);
          }
        }
      }
      canvas.drawVertices(ui.Vertices(ui.VertexMode.triangles, vertices, textureCoordinates: uv, indices: indices),
        BlendMode.srcOver, Paint()..filterQuality=FilterQuality.high
          ..shader=ui.ImageShader(image,ui.TileMode.clamp,ui.TileMode.clamp,Matrix4.identity().storage));
      canvas.drawOval(globe,Paint()..shader=ui.Gradient.radial(
        center-Offset(r*.24,r*.23), r*1.35,
        const [Color(0x00000000),Color(0x00000000),Color(0xAA00150B)],
        const [0,.48,1]));
      canvas.restore();
    }
    // Only the two letters appear. Keep the gold emblem stable as the earth turns.
    final fontSize = size.width*.47;
    final shadow = TextPainter(text: TextSpan(text: 'SC', style: TextStyle(
      fontFamily:'serif',fontSize:fontSize,fontWeight:FontWeight.w700,
      color: const Color(0xFF2A1703),
      shadows: const [Shadow(color: Colors.black,offset: Offset(3,5),blurRadius: 8)])),
      textDirection: TextDirection.ltr)..layout();
    final offset = Offset(center.dx-shadow.width/2,center.dy-shadow.height/2);
    shadow.paint(canvas,offset);
    final gold = Paint()..shader=ui.Gradient.linear(Offset(0,offset.dy),
      Offset(0,offset.dy+shadow.height),const [
        Color(0xFFFFF1C0),Color(0xFFBA721B),Color(0xFFFFE69C),Color(0xFFA56510)],
        const [0,.35,.55,1]);
    final text = TextPainter(text:TextSpan(text:'SC',style:TextStyle(
      fontFamily:'serif',fontSize:fontSize,fontWeight:FontWeight.w700,foreground:gold)),
      textDirection:TextDirection.ltr)..layout();
    text.paint(canvas,offset);
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _VerticalScSpherePainter old) => old.turn!=turn || old.texture!=texture;
}
