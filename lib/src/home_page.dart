import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'royal_loyalty_page.dart';

import 'royal_mall_page.dart';
import 'royal_village_page.dart';
import 'royal_club_game_page.dart';
import 'royal_signature_page.dart';
import 'ettehad_page.dart';
import 'royal_harmonia_page.dart';
import 'heritage_page.dart';
import 'royal_club_profile_page.dart';
import 'sc_crystal_clock.dart';

/// Responsive portal layout using the approved artwork.

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const art = 'assets/image/R1_home_palace_live.png';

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
        const Padding(padding: EdgeInsets.all(16), child: Text('ROYAL ONE · 1.0.68', style: TextStyle(color: Color(0xFFE7C77D), letterSpacing: 3))),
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

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF020F0D),
    body: SizedBox.expand(key: const Key('home:full-viewport'),
      child: DecoratedBox(decoration: const BoxDecoration(gradient: RadialGradient(
        colors:[Color(0xFF0C513C),Color(0xFF04291F),Color(0xFF010D0B)],radius:.77)),
        child: SafeArea(child: LayoutBuilder(builder:(context,box){
          final w=box.maxWidth, h=box.maxHeight;
          final bar=math.min(62.0,h*.15);
          final d=math.min(w*.287,(h-2*bar)/3.60);
          final gap=math.min(w*.332,d*1.27);
          final dy=(h-2*bar-d*1.06)*.45;
          final x=w/2,y=h/2;
          const gold=Color(0xFFEBC77B);
          return Stack(key:const ValueKey('royal:fit-art'),fit:StackFit.expand,children:[
            Positioned(top:0,left:4,right:4,height:bar,child:Row(children:[
              IconButton(tooltip:'Menu',onPressed:menu,icon:const Icon(Icons.menu,color:gold)),
              const Expanded(child:Center(child:FittedBox(child:Text('ROYAL ONE',style:TextStyle(
                fontFamily:'serif',fontSize:23,letterSpacing:4,color:gold))))),
              TextButton(onPressed:languages,child:Text(language,style:const TextStyle(color:gold))),
            ])),
            _OrbPortal(label: 'RM', center:Offset(x-gap,y-dy), size:d*.94, crop:const Rect.fromLTWH(40,490,270,270), onTap: () => open(0)),
            _OrbPortal(label: 'RC', center:Offset(x,y-dy), size:d*1.06, crop:const Rect.fromLTWH(307,390,382,382), onTap: () => open(1)),
            _OrbPortal(label: 'RV', center:Offset(x+gap,y-dy), size:d*.94, crop:const Rect.fromLTWH(687,490,270,270), onTap: () => open(2)),
            _OrbPortal(label: 'SC', center:Offset(x,y), size:d*1.18, onTap: () => open(6)),
            _OrbPortal(label: 'RE', center:Offset(x-gap,y+dy), size:d*.94, crop:const Rect.fromLTWH(106,1058,208,208), onTap: () => open(3)),
            _OrbPortal(label: 'RS', center:Offset(x,y+dy), size:d*.94, crop:const Rect.fromLTWH(392,1058,208,208), onTap: () => open(4)),
            _OrbPortal(label: 'RH', center:Offset(x+gap,y+dy), size:d*.94, crop:const Rect.fromLTWH(679,1058,208,208), onTap: () => open(5)),
            Positioned(bottom:0,left:0,right:0,height:bar,child:Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[
              IconButton(tooltip:'Home',onPressed:()=>Navigator.popUntil(context,(r)=>r.isFirst),icon:const Icon(Icons.home,color:gold)),
              IconButton(key:const Key('home:riyal-store'),tooltip:'Store',onPressed:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const RoyalLoyaltyPage())),icon:const Icon(Icons.diamond_outlined,color:gold)),
              IconButton(tooltip:'Royal Club',onPressed:()=>open(1),icon:const Icon(Icons.workspace_premium_outlined,color:gold)),
              IconButton(tooltip:'Reservations',onPressed:()=>open(2),icon:const Icon(Icons.calendar_month_outlined,color:gold)),
              IconButton(tooltip:'Profile',onPressed:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const RoyalClubProfilePage())),icon:const Icon(Icons.person_outline,color:gold)),
            ])),
          ]);
        }))),
    ),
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


/// Each portal clips its own area of the palace artwork.
/// The clock uses the live sphere instead of a static crop.
class _OrbPortal extends StatelessWidget {
  final String label;
  final Offset center;
  final double size;
  final Rect? crop;
  final VoidCallback onTap;
  const _OrbPortal({required this.label,required this.center,required this.size,required this.onTap,this.crop});
  @override
  Widget build(BuildContext context) {
    final rect=crop;
    return Positioned.fromRect(key:Key('orb:$label'),rect:Rect.fromCenter(center:center,width:size,height:size),
      child:Semantics(button:true,label:label,child:GestureDetector(
        behavior:HitTestBehavior.opaque,onTap:onTap,
        child:DecoratedBox(decoration:const BoxDecoration(shape:BoxShape.circle,
          boxShadow:[BoxShadow(color:Color(0x99000A08),blurRadius:14,offset:Offset(0,6))],
          gradient:RadialGradient(center:Alignment(-.4,-.45),radius:.8,colors:[Color(0xFF27765B),Color(0xFF011D14)])),
          child:ClipOval(child:rect==null
            ? FittedBox(child:SizedBox(width:260,height:260,child:Stack(children:const [
                _VerticalSpinningSc(left:0,top:0,size:260)])))
            : Stack(fit:StackFit.expand,children:[
                Positioned(left:-rect.left*size/rect.width,top:-rect.top*size/rect.height,
                  width:998*size/rect.width,height:1576*size/rect.height,
                  child:Image.asset(_HomePageState.art,fit:BoxFit.fill,cacheWidth:1536,
                    filterQuality:FilterQuality.medium,excludeFromSemantics:true,
                    errorBuilder:(_,__,___)=>Align(alignment:Alignment(
                      2*(rect.center.dx/998)-1,2*(rect.center.dy/1576)-1),
                      child:Text(label,style:const TextStyle(color:Color(0xFFFFDC91)))))),
                const DecoratedBox(decoration:BoxDecoration(shape:BoxShape.circle,
                  gradient:RadialGradient(center:Alignment(-.27,-.36),radius:.71,
                    colors:[Color(0x55FFFFFF),Color(0x00000000),Color(0x00000000),Color(0xBB000B09)],
                    stops:[0,.26,.65,1]))),
                DecoratedBox(decoration:BoxDecoration(shape:BoxShape.circle,
                  border:Border.all(color:const Color(0xFFEAC36F),width:1.5))),
                if (!MediaQuery.of(context).disableAnimations) const _RimLight(),
              ]))))));
  }
}

class _RimLight extends StatefulWidget {
  const _RimLight();
  @override
  State<_RimLight> createState() => _RimLightState();
}

class _RimLightState extends State<_RimLight> with SingleTickerProviderStateMixin {
  late final AnimationController spin = AnimationController(
    vsync:this, duration:const Duration(seconds:22))..repeat();
  @override
  void dispose(){ spin.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => IgnorePointer(child:RotationTransition(
    turns:spin, child:const RepaintBoundary(child:CustomPaint(painter:_Glint()))));
}

class _Glint extends CustomPainter {
  const _Glint();
  @override
  void paint(Canvas canvas, Size size){
    final ring=(Offset.zero & size).deflate(1.6);
    canvas.drawArc(ring,-2.6,.78,false,Paint()
      ..style=PaintingStyle.stroke..strokeWidth=2.4
      ..shader=const SweepGradient(startAngle:3.68,endAngle:4.47,
        colors:[Color(0x00FFFAD9),Color(0xFFFFFAD9),Color(0x00FFFAD9)]).createShader(ring));
  }
  @override
  bool shouldRepaint(covariant _Glint old)=>false;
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
    if (image == null) {
      final mark = TextPainter(text: const TextSpan(text:'SC',
        style:TextStyle(color:Color(0xFFEAC36F),fontSize:60,fontFamily:'serif')),
        textDirection:TextDirection.ltr)..layout();
      mark.paint(canvas, size.center(Offset.zero)-Offset(mark.width/2,mark.height/2));
      mark.dispose();
      return;
    }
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

