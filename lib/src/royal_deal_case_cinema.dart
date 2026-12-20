import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'royal_club_style.dart';

/// Each frame contains the same physical briefcase at a different lid angle.
/// Amounts are live text, passed only after the actual game reveal.
class RoyalDealCaseCinema extends StatefulWidget {
  const RoyalDealCaseCinema({
    super.key,
    required this.caseNumber,
    required this.value,
    required this.favorable,
    required this.reduceMotion,
  });

  static const openingDuration = Duration(milliseconds: 1500);
  static const frames = <String>[
    'assets/image/royal_case_reveal_closed.webp',
    'assets/image/royal_case_reveal_half.webp',
    'assets/image/royal_case_reveal_open.webp',
  ];

  final int caseNumber;
  final int? value;
  final bool? favorable;
  final bool reduceMotion;

  @override
  State<RoyalDealCaseCinema> createState() => _RoyalDealCaseCinemaState();
}

class _RoyalDealCaseCinemaState extends State<RoyalDealCaseCinema>
    with TickerProviderStateMixin {
  static const gold = Color(0xFFEAC875);
  static const ivory = Color(0xFFFFE8AE);
  late final AnimationController _opening;
  late final AnimationController _reveal;
  late final Listenable _animation;

  @override
  void initState() {
    super.initState();
    _opening = AnimationController(vsync: this, duration: RoyalDealCaseCinema.openingDuration);
    _reveal = AnimationController(vsync: this, duration: const Duration(milliseconds: 950));
    _animation = Listenable.merge([_opening, _reveal]);
    if (widget.reduceMotion || widget.value != null) {
      _opening.value = 1;
    } else {
      _opening.forward();
    }
    if (widget.value != null) _startReveal();
  }

  void _startReveal() {
    _opening.value = 1;
    if (widget.reduceMotion) {
      _reveal.value = 1;
    } else {
      _reveal.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant RoyalDealCaseCinema oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == null && widget.value != null) _startReveal();
    if (widget.reduceMotion && !oldWidget.reduceMotion) {
      _opening.stop();
      _opening.value = 1;
      if (widget.value != null) {
        _reveal.stop();
        _reveal.value = 1;
      }
    }
  }

  @override
  void dispose() {
    _opening.dispose();
    _reveal.dispose();
    super.dispose();
  }

  double _ease(double t, double begin, double end) =>
      Curves.easeInOutCubic.transform(((t - begin) / (end - begin))
        .clamp(0.0, 1.0).toDouble());

  String _format(int number) => number.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: widget.value == null ? 'در حال باز کردن چمدان ${widget.caseNumber}'
      : 'چمدان ${widget.caseNumber}، ${widget.value} تیکت حذف شد',
    child: AbsorbPointer(
      child: ColoredBox(
        color: const Color(0xE3020805),
        child: SafeArea(
          child: LayoutBuilder(builder: (context, bounds) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: 420,
                    height: 590,
                    child: AnimatedBuilder(
                      animation: _animation,
                      builder: (context, _) {
                        final t = widget.reduceMotion ? 1.0 : _opening.value;
                        final opened = widget.value != null;
                        final reveal = opened ? (widget.reduceMotion ? 1.0 : _reveal.value) : 0.0;
                        final appear = _ease(t, 0, .30);
                        final half = _ease(t, .20, .58);
                        final full = _ease(t, .54, .96);
                        final ticketIn = _ease(reveal, 0, .48);
                        final resultIn = _ease(reveal, .35, .92);
                        final accent = widget.favorable == false
                            ? const Color(0xFFEAA681) : const Color(0xFFD9F8D8);
                        return Opacity(
                          opacity: widget.reduceMotion ? 1.0 : .72 + .28 * appear,
                          child: Transform.scale(
                            scale: widget.reduceMotion ? 1.0 : .94 + .06 * appear,
                            child: CustomPaint(
                              foregroundPainter: const RcJewelledFrame(),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(26),
                                child: Stack(fit: StackFit.expand, children: [
                                  DecoratedBox(decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                                      colors: [Color(0xFF174C36), Color(0xFF051B12),
                                        Color(0xFF020B07), Color(0xFF123A28)],
                                      stops: [0, .32, .75, 1]),
                                    borderRadius: BorderRadius.circular(26),
                                    border: Border.all(color: gold, width: 1.7),
                                  )),
                                  Positioned.fill(child: IgnorePointer(
                                    child: CustomPaint(painter: _CaseLightPainter(
                                      opening: t, reveal: reveal, reduced: widget.reduceMotion,
                                    )),
                                  )),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(19, 25, 19, 21),
                                    child: Column(children: [
                                      const Icon(Icons.diamond_outlined, color: gold, size: 20),
                                      const SizedBox(height: 7),
                                      Text('CASE ${widget.caseNumber}',
                                        style: const TextStyle(color: ivory, fontFamily: 'serif',
                                          fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 4)),
                                      const SizedBox(height: 13),
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(19),
                                          child: Stack(fit: StackFit.expand, children: [
                                            const ColoredBox(color: Color(0xFF04120C)),
                                            Transform.scale(
                                              scale: widget.reduceMotion ? 1.0 : 1 + .055 * t,
                                              child: Stack(fit: StackFit.expand, children: [
                                                _frame(0),
                                                Opacity(opacity: half, child: _frame(1)),
                                                Opacity(opacity: full, child: _frame(2)),
                                                if (opened)
                                                  _TicketEngraving(
                                                    amount: _format(widget.value!),
                                                    progress: ticketIn,
                                                    reduced: widget.reduceMotion,
                                                  ),
                                              ]),
                                            ),
                                            Positioned.fill(child: IgnorePointer(
                                              child: CustomPaint(painter: _CaseLightPainter(
                                                opening: t, reveal: reveal, reduced: widget.reduceMotion,
                                                insideCase: true,
                                              )),
                                            )),
                                            const DecoratedBox(decoration: BoxDecoration(
                                              borderRadius: BorderRadius.all(Radius.circular(19)),
                                              border: Border.fromBorderSide(BorderSide(color: Color(0xB9EAC875))),
                                            )),
                                          ]),
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      SizedBox(height: 128,
                                        child: Column(mainAxisAlignment: MainAxisAlignment.center,
                                          children: opened ? [
                                            Opacity(opacity: resultIn,
                                              child: Transform.translate(
                                                offset: Offset(0, widget.reduceMotion ? 0 : 14 * (1 - resultIn)),
                                                child: FittedBox(fit: BoxFit.scaleDown,
                                                  child: Text(_format(widget.value!),
                                                    key: const ValueKey('royal-case-revealed-value'),
                                                    style: TextStyle(color: ivory, fontSize: 57,
                                                      fontWeight: FontWeight.w900, fontFamily: 'serif',
                                                      height: 1.05, shadows: [
                                                        Shadow(color: gold.withOpacity(.4), blurRadius: 16),
                                                      ]))))),
                                            const SizedBox(height: 6),
                                            const Text('تیکت سرگرمی حذف شد', textDirection: TextDirection.rtl,
                                              style: TextStyle(color: Colors.white70, fontSize: 15)),
                                            const SizedBox(height: 7),
                                            Opacity(opacity: resultIn,
                                              child: Text(widget.favorable == true
                                                ? 'به نفع شما' : 'به نفع شما نبود',
                                                textDirection: TextDirection.rtl,
                                                style: TextStyle(color: accent, fontSize: 17,
                                                  fontWeight: FontWeight.w800))),
                                          ] : [
                                            const Text('در حال باز شدن چمدان',
                                              textDirection: TextDirection.rtl,
                                              style: TextStyle(color: ivory, fontSize: 20,
                                                fontWeight: FontWeight.w700)),
                                            const SizedBox(height: 16),
                                            SizedBox(width: 142, child: ClipRRect(
                                              borderRadius: BorderRadius.circular(4),
                                              child: LinearProgressIndicator(
                                                value: t, color: gold, minHeight: 3,
                                                backgroundColor: const Color(0x664A5B45)))),
                                          ])),
                                    ]),
                                  ),
                                ]),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    ),
  );

  Widget _frame(int index) => Image.asset(
    RoyalDealCaseCinema.frames[index], fit: BoxFit.cover,
    alignment: Alignment.center, filterQuality: FilterQuality.high,
    excludeFromSemantics: true,
    errorBuilder: (_, __, ___) => const Center(
      child: Icon(Icons.work_outline_rounded, color: gold, size: 82)),
  );
}

/// Live engraving on the gold ticket inside the open-case photograph.
/// The frame is square and BoxFit.cover is centered, so the engraving
/// follows the exact same crop and zoom as the briefcase artwork.
class _TicketEngraving extends StatelessWidget {
  const _TicketEngraving({required this.amount, required this.progress,
    required this.reduced});
  final String amount;
  final double progress;
  final bool reduced;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(builder: (context, box) {
      final side = math.max(box.maxWidth, box.maxHeight);
      final x = (box.maxWidth - side) / 2;
      final y = (box.maxHeight - side) / 2;
      // The blank golden plaque in the approved open frame spans ~.25–.74
      // horizontally and .52–.64 vertically.
      return Stack(fit: StackFit.expand, children: [
        Positioned(
          left: x + side * .30,
          top: y + side * .536,
          width: side * .40,
          height: side * .082,
          child: Opacity(
            opacity: reduced ? 1.0 : progress,
            child: Transform.scale(
              scale: reduced ? 1.0 : .92 + .08 * progress,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(amount,
                  key: const ValueKey('royal-case-ticket-value'),
                  maxLines: 1,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: Color(0xFF301C04),
                    fontFamily: 'serif',
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                    height: 1.0,
                    shadows: [
                      Shadow(color: Color(0xBFFFF1AA), offset: Offset(0, 1.2), blurRadius: 1),
                    ],
                  )),
              ),
            ),
          ),
        ),
      ]);
    }),
  );
}

/// Brief cinematic light spill and falling golden dust; no flashing strobe.
class _CaseLightPainter extends CustomPainter {
  const _CaseLightPainter({
    required this.opening, required this.reveal, required this.reduced,
    this.insideCase = false,
  });
  final double opening, reveal;
  final bool reduced, insideCase;

  @override
  void paint(Canvas canvas, Size size) {
    if (reduced || size.isEmpty) return;
    final intensity = math.sin(math.pi * opening.clamp(0.0, 1.0)).abs() * .28
        + math.sin(math.pi * reveal.clamp(0.0, 1.0)).abs() * .23;
    if (intensity <= .001) return;
    final center = Offset(size.width * .5, size.height * (insideCase ? .62 : .46));
    final radius = size.shortestSide * (insideCase ? .55 : .8);
    final light = Paint()..shader = ui.Gradient.radial(center, radius, [
      const Color(0xFFFFD98A).withOpacity(intensity),
      const Color(0xFFFFBA54).withOpacity(intensity * .27),
      Colors.transparent,
    ], const [0, .28, 1]);
    canvas.drawCircle(center, radius, light);
    final p = Paint();
    final time = opening + reveal;
    for (var i = 0; i < (insideCase ? 30 : 18); i++) {
      final angle = i * 2.399963;
      final distance = size.shortestSide * (.07 + ((i * 17) % 29) / 85) * (.5 + time * .47);
      final pos = center + Offset(math.cos(angle) * distance,
        math.sin(angle) * distance - size.height * .09 * time);
      p.color = const Color(0xFFFFE3A4).withOpacity(
        (intensity * (1.2 + ((i * 3) % 7) * .09)).clamp(0.0, .8).toDouble());
      canvas.drawCircle(pos, .7 + (i % 3) * .6, p);
    }
  }

  @override
  bool shouldRepaint(covariant _CaseLightPainter oldDelegate) =>
    oldDelegate.opening != opening || oldDelegate.reveal != reveal ||
    oldDelegate.reduced != reduced || oldDelegate.insideCase != insideCase;
}
