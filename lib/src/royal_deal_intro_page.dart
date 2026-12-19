import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart' show TickerCanceled;

import 'royal_deal_audio.dart';
import 'royal_deal_page.dart';
import 'royal_game_entry.dart';
import 'royal_score_store.dart';

/// Original Royal Club theatrical opening. Artwork is an original, text-free
/// photographic stage; the curtains, lighting, typography and controls are
/// rendered live by Flutter, rather than baked into a tappable poster.
class RoyalDealIntroPage extends StatefulWidget {
  const RoyalDealIntroPage({super.key});

  @override
  State<RoyalDealIntroPage> createState() => _RoyalDealIntroPageState();
}

class _RoyalDealIntroPageState extends State<RoyalDealIntroPage>
    with TickerProviderStateMixin {
  static const _stage = 'assets/image/royal_deal_cinema_stage_v2.png';
  static const _gold = Color(0xFFE6C482);
  static const _ivory = Color(0xFFFFEBC4);

  late final AnimationController _opening;
  late final AnimationController _ambient;
  late final AnimationController _exit;
  late final Listenable _animation;

  final AudioPlayer _music = AudioPlayer();
  final AudioPlayer _sfx = AudioPlayer();
  final List<Timer> _cues = <Timer>[];

  bool _muted = false;
  bool _leaving = false;
  bool _entryPending = false;
  bool _reduceMotion = false;
  bool _started = false;
  bool _artReady = false;

  @override
  void initState() {
    super.initState();
    _opening = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 5200),
    );
    _ambient = AnimationController(
      vsync: this, duration: const Duration(seconds: 14),
    );
    _exit = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 650),
    );
    _animation = Listenable.merge([_opening, _ambient, _exit]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    _reduceMotion = reduce;
    if (!_started) {
      _started = true;
      unawaited(_startMusic());
      // Keep the curtain closed while the photographic stage decodes.
      precacheImage(const AssetImage(_stage), context).then((_) {
        if (!mounted || _leaving) return;
        setState(() => _artReady = true);
        _playOpening();
      });
    } else if (reduce) {
      _opening.value = 1;
      _ambient.stop();
      _cancelCues();
    } else if (_artReady && !_ambient.isAnimating && !_leaving) {
      _ambient.repeat();
    }
  }

  void _playOpening() {
    if (_leaving) return;
    if (_reduceMotion) {
      _opening.value = 1;
      return;
    }
    _opening.forward();
    _ambient.repeat();
    _cues.add(Timer(const Duration(milliseconds: 550), () {
      if (mounted && !_leaving) unawaited(_playFx('case_big', volume: .45));
    }));
    _cues.add(Timer(const Duration(milliseconds: 1900), () {
      if (mounted && !_leaving) unawaited(_playFx('final_reveal', volume: .55));
    }));
    _cues.add(Timer(const Duration(milliseconds: 3900), () {
      if (mounted && !_leaving) {
        HapticFeedback.lightImpact();
        unawaited(_playFx('ui_on', volume: .35));
      }
    }));
  }

  void _cancelCues() {
    for (final timer in _cues) { timer.cancel(); }
    _cues.clear();
  }

  Future<void> _startMusic() async {
    if (_muted || _leaving) return;
    try {
      await _music.stop();
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(.75);
      if (mounted && !_muted && !_leaving) {
        await _music.play(AssetSource('audio/royal_deal_intro.mp3'));
      }
    } catch (_) {}
  }

  Future<void> _playFx(String name, {double volume = .55}) async {
    if (_muted || _reduceMotion || _leaving) return;
    try {
      await _sfx.stop();
      // Intro cues layer over the opening soundtrack without taking focus.
      await _sfx.setAudioContext(AudioContext(
        android: AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
      ));
      await _sfx.setReleaseMode(ReleaseMode.release);
      await _sfx.setVolume(volume);
      if (mounted && !_muted && !_leaving) {
        await _sfx.play(BytesSource(RoyalDealAudio.effect(name)));
      }
    } catch (_) {}
  }

  Future<void> _toggleMute() async {
    if (_leaving) return;
    setState(() => _muted = !_muted);
    try {
      if (_muted) {
        await _music.stop();
        await _sfx.stop();
      } else {
        await _startMusic();
      }
    } catch (_) {}
  }

  void _skip() {
    if (_leaving) return;
    _cancelCues();
    _opening.stop();
    _opening.value = 1;
  }

  Future<void> _startGame() async {
    if (_leaving || _entryPending || !_artReady || _opening.value < .72) return;
    setState(() => _entryPending = true);
    final admitted = await confirmRoyalGameEntry(context, RoyalScoreGame.deal);
    if (!mounted) return;
    setState(() => _entryPending = false);
    if (!admitted) return;
    setState(() => _leaving = true);
    _cancelCues();
    _opening.stop();
    _ambient.stop();
    HapticFeedback.mediumImpact();
    try {
      if (!_reduceMotion) {
        await _exit.forward().orCancel;
      }
    } on TickerCanceled {
      return;
    }
    try {
      await _music.stop();
      await _sfx.stop();
    } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
      transitionDuration: Duration(milliseconds: _reduceMotion ? 0 : 550),
      pageBuilder: (_, __, ___) => RoyalDealPage(initialSoundOn: !_muted),
      transitionsBuilder: (_, animation, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        child: child,
      ),
    ));
  }

  @override
  void dispose() {
    _cancelCues();
    _opening.dispose();
    _ambient.dispose();
    _exit.dispose();
    _music.dispose();
    _sfx.dispose();
    super.dispose();
  }

  double _ease(double start, double end, double t) => Curves.easeInOutCubic
      .transform(((t - start) / (end - start)).clamp(0.0, 1.0).toDouble());

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF020906),
    body: LayoutBuilder(builder: (context, constraints) {
      final height = constraints.maxHeight;
      // The stage stays portrait-proportioned on unfolded Fold screens and
      // tablets; on narrow Flip screens the full available width is used.
      final width = math.min(constraints.maxWidth, height * .77);
      return Stack(fit: StackFit.expand, children: [
        const DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(
          colors: [Color(0xFF133C2B), Color(0xFF020906)],
          radius: .9,
        ))),
        Center(child: SizedBox(width: width, height: height,
          child: ClipRect(child: AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              final t = _reduceMotion ? 1.0 : _opening.value;
              final phase = _ambient.value;
              final curtain = _ease(.035, .31, t);
              final title = _ease(.24, .54, t);
              final actions = _ease(.57, .81, t);
              final push = _ease(0, .66, t);
              final glow = _reduceMotion ? .5 : .5 + .5 * math.sin(phase * 2 * math.pi);
              final ready = _artReady && t >= .72 && !_leaving && !_entryPending;
              final compact = height < 520;
              final titleSize = (width * .11).clamp(21.0, 53.0).toDouble();
              final cameraScale = _reduceMotion ? 1.0 : 1.12 - .12 * push + .018 * _exit.value;
              return Stack(fit: StackFit.expand, children: [
                Transform.scale(
                  alignment: const Alignment(0, .20),
                  scale: cameraScale,
                  child: Image.asset(_stage, fit: BoxFit.cover,
                    alignment: Alignment.center, filterQuality: FilterQuality.high,
                    gaplessPlayback: true,
                    errorBuilder: (_, __, ___) => const ColoredBox(color: Color(0xFF092419))),
                ),
                const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Color(0x5C000000), Colors.transparent,
                    Colors.transparent, Color(0xE6040D09)],
                  stops: [0, .29, .66, 1],
                ))),
                IgnorePointer(child: RepaintBoundary(child: CustomPaint(
                  painter: _CinemaLights(
                    reveal: curtain, phase: _reduceMotion ? .15 : phase,
                    reduceMotion: _reduceMotion,
                  ),
                ))),
                Positioned(
                  left: 18, right: 18,
                  top: height * (compact ? .11 : .125),
                  child: Opacity(opacity: title, child: Transform.translate(
                    offset: Offset(0, _reduceMotion ? 0 : 22 * (1 - title)),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('ROYAL CLUB', textAlign: TextAlign.center,
                        style: TextStyle(color: _ivory, fontSize: compact ? 9 : 12,
                          letterSpacing: 4, fontWeight: FontWeight.w600)),
                      SizedBox(height: compact ? 5 : 10),
                      FittedBox(fit: BoxFit.scaleDown, child: ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (bounds) => const LinearGradient(
                          begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFF1CF), Color(0xFFE5BC70), Color(0xFFA4722F)],
                        ).createShader(bounds),
                        child: Text('ROYAL DEAL', textAlign: TextAlign.center,
                          style: TextStyle(fontFamily: 'serif', fontSize: titleSize,
                            color: Colors.white, fontWeight: FontWeight.w800,
                            letterSpacing: titleSize * .045, height: 1.05)),
                      )),
                      SizedBox(height: compact ? 5 : 9),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Container(width: width * .16, height: 1, color: _gold.withOpacity(.7)),
                        const Padding(padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Icon(Icons.diamond_outlined, color: _gold, size: 12)),
                        Container(width: width * .16, height: 1, color: _gold.withOpacity(.7)),
                      ]),
                    ]),
                  )),
                ),
                Align(alignment: Alignment.bottomCenter, child: SafeArea(
                  top: false,
                  minimum: EdgeInsets.fromLTRB(20, 0, 20, compact ? 10 : 24),
                  child: Opacity(opacity: actions, child: Transform.translate(
                    offset: Offset(0, _reduceMotion ? 0 : 18 * (1 - actions)),
                    child: IgnorePointer(ignoring: !ready, child: Column(
                      mainAxisSize: MainAxisSize.min, children: [
                        Text('ROYAL JACKPOT', style: TextStyle(
                          color: _gold, fontSize: compact ? 9 : 11,
                          letterSpacing: 2.8, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text('50,000', style: TextStyle(
                          fontFamily: 'serif', color: _ivory, fontWeight: FontWeight.w700,
                          fontSize: compact ? 27 : 42, height: 1.05,
                          shadows: [Shadow(color: _gold.withOpacity(glow * .36), blurRadius: 22)])),
                        Text('۲۰ چمدان · اولین ورود رایگان', textDirection: TextDirection.rtl,
                          style: TextStyle(color: Colors.white70, fontSize: compact ? 10 : 12)),
                        Text('ورودهای بعدی: ۲ تیکت RC', textDirection: TextDirection.rtl,
                          style: TextStyle(color: Colors.white70, fontSize: compact ? 9 : 11)),
                        SizedBox(height: compact ? 8 : 14),
                        Container(
                          constraints: const BoxConstraints(maxWidth: 350),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [BoxShadow(color: _gold.withOpacity(.14 + .14 * glow),
                              blurRadius: 22, spreadRadius: 1)],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            clipBehavior: Clip.antiAlias,
                            child: Ink(decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                                colors: [Color(0xFF174E36), Color(0xFF061C13)],
                              ),
                              border: Border.all(color: _gold, width: 1.5),
                              borderRadius: BorderRadius.circular(15),
                            ), child: InkWell(
                              key: const ValueKey('royal_deal_cinema_start'),
                              onTap: ready ? _startGame : null,
                              child: SizedBox(height: compact ? 48 : 58, width: double.infinity,
                                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Flexible(child: Text('ورود به بازی', textDirection: TextDirection.rtl,
                                    style: TextStyle(color: _ivory, fontSize: compact ? 14 : 18,
                                      fontWeight: FontWeight.w800))),
                                  const SizedBox(width: 10),
                                  const Icon(Icons.arrow_forward_rounded, color: _gold, size: 21),
                                ])),
                            )),
                          ),
                        ),
                      ],
                    )),
                  )),
                )),
                if (!_artReady || curtain < 1)
                  IgnorePointer(child: CustomPaint(
                    painter: _VelvetCurtain(open: _artReady ? curtain : 0),
                  )),
                // Controls remain above the curtain throughout the intro.
                SafeArea(child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 5, 10, 0),
                  child: Align(alignment: Alignment.topCenter, child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _CinemaIcon(icon: Icons.arrow_back_rounded, label: 'بازگشت',
                        onTap: () => Navigator.of(context).maybePop()),
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        if (t < .99) _CinemaIcon(icon: Icons.fast_forward_rounded,
                          label: 'رد کردن انیمیشن', onTap: _skip,
                          showLabel: width > 330),
                        const SizedBox(width: 6),
                        _CinemaIcon(icon: _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                          label: _muted ? 'فعال کردن صدا' : 'قطع صدا', onTap: _toggleMute),
                      ]),
                    ],
                  )),
                )),
                if (_exit.value > 0) IgnorePointer(child: ColoredBox(
                  color: Colors.black.withOpacity(_exit.value),
                )),
              ]);
            },
          )),
        )),
      ]);
    }),
  );
}

class _CinemaIcon extends StatelessWidget {
  const _CinemaIcon({required this.icon, required this.label, required this.onTap,
    this.showLabel = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool showLabel;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Semantics(button: true, label: label, child: Material(
      color: const Color(0xC206160F),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0x77E6C482)),
        borderRadius: BorderRadius.circular(25),
      ),
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(25),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Padding(padding: EdgeInsets.symmetric(horizontal: showLabel ? 12 : 9),
            child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: const Color(0xFFE6C482)),
                if (showLabel) ...[
                  const SizedBox(width: 5),
                  Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFFFFEBC4))),
                ],
              ]),
          ),
        ),
      ),
    )),
  );
}

/// Moving light beams, reflected gold shimmer, and restrained drifting dust.
class _CinemaLights extends CustomPainter {
  const _CinemaLights({required this.reveal, required this.phase, required this.reduceMotion});
  final double reveal;
  final double phase;
  final bool reduceMotion;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (reveal <= 0 || w <= 0 || h <= 0) return;
    final oscillation = math.sin(phase * 2 * math.pi);
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 2; i++) {
      final topX = w * (i == 0 ? .19 : .81);
      final targetX = w * (.50 + (i == 0 ? -.16 : .16) * oscillation);
      final top = Offset(topX, 0);
      final target = Offset(targetX, h * .64);
      final beam = Path()..moveTo(top.dx - 3, 0)..lineTo(top.dx + 3, 0)
        ..lineTo(target.dx + w * .17, target.dy)
        ..lineTo(target.dx - w * .17, target.dy)..close();
      paint.shader = ui.Gradient.linear(top, target,
        [const Color(0xFFFFE5B0).withOpacity(.11 * reveal),
          const Color(0xFFFFC775).withOpacity(.045 * reveal), Colors.transparent],
        const [0, .47, 1]);
      canvas.drawPath(beam, paint);
    }
    paint.shader = null;
    if (!reduceMotion) {
      for (var i = 0; i < 24; i++) {
        final x = w * (((i * 47 + 13) % 100) / 100 + .012 * math.sin(phase * 2 * math.pi + i));
        final y = h * ((((i * 73 + 19) % 100) / 100 - phase * .08) % 1.0);
        final twinkle = .45 + .55 * math.sin(phase * 2 * math.pi + i * 1.3).abs();
        paint.color = const Color(0xFFFFDEA0).withOpacity(.22 * twinkle * reveal);
        canvas.drawCircle(Offset(x,y), .6 + (i % 3) * .5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CinemaLights old) =>
    old.reveal != reveal || old.phase != phase || old.reduceMotion != reduceMotion;
}

/// Physical-feeling velvet panels separate from the photographic backdrop.
class _VelvetCurtain extends CustomPainter {
  const _VelvetCurtain({required this.open});
  final double open;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final panel = w * .51 * (1 - open);
    if (panel <= .1 || h <= 0) return;
    for (var i = 0; i < 2; i++) {
      canvas.save();
      if (i == 1) {
        canvas.translate(w, 0);
        canvas.scale(-1, 1);
      }
      final rect = Rect.fromLTWH(0, 0, panel, h);
      canvas.clipRect(rect);
      final paint = Paint()..shader = ui.Gradient.linear(
        Offset.zero, Offset(panel, 0),
        const [Color(0xFF02170E), Color(0xFF1E4F38),
          Color(0xFF041A11), Color(0xFF113D29), Color(0xFF020D08)],
        const [0, .18, .43, .73, 1],
      );
      canvas.drawRect(rect, paint);
      final foldWidth = math.max(12.0, panel / 5);
      for (double x = -foldWidth; x < panel; x += foldWidth) {
        final fold = Rect.fromLTWH(x, 0, foldWidth, h);
        paint.shader = ui.Gradient.linear(Offset(x, 0), Offset(x + foldWidth, 0),
          const [Color(0x55000000), Color(0x001E6047),
            Color(0x4467AB85), Color(0x66000000)],
          const [0, .30, .56, 1]);
        canvas.drawRect(fold, paint);
      }
      paint.shader = ui.Gradient.linear(Offset.zero, Offset(0, h),
        const [Color(0x7A000000), Colors.transparent, Color(0xAA000000)]);
      canvas.drawRect(rect, paint);
      paint.shader = null;
      paint.color = const Color(0xFFB99758);
      paint.strokeWidth = 1.5;
      canvas.drawLine(Offset(panel - 2, 0), Offset(panel - 2, h), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _VelvetCurtain old) => old.open != open;
}


