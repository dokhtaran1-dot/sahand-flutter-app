import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'royal_club_membership_page.dart';
import 'royal_score_store.dart';

/// The sealed, personal case presentation never receives the hidden prize.
/// It is purely a celebration of the player's selection.
class RoyalSelectedCasePage extends StatefulWidget {
  const RoyalSelectedCasePage({super.key, required this.caseNumber});

  final int caseNumber;

  @override
  State<RoyalSelectedCasePage> createState() => _RoyalSelectedCasePageState();
}

class _RoyalSelectedCasePageState extends State<RoyalSelectedCasePage>
    with TickerProviderStateMixin {
  static const _gold = Color(0xFFEAC77C);
  static const _cream = Color(0xFFFFEFC8);
  static const _caseArt = 'assets/image/royal_deal_personal_case.png';
  static const _stageArt = 'assets/image/royal_deal_cinema_stage_v2.png';

  late final AnimationController _opening;
  late final AnimationController _ambient;
  late final Listenable _animation;

  bool _began = false;
  bool _reduceMotion = false;
  String? _owner;

  @override
  void initState() {
    super.initState();
    _opening = AnimationController(vsync: this,
      duration: const Duration(milliseconds: 3500));
    _ambient = AnimationController(vsync: this,
      duration: const Duration(milliseconds: 7600));
    _animation = Listenable.merge([_opening, _ambient]);
    _loadRegisteredName();
  }

  /// The membership registration is authoritative; a registered game
  /// display name is the fallback. No personal data leaves this device.
  Future<void> _loadRegisteredName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final member = prefs.getString(RoyalClubMembershipPage.fullNameKey)?.trim();
      final display = member != null && member.isNotEmpty
          ? member : await RoyalScoreStore.displayName();
      if (mounted && display != null && display.trim().isNotEmpty) {
        final clean = display.trim().replaceAll(RegExp(r'\s+'), ' ');
        // A first name reads naturally on the personal case engraving.
        setState(() => _owner = clean.split(' ').first);
      }
    } catch (_) {
      // Anonymous play remains valid.
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    _reduceMotion = reduce;
    if (reduce) {
      _opening.value = 1;
      _ambient.stop();
      _began = true;
    } else if (!_began) {
      _began = true;
      _opening.forward();
      _ambient.repeat();
    } else if (!_ambient.isAnimating) {
      _ambient.repeat();
    }
  }

  @override
  void dispose() {
    _opening.dispose();
    _ambient.dispose();
    super.dispose();
  }

  double _curve(double t, double begin, double end) =>
    Curves.easeOutCubic.transform(((t - begin) / (end - begin))
        .clamp(0.0, 1.0).toDouble());

  String get _caseName => _owner == null ? 'چمدان شما' : 'چمدان $_owner';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020805),
      body: Stack(fit: StackFit.expand, children: [
        ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Image.asset(_stageArt, fit: BoxFit.cover,
            alignment: const Alignment(0, -.45),
            errorBuilder: (_, __, ___) => const ColoredBox(color: Color(0xFF041B11))),
        ),
        const DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(
          center: Alignment(0, -.05), radius: .85,
          colors: [Color(0x8012432C), Color(0xF0020C08), Color(0xFF010503)],
          stops: [0, .66, 1],
        ))),
        Positioned.fill(child: IgnorePointer(child: RepaintBoundary(
          child: AnimatedBuilder(animation: _animation, builder: (_, __) =>
            CustomPaint(painter: _PersonalStageLights(
              phase: _reduceMotion ? .15 : _ambient.value,
              reveal: _reduceMotion ? 1 : _opening.value,
            ))),
        ))),
        SafeArea(child: LayoutBuilder(builder: (context, view) {
          final compact = view.maxHeight < 560;
          final heroHeight = (view.maxHeight * (compact ? .43 : .42))
              .clamp(180.0, 370.0).toDouble();
          return Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: AnimatedBuilder(animation: _animation, builder: (context, _) {
              final t = _reduceMotion ? 1.0 : _opening.value;
              final headline = _curve(t, .05, .28);
              final appear = _curve(t, .03, .52);
              final reveal = _curve(t, .35, .76);
              final phase = _reduceMotion ? 0.0 : _ambient.value;
              final ready = _reduceMotion || t >= .54;
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, compact ? 12 : 22, 20, compact ? 12 : 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: math.max(0.0,
                    view.maxHeight - (compact ? 24 : 46))),
                  child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Opacity(opacity: headline, child: Transform.translate(
                        offset: Offset(0, (1 - headline) * -10),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.lock_outline_rounded, color: _gold,
                            size: compact ? 22 : 29),
                          const SizedBox(height: 8),
                          const Text('ROYAL DEAL',
                            style: TextStyle(color: _gold, fontSize: 13,
                              fontWeight: FontWeight.w700, letterSpacing: 4)),
                          const SizedBox(height: 6),
                          FittedBox(fit: BoxFit.scaleDown,
                            child: Text(_caseName,
                              key: const ValueKey('personal_case_title'),
                              textDirection: TextDirection.rtl,
                              style: TextStyle(color: _cream,
                                fontSize: compact ? 25 : 34, fontWeight: FontWeight.w800))),
                          Text('انتخاب شما ثبت شد',
                            textDirection: TextDirection.rtl,
                            style: TextStyle(color: Colors.white70,
                              fontSize: compact ? 12 : 14)),
                        ]),
                      )),
                      SizedBox(height: heroHeight, width: double.infinity,
                        child: LayoutBuilder(builder: (_, heroBox) {
                          final caseWidth = math.min(heroBox.maxWidth * .92,
                            heroBox.maxHeight * 1.26);
                          final oscillation = _reduceMotion ? 0.0 :
                            math.sin(phase * math.pi * 2);
                          final yaw = _reduceMotion ? 0.0 :
                            .18 * (1 - appear) + .065 * oscillation;
                          final lift = _reduceMotion ? 0.0 :
                            32 * (1 - appear) - 7 * oscillation;
                          final scale = .68 + .32 * appear;
                          return Stack(alignment: Alignment.center, children: [
                            Positioned.fill(child: IgnorePointer(
                              child: CustomPaint(painter: _RoyalHaloPainter(
                                phase: phase, reveal: appear,
                              )),
                            )),
                            Opacity(opacity: appear,
                              child: Transform.translate(offset: Offset(0, lift),
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..setEntry(3, 2, .0014)
                                    ..rotateY(yaw)
                                    ..rotateZ(_reduceMotion ? 0.0 : -.012 * oscillation)
                                    ..scale(scale, scale),
                                  child: SizedBox(width: caseWidth,
                                    child: _PersonalCaseArt(
                                      number: widget.caseNumber,
                                      owner: _owner,
                                      phase: phase,
                                      reduceMotion: _reduceMotion,
                                    )),
                                ),
                              ),
                            ),
                          ]);
                        }),
                      ),
                      Opacity(opacity: reveal,
                        child: Transform.translate(
                          offset: Offset(0, (1 - reveal) * 13),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Text('این چمدان تا پایان بازی متعلق به شماست',
                              textAlign: TextAlign.center, textDirection: TextDirection.rtl,
                              style: TextStyle(color: _cream, fontWeight: FontWeight.bold,
                                fontSize: compact ? 15 : 18, height: 1.4)),
                            const SizedBox(height: 12),
                            Text('شاید داخل همین چمدان باشد…',
                              textAlign: TextAlign.center, textDirection: TextDirection.rtl,
                              style: const TextStyle(color: Colors.white70, fontSize: 13)),
                            FittedBox(child: ShaderMask(
                              blendMode: BlendMode.srcIn,
                              shaderCallback: (bounds) => const LinearGradient(
                                begin: Alignment.topCenter,end: Alignment.bottomCenter,
                                colors: [Color(0xFFFFF3CC), Color(0xFFE5B84E),
                                  Color(0xFFAE7529)]).createShader(bounds),
                              child: Text('50,000', style: TextStyle(
                                fontFamily: 'serif', fontSize: compact ? 44 : 60,
                                color: Colors.white, fontWeight: FontWeight.w900,
                                letterSpacing: 1.3, height: 1.1)),
                            )),
                            const Text('تیکت سرگرمی · مبلغ واقعی چمدان هنوز محرمانه است',
                              textAlign: TextAlign.center, textDirection: TextDirection.rtl,
                              style: TextStyle(color: Colors.white70, fontSize: 12)),
                            SizedBox(height: compact ? 16 : 24),
                            SizedBox(width: double.infinity, height: 54,
                              child: FilledButton.icon(
                                key: const ValueKey('personal_case_continue'),
                                onPressed: ready ? () => Navigator.of(context).pop() : null,
                                icon: const Icon(Icons.arrow_forward_rounded),
                                style: FilledButton.styleFrom(
                                  backgroundColor: _gold,
                                  foregroundColor: const Color(0xFF082218),
                                  disabledBackgroundColor: const Color(0xFF365143),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                ),
                                label: const Text('ادامه بازی',
                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text('چمدان بسته می‌ماند؛ محتوای آن در این صفحه فاش نمی‌شود.',
                              textAlign: TextAlign.center, textDirection: TextDirection.rtl,
                              style: TextStyle(color: Colors.white54, fontSize: 11)),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ));
        })),
      ]),
    );
  }
}

class _PersonalCaseArt extends StatelessWidget {
  const _PersonalCaseArt({required this.number, required this.owner,
    required this.phase, required this.reduceMotion});

  final int number;
  final String? owner;
  final double phase;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1.5,
    child: LayoutBuilder(builder: (_, box) {
      final w = box.maxWidth, h = box.maxHeight;
      return Stack(fit: StackFit.expand, children: [
        Image.asset(_RoyalSelectedCasePageState._caseArt,
          fit: BoxFit.contain, filterQuality: FilterQuality.high,
          gaplessPlayback: true),
        // The plaque is positioned on the front of the photographic case.
        Positioned(left: w * .20, right: w * .20, top: h * .455, height: h * .25,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Flexible(child: FittedBox(fit: BoxFit.scaleDown,
              child: Text('$number', textAlign: TextAlign.center,
                key: const ValueKey('personal_case_number'),
                style: TextStyle(color: const Color(0xFFFFE6A3),
                  fontFamily: 'serif', fontSize: w * .14,
                  fontWeight: FontWeight.w900, height: 1,
                  shadows: const [Shadow(color: Colors.black, blurRadius: 4),
                    Shadow(color: Color(0x557F5A23), blurRadius: 16)],
                )),
            )),
            Flexible(child: FittedBox(fit: BoxFit.scaleDown,
              child: Text(owner == null ? 'چمدان شما' : 'چمدان $owner',
                textDirection: TextDirection.rtl,
                key: const ValueKey('personal_case_engraving'),
                style: TextStyle(color: const Color(0xFFFFE6A3),
                  fontSize: w * .066, fontWeight: FontWeight.bold)),
            )),
          ]),
        ),
        // Plate shimmer is clipped to the plaque, never showing the contents.
        if (!reduceMotion)
          Positioned(left: w * .18, right: w * .18, top: h * .46, height: h * .23,
            child: IgnorePointer(child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CustomPaint(painter: _PlateShimmer(phase)),
            ))),
      ]);
    }),
  );
}

class _RoyalHaloPainter extends CustomPainter {
  const _RoyalHaloPainter({required this.phase, required this.reveal});
  final double phase;
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    if (reveal <= 0) return;
    final center = Offset(size.width / 2, size.height * .76);
    final oval = Rect.fromCenter(center: center, width: size.width * .88,
      height: size.height * .19);
    final glow = Paint()..shader = ui.Gradient.radial(center,
      size.width * .48, [const Color(0xFFFFD579).withOpacity(.18 * reveal),
        Colors.transparent]);
    canvas.drawOval(oval.inflate(12), glow);
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3
      ..color = const Color(0xFFE6C482).withOpacity(.43 * reveal);
    canvas.drawOval(oval, paint);
    canvas.drawOval(oval.deflate(5), paint..color =
      const Color(0xFFE6C482).withOpacity(.18 * reveal));
    paint.strokeWidth = 2.8;
    paint.color = const Color(0xFFFFE9AE).withOpacity(.9 * reveal);
    canvas.drawArc(oval, phase * 2 * math.pi, .65, false, paint);
    canvas.drawArc(oval, phase * 2 * math.pi + math.pi, .32, false, paint);
  }

  @override
  bool shouldRepaint(covariant _RoyalHaloPainter old) =>
    old.phase != phase || old.reveal != reveal;
}

class _PersonalStageLights extends CustomPainter {
  const _PersonalStageLights({required this.phase, required this.reveal});
  final double phase, reveal;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (w == 0 || h == 0) return;
    final drift = math.sin(phase * math.pi * 2);
    final paint = Paint();
    for (var i = 0; i < 2; i++) {
      final top = Offset(w * (i == 0 ? .12 : .88), 0);
      final aim = Offset(w * (.50 + (i == 0 ? .12 : -.12) * drift), h * .57);
      final path = Path()..moveTo(top.dx - 3, 0)..lineTo(top.dx + 3, 0)
        ..lineTo(aim.dx + w * .15, aim.dy)
        ..lineTo(aim.dx - w * .15, aim.dy)..close();
      paint.shader = ui.Gradient.linear(top, aim,
        [const Color(0xFFE7C17A).withOpacity(.12 * reveal),
          const Color(0xFFEDD3A2).withOpacity(.035 * reveal), Colors.transparent],
        const [0, .48, 1]);
      canvas.drawPath(path, paint);
    }
    paint.shader = null;
    for (var i = 0; i < 28; i++) {
      final x = w * ((i * 43 % 100) / 100 + .012 * math.sin(phase * math.pi * 2 + i));
      final y = h * (((i * 67 % 100) / 100 - phase * .09) % 1.0);
      final pulse = .35 + .65 * math.sin(phase * 2 * math.pi + i).abs();
      paint.color = const Color(0xFFFFD88A).withOpacity(.22 * reveal * pulse);
      canvas.drawCircle(Offset(x,y), .6 + (i % 3) * .5, paint);
    }
  }
  @override
  bool shouldRepaint(covariant _PersonalStageLights old) =>
    old.phase != phase || old.reveal != reveal;
}

class _PlateShimmer extends CustomPainter {
  const _PlateShimmer(this.phase);
  final double phase;
  @override
  void paint(Canvas canvas, Size size) {
    final x = -size.width * .7 + phase * size.width * 2.4;
    final band = Rect.fromLTWH(x, 0, size.width * .28, size.height);
    final paint = Paint()..shader = ui.Gradient.linear(
      band.topLeft, band.topRight,
      [Colors.transparent, const Color(0x25FFF5D4), Colors.transparent],
      const [0, .50, 1]);
    canvas.drawRect(band, paint);
  }
  @override
  bool shouldRepaint(covariant _PlateShimmer old) => old.phase != phase;
}
