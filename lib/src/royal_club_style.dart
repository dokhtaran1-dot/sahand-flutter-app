import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Shared visual identity for the Royal Club internal pages.
class RcStyle {
  static const gold = Color(0xFFE8C36A);
  static const dark = Color(0xFF020D08);
  static const green = Color(0xFF092C20);
  static const cardGradient = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [Color(0xFF27624C), Color(0xFF103A2B), Color(0xFF020E09), Color(0xFF174B36)],
    stops: [0, .30, .78, 1],
  );
  static BoxDecoration panel({double radius = 23}) => BoxDecoration(
    gradient: const LinearGradient(begin: Alignment.topLeft,end: Alignment.bottomRight,
      colors:[Color(0xFF174D36),Color(0xFF092C20),Color(0xFF020B08),Color(0xFF14402C)],
      stops:[0,.30,.71,1]),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: const Color(0xFFE4BF77),width:1.5),
    boxShadow: const [
      BoxShadow(color:Color(0xBB000000),blurRadius:18,offset:Offset(0,7)),
      BoxShadow(color:Color(0x35D9AE62),blurRadius:7),
    ],
  );

}

class RcScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Color? backgroundColor;
  const RcScaffold({super.key, this.appBar, required this.body, this.backgroundColor});
  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(primary: RcStyle.gold,
        secondary: RcStyle.gold, surface: RcStyle.green, onSurface: Colors.white),
      appBarTheme: const AppBarTheme(backgroundColor: RcStyle.dark,
        foregroundColor: RcStyle.gold, centerTitle: true, elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(color: RcStyle.gold, fontFamily: 'serif',
          fontSize: 21, letterSpacing: 1.5, fontWeight: FontWeight.w600)),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: RcStyle.green, foregroundColor: RcStyle.gold,
        side: const BorderSide(color: RcStyle.gold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)))),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
        backgroundColor: RcStyle.green, foregroundColor: RcStyle.gold,
        side: const BorderSide(color: RcStyle.gold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)))),
      inputDecorationTheme: InputDecorationTheme(filled: true,
        fillColor: const Color(0xE609291E),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: RcStyle.gold))),
    ),
    child: Scaffold(
      backgroundColor: RcStyle.dark,
      appBar: appBar,
      body: Stack(fit: StackFit.expand, children: [
        const IgnorePointer(child: _RcBackground()),
        const IgnorePointer(child: CustomPaint(painter: RcMarblePainter())),
        body,
      ]),
    ),
  );
}

class _RcBackground extends StatelessWidget {
  const _RcBackground();
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, box) {
    final h = box.maxWidth * 1576 / 998;
    return Stack(fit: StackFit.expand, children: [
      const DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(
        center: Alignment(-.7, -.85), radius: 1.35,
        colors: [Color(0xFF124E36), Color(0xFF041B12), RcStyle.dark],
        stops: [0, .42, 1]))),
      // Crop only the decorative floor of the approved profile artwork.
      Positioned(left: 0, right: 0, bottom: 0, height: h * .12,
        child: ClipRect(child: OverflowBox(
          alignment: Alignment.bottomCenter,
          minHeight: h, maxHeight: h,
          child: Image.asset('assets/image/ROYAL_CLUB_PROFILE_APPROVED.png',
            fit: BoxFit.fill, filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) => const SizedBox.shrink()),
        ))),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.transparent, Color(0x99020D08)],
        stops: [0, .88, 1]))),
    ]);
  });
}

class RcMenuItem {
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  const RcMenuItem(this.title, this.subtitle, this.icon, this.onTap);
}

class RcMenuPage extends StatelessWidget {
  final String subtitle;
  final List<RcMenuItem> items;
  const RcMenuPage({super.key, required this.subtitle, required this.items});
  @override
  Widget build(BuildContext context) => RcScaffold(
    appBar: AppBar(title: const Text('ROYAL CLUB',
      style: TextStyle(fontFamily: 'serif', letterSpacing: 2, color: RcStyle.gold))),
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: ListView(padding: const EdgeInsets.fromLTRB(18, 12, 18, 50), children: [
        Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(
          color: RcStyle.gold, fontFamily: 'serif', fontSize: 19, letterSpacing: 4)),
        const SizedBox(height: 18),
        Container(padding: const EdgeInsets.all(22), decoration: RcStyle.panel(radius: 28),
          child: const Column(children: [
            CircleAvatar(radius: 37, backgroundColor: RcStyle.gold,
              child: CircleAvatar(radius: 35, backgroundColor: RcStyle.dark,
                child: Text('R', style: TextStyle(fontFamily: 'serif',
                  color: RcStyle.gold, fontSize: 49, height: 1)))),
            SizedBox(height: 12),
            Text('ROYAL CLUB', style: TextStyle(fontFamily: 'serif',
              color: RcStyle.gold, fontSize: 25, letterSpacing: 2)),
          ])),
        const SizedBox(height: 20),
        for (final item in items) Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(color: Colors.transparent, child: Ink(
            decoration: RcStyle.panel(),
            child: InkWell(borderRadius: BorderRadius.circular(23), onTap: item.onTap,
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                child: Row(children: [
                  const Icon(Icons.chevron_left, color: RcStyle.gold, size: 30),
                  const SizedBox(width: 8),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(item.title, textAlign: TextAlign.end,
                      style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(item.subtitle, textAlign: TextAlign.end,
                      style: const TextStyle(color: RcStyle.gold, fontSize: 12, fontFamily: 'serif', letterSpacing: 1)),
                  ])),
                  const SizedBox(width: 12),
                  Container(width: 52, height: 52, decoration: BoxDecoration(
                    shape: BoxShape.circle, gradient: RcStyle.cardGradient,
                    border: Border.all(color: RcStyle.gold)),
                    child: Icon(item.icon, color: RcStyle.gold, size: 27)),
                ])),
            ),
          )),
        ),
      ]),
    ))),
  );
}


/// Keep approved artwork and its interactive overlays on a single scale.
/// Fit the whole design in the safe viewport by default; only explicitly opted-in pages scroll.
class RcArtworkViewport extends StatelessWidget {
  final double artWidth;
  final double artHeight;
  final Widget child;
  final Widget? footer;
  final bool fitScreen;
  final String? backdropAsset;
  const RcArtworkViewport({
    super.key, required this.artWidth, required this.artHeight, required this.child, this.footer, this.fitScreen = true, this.backdropAsset,
  });

  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(builder: (context, viewport) {
      if (fitScreen) {
        return SizedBox.expand(child: Stack(fit: StackFit.expand, children: [
          if (backdropAsset != null)
            ColorFiltered(colorFilter: const ColorFilter.mode(Color(0xB3000000), BlendMode.darken),
              child: Image.asset(backdropAsset!, fit: BoxFit.cover, filterQuality: FilterQuality.high,
                excludeFromSemantics: true)),
          Center(child: FittedBox(fit: BoxFit.contain,
            child: SizedBox(key: const ValueKey('royal:fit-art'), width: artWidth, height: artHeight, child: child))),
        ]));
      }
      final width = viewport.maxWidth;
      final height = width * artHeight / artWidth;
      return SingleChildScrollView(
        primary: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: viewport.maxHeight),
          child: Column(
            mainAxisAlignment: footer == null ? MainAxisAlignment.center : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: width,
                height: height,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(width: artWidth, height: artHeight, child: child),
                ),
              ),
              if (footer != null) footer!,
            ],
          ),
        ),
      );
    }),
  );
}

// A live button replaces the printed Explore tile without editing the approved artwork.
class RoyalStoreNavButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool burgundy;
  const RoyalStoreNavButton({super.key, required this.onTap, this.burgundy = false});
  @override
  Widget build(BuildContext context) => Semantics(button: true, label: 'ROYAL STORE',
    child: Material(color: Colors.transparent, child: Ink(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(colors: burgundy
          ? const [Color(0xFF510B13), Color(0xFF160609), Color(0xFF35080D)]
          : const [Color(0xFF123D29), Color(0xFF03150D), Color(0xFF092C20)]),
        border: Border.all(color: RcStyle.gold, width: 1.8)),
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20),
        child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.card_giftcard_rounded, color: RcStyle.gold, size: 43),
          SizedBox(height: 4),
          Text('ROYAL STORE', maxLines: 1,
            style: TextStyle(color: RcStyle.gold, fontFamily: 'serif', fontSize: 24,
              fontWeight: FontWeight.w600)),
        ])),
    )),
  );
}

class RcLuxuryEmblem extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color accent;
  const RcLuxuryEmblem({super.key, required this.icon, this.size = 50, this.accent = RcStyle.gold});
  @override
  Widget build(BuildContext context) => Container(
    width:size,height:size,
    decoration: BoxDecoration(shape:BoxShape.circle,
      gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
        colors:[const Color(0xFF594320),accent,const Color(0xFFFFF4D6),const Color(0xFF725322),accent],
        stops:const [0,.25,.40,.65,1]),
      boxShadow:[BoxShadow(color:accent.withOpacity(.27),blurRadius:12),
        const BoxShadow(color:Color(0xCC000000),blurRadius:8,offset:Offset(0,4))]),
    padding:EdgeInsets.all(size*.045),
    child:Container(decoration:BoxDecoration(shape:BoxShape.circle,
      gradient:const RadialGradient(center:Alignment(-.4,-.5),
        colors:[Color(0xFF315843),Color(0xFF092016),Color(0xFF010704)]),
      border:Border.all(color:const Color(0xFF594320),width:1.2)),
      padding:EdgeInsets.all(size*.065),
      child:Container(decoration:BoxDecoration(shape:BoxShape.circle,
        border:Border.all(color:accent.withOpacity(.8),width:.8)),
        child:ShaderMask(blendMode:BlendMode.srcIn,shaderCallback:(r)=>LinearGradient(
          begin:Alignment.topCenter,end:Alignment.bottomCenter,
          colors:[const Color(0xFFFFF8E8),accent,const Color(0xFF8A612B),accent]).createShader(r),
          child:Icon(icon,color:Colors.white,size:size*.48)))),
  );
}

/// Decorative vector details stay sharp at any screen density.
class RcMarblePainter extends CustomPainter {
  const RcMarblePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(731);
    for (var i=0;i<17;i++) {
      final y = random.nextDouble()*size.height;
      final path=Path()..moveTo(0,y);
      for (var k=1;k<=8;k++) {
        final x=size.width*k/8;
        final yy=y+x*.47+math.sin(k*1.7+i)*size.height*.035;
        path.lineTo(x,yy);
      }
      canvas.drawPath(path,Paint()..color=const Color(0x0CDCB36A)..style=PaintingStyle.stroke..strokeWidth=3);
      canvas.drawPath(path,Paint()..color=const Color(0x23D7B775)..style=PaintingStyle.stroke..strokeWidth=.45);
    }
  }
  @override
  bool shouldRepaint(covariant RcMarblePainter oldDelegate)=>false;
}

class RcJewelledFrame extends CustomPainter {
  final Color metal;
  const RcJewelledFrame({this.metal=RcStyle.gold});
  @override
  void paint(Canvas canvas, Size size) {
    final rect=Offset.zero&size;
    final metallic=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:[const Color(0xFF594320),metal,const Color(0xFFFFF4D6),
        const Color(0xFF715021),metal,const Color(0xFFFFE9B2)],
      stops:const [0,.16,.28,.52,.76,1]).createShader(rect);
    final stroke=Paint()..shader=metallic..style=PaintingStyle.stroke;
    if(size.width<24||size.height<24)return;
    for(final inset in [1.5,5.0]) {
      stroke.strokeWidth=inset==1.5?2.3:.65;
      canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(inset),const Radius.circular(17)),stroke);
    }
    stroke.strokeWidth=1.1;
    for(final x in [9.0,size.width-9]) {
      for(final y in [9.0,size.height-9]) {
        final dx=x<size.width/2?1.0:-1.0;
        final dy=y<size.height/2?1.0:-1.0;
        final path=Path()..moveTo(x,y+dy*15)..quadraticBezierTo(x+dx*2,y+dy*2,x+dx*15,y);
        canvas.drawPath(path,stroke);
        canvas.drawPath(Path()..moveTo(x+dx*5,y)..lineTo(x+dx*9,y+dy*4)
          ..lineTo(x+dx*5,y+dy*8)..lineTo(x+dx,y+dy*4)..close(),Paint()..shader=metallic);
      }
    }
  }
  @override
  bool shouldRepaint(covariant RcJewelledFrame oldDelegate)=>oldDelegate.metal!=metal;
}
