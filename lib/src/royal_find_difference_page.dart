import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'royal_club_style.dart';
import 'package:flutter/services.dart';

import 'royal_leaderboard_page.dart';
import 'royal_score_store.dart';
import 'royal_game_entry.dart';

/// Three original photorealistic nature rounds. Image B changes a fixed set
/// of local photographic details, and each tap target matches the altered area.
/// Both images retain the same aspect ratio and use normalized hit coordinates.
class RoyalFindDifferencePage extends StatefulWidget {
  const RoyalFindDifferencePage({super.key, this.initialSoundOn = true});

  final bool initialSoundOn;

  @override
  State<RoyalFindDifferencePage> createState() =>
      _RoyalFindDifferencePageState();
}

class _Spot {
  const _Spot(this.position, this.effect, {this.source, this.radius = .06});
  final Offset position;
  // 0 copies a neighboring photographic patch. Other effects recolor details.
  final int effect;
  final Offset? source;
  final double radius;
}

class _Level {
  const _Level(this.title, this.image, this.spots,
      {required this.seconds, required this.requiredDifferences});

  final String title;
  final String image;
  final List<_Spot> spots;
  final int seconds;
  final int requiredDifferences;
}

const _gold = Color(0xFFE8C36A);
const _ruby = Color(0xFFA92038);
const _ivory = Color(0xFFFFF1DB);
const _jade = Color(0xFF78C9A3);

const List<_Level> _levels = [
  _Level('ALPINE LAKE', 'assets/image/royal_difference_alpine.png', [
    _Spot(Offset(.23, .075), 0, source: Offset(.42, .075), radius: .075),
    _Spot(Offset(.72, .49), 1, radius: .065),
    _Spot(Offset(.095, .74), 2, radius: .075),
    _Spot(Offset(.285, .80), 3, radius: .06),
    _Spot(Offset(.925, .75), 4, radius: .07),
  ], seconds: 60, requiredDifferences: 5),
  _Level('MEDITERRANEAN COAST', 'assets/image/royal_difference_coast.png', [
    _Spot(Offset(.89, .355), 0, source: Offset(.80, .355), radius: .045),
    _Spot(Offset(.50, .16), 1, radius: .061),
    _Spot(Offset(.105, .645), 3, radius: .06),
    _Spot(Offset(.675, .72), 2, radius: .065),
    _Spot(Offset(.85, .91), 3, radius: .05),
    _Spot(Offset(.29, .44), 4, radius: .055),
    _Spot(Offset(.72, .20), 1, radius: .06),
  ], seconds: 50, requiredDifferences: 7),
  _Level('SECRET WATERFALL', 'assets/image/royal_difference_forest.png', [
    _Spot(Offset(.20, .23), 3, radius: .048),
    _Spot(Offset(.08, .565), 1, radius: .05),
    _Spot(Offset(.29, .53), 2, radius: .05),
    _Spot(Offset(.43, .56), 4, radius: .048),
    _Spot(Offset(.76, .24), 1, radius: .047),
    _Spot(Offset(.925, .50), 3, radius: .045),
    _Spot(Offset(.875, .71), 2, radius: .048),
    _Spot(Offset(.515, .89), 3, radius: .048),
    _Spot(Offset(.22, .83), 1, radius: .045),
    _Spot(Offset(.61, .685), 4, radius: .045),
  ], seconds: 40, requiredDifferences: 10),
];

class _RoyalFindDifferencePageState
    extends State<RoyalFindDifferencePage> {
  Timer? _timer;
  final AudioPlayer _music = AudioPlayer();
  late bool _muted;

  int _level = 0;
  int _remaining = _levels.first.seconds;
  int _lives = 3;
  int _score = 0;
  int _fastRounds = 0;
  bool _playing = false;
  bool _entryAccepted = false;
  bool _entryPending = false;
  bool _finished = false;
  bool _hintUsed = false;
  final Set<int> _found = <int>{};

  _Level get _current => _levels[_level];

  @override
  void initState() {
    super.initState();
    _muted = !widget.initialSoundOn;
    unawaited(_startMusic());
  }

  Future<void> _startMusic() async {
    if (!mounted || _muted || _finished) return;
    try {
      await _music.stop();
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(.75);
      if (mounted && !_muted && !_finished) {
        await _music.play(AssetSource('audio/royal_difference_theme.mp3'));
      }
    } catch (_) {}
  }

  Future<void> _toggleMute() async {
    setState(() => _muted = !_muted);
    if (_muted) {
      try { await _music.stop(); } catch (_) {}
    } else {
      await _startMusic();
    }
  }

  void _showRules() => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: const Color(0xFF08291D),
      title: const Text('راهنمای بازی', textDirection: TextDirection.rtl,
        style: TextStyle(color: _gold)),
      content: const Text(
        'بار اول رایگان • دفعات بعد ۱ تیکت RC\n'
        'مرحله اول: ۵ تفاوت / ۶۰ ثانیه\n'
        'مرحله دوم: ۷ تفاوت / ۵۰ ثانیه\n'
        'مرحله سوم: ۱۰ تفاوت / ۴۰ ثانیه\n'
        'هر اشتباه: یک جان، ۲۵ امتیاز و ۵ ثانیه جریمه.',
        textDirection: TextDirection.rtl,
        style: TextStyle(color: Colors.white, height: 1.65),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(dialogContext),
        child: const Text('بستن'))],
    ),
  );

  Future<void> _startRound() async {
    if (_playing || _finished || _entryPending) return;
    if (!_entryAccepted) {
      setState(() => _entryPending = true);
      final admitted = await confirmRoyalGameEntry(context, RoyalScoreGame.difference);
      if (!mounted) return;
      setState(() => _entryPending = false);
      if (!admitted) return;
      _entryAccepted = true;
    }
    _timer?.cancel();
    setState(() => _playing = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_playing) return;
      if (_remaining <= 1) {
        timer.cancel();
        setState(() {
          _remaining = 0;
          _playing = false;
        });
        _finishGame(completed: false);
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _tapImage(TapDownDetails tap, Size imageSize) {
    if (!_playing || _finished) return;
    final point = tap.localPosition;
    final decorations = _current.spots.take(_current.requiredDifferences).toList();
    int? hit;

    for (int i = 0; i < decorations.length; i++) {
      if (_found.contains(i)) continue;
      final target = Offset(
        decorations[i].position.dx * imageSize.width,
        decorations[i].position.dy * imageSize.height,
      );
      final hitRadius = _level == 0
          ? math.max(24.0, imageSize.width * .072)
          : _level == 1
              ? math.max(20.0, imageSize.width * .058)
              : math.max(16.0, imageSize.width * .045);
      if ((target - point).distance <= hitRadius) {
        hit = i;
        break;
      }
    }

    if (hit == null) {
      HapticFeedback.mediumImpact();
      setState(() {
        _lives--;
        _remaining = math.max(0, _remaining - 5);
        _score = math.max(0, _score - 25);
      });
      if (_lives == 0 || _remaining == 0) _finishGame(completed: false);
      return;
    }

    HapticFeedback.selectionClick();
    setState(() {
      _found.add(hit!);
      _score += 100;
    });
    if (_found.length == _current.requiredDifferences) _completeRound();
  }

  void _hint() {
    if (!_playing || _hintUsed) return;
    int? next;
    for (int i = 0; i < _current.requiredDifferences; i++) {
      if (!_found.contains(i)) {
        next = i;
        break;
      }
    }
    if (next == null) return;
    HapticFeedback.lightImpact();
    setState(() {
      _found.add(next!);
      _hintUsed = true;
      _score = math.max(0, _score - 50);
    });
    if (_found.length == _current.requiredDifferences) _completeRound();
  }

  void _completeRound() {
    if (!_playing) return;
    _timer?.cancel();
    setState(() {
      _playing = false;
      _score += (_remaining * 2) + (_lives * 30);
      if (_remaining >= 30) _fastRounds++;
    });

    if (_level == _levels.length - 1) {
      _finishGame(completed: true);
      return;
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _RoyalDialog(
        title: 'LEVEL COMPLETE',
        subtitle: 'تمام ${_current.requiredDifferences} تفاوت پیدا شد!',
        score: _score,
        button: 'مرحله بعد',
        onPressed: () {
          Navigator.pop(dialogContext);
          setState(() {
            _level++;
            _remaining = _levels[_level].seconds;
            _lives = 3;
            _found.clear();
            _hintUsed = false;
          });
          _startRound();
        },
      ),
    );
  }

  Future<void> _finishGame({required bool completed}) async {
    if (_finished) return;
    _timer?.cancel();
    setState(() {
      _finished = true;
      _playing = false;
    });
    if (!_muted) unawaited(_music.stop().catchError((_) {}));
    final points = _score;
    // Local entertainment rewards: complete all three levels for 750;
    // finish all three quickly for 1,500. Incomplete games earn zero.
    final tickets = completed ? 750 + (_fastRounds == _levels.length ? 750 : 0) : 0;
    bool saved = true;
    try {
      await RoyalScoreStore.recordScore(
        RoyalScoreGame.difference,
        points,
        tickets: tickets,
      );
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _RoyalDialog(
        title: completed ? 'ROYAL WINNER' : 'GAME OVER',
        subtitle: completed
            ? 'هر سه مرحله را تکمیل کردی! +$tickets تیکت آزمایشی'
            : 'امتیاز این دور: $points',
        score: points,
        footer: saved
            ? 'امتیاز و تیکت سرگرمی این دستگاه ثبت شد.'
            : 'خطا در ذخیره‌سازی؛ امتیاز این دور ثبت نشد.',
        button: 'بازی مجدد',
        onPressed: () {
          Navigator.pop(dialogContext);
          _reset();
        },
        secondary: 'بازگشت به Royal Club',
        onSecondary: () {
          Navigator.pop(dialogContext);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _level = 0;
      _remaining = _levels.first.seconds;
      _lives = 3;
      _score = 0;
      _fastRounds = 0;
      _found.clear();
      _playing = false;
      _finished = false;
      _entryAccepted = false;
      _hintUsed = false;
    });
    unawaited(_startMusic());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _music.dispose();
    super.dispose();
  }

  Widget _metric(IconData icon, String value, String caption, {Color color = _gold}) {
    return Expanded(child: FittedBox(fit: BoxFit.scaleDown,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 15),
          const SizedBox(width: 4),
          Text(value, style: TextStyle(color: color, fontSize: 17,
            fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 2),
        Text(caption, style: const TextStyle(color: Colors.white70, fontSize: 10)),
      ]),
    ));
  }

  Widget _photoBoard(_Level level) => LayoutBuilder(builder: (context, bounds) {
    // Use whichever arrangement gives both complete 3:2 photographs the
    // largest possible size. No cropping, stretching, or vertical scrolling.
    const gap = 8.0;
    const labelHeight = 18.0;
    const ratio = 1.5;
    final verticalWidth = math.min(bounds.maxWidth,
      math.max(0.0, (bounds.maxHeight - gap - 2 * labelHeight) / 2) * ratio);
    final horizontalWidth = math.min((bounds.maxWidth - gap) / 2,
      math.max(0.0, bounds.maxHeight - labelHeight) * ratio);
    final sideBySide = bounds.maxWidth >= 500 && horizontalWidth > verticalWidth;
    final width = math.max(1.0, sideBySide ? horizontalWidth : verticalWidth);
    final spots = level.spots.take(level.requiredDifferences).toList();
    Widget photo(bool altered) => _DifferencePhoto(
      key: ValueKey(altered ? 'difference_altered_photo' : 'difference_original_photo'),
      image: level.image, spots: spots, altered: altered, found: _found,
      onTap: _tapImage, width: width,
      title: altered ? 'FIND ${level.requiredDifferences} DIFFERENCES' : 'ORIGINAL',
    );
    return Center(child: sideBySide
      ? Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center,
          children: [photo(false), const SizedBox(width: gap), photo(true)])
      : Column(mainAxisSize: MainAxisSize.min,
          children: [photo(false), const SizedBox(height: gap), photo(true)]));
  });

  @override
  Widget build(BuildContext context) {
    final level = _current;
    return RcScaffold(
      backgroundColor: const Color(0xFF020D08),
      appBar: AppBar(
        toolbarHeight: 50,
        backgroundColor: const Color(0xFF041B12),
        foregroundColor: _gold,
        centerTitle: true,
        titleSpacing: 0,
        title: const FittedBox(fit: BoxFit.scaleDown,
          child: Text('FIND THE DIFFERENCE',
            style: TextStyle(letterSpacing: .6, fontSize: 17, fontWeight: FontWeight.w800))),
        actions: [
          IconButton(
            tooltip: _muted ? 'پخش موسیقی' : 'قطع موسیقی',
            visualDensity: VisualDensity.compact,
            onPressed: _toggleMute,
            icon: Icon(_muted ? Icons.volume_off_rounded : Icons.volume_up_rounded, size: 20),
          ),
          IconButton(tooltip: 'راهنمای بازی', visualDensity: VisualDensity.compact,
            onPressed: _playing ? null : _showRules, icon: const Icon(Icons.info_outline, size: 20)),
          IconButton(
            tooltip: 'جدول امتیازات',
            visualDensity: VisualDensity.compact,
            onPressed: _playing ? null : () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const RoyalLeaderboardPage())),
            icon: const Icon(Icons.leaderboard_rounded, size: 20),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: LinearGradient(
          colors: [Color(0x66164B36), Color(0x33051E14), Colors.transparent],
          begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: SafeArea(top: false, child: LayoutBuilder(builder: (context, bounds) {
          final compact = bounds.maxHeight < 560;
          return Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1400),
            child: Padding(padding: const EdgeInsets.fromLTRB(10, 4, 10, 5),
              child: Column(children: [
                SizedBox(height: compact ? 65 : 75,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFF08291D),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: _gold.withOpacity(.66))),
                    child: Column(children: [
                      FittedBox(fit: BoxFit.scaleDown,
                        child: Text('${level.title}  •  ${_level + 1}/${_levels.length}',
                          maxLines: 1, style: const TextStyle(color: _gold,
                            fontSize: 15, fontWeight: FontWeight.w800))),
                      const SizedBox(height: 3),
                      Expanded(child: Row(children: [
                        _metric(Icons.timer_outlined, '${_remaining}s', 'زمان',
                          color: _remaining <= 10 ? const Color(0xFFFF6F85) : _gold),
                        _metric(Icons.favorite, '$_lives', 'جان', color: _ruby),
                        _metric(Icons.find_replace_rounded, '${_found.length}/${level.requiredDifferences}', 'تفاوت'),
                        _metric(Icons.stars_rounded, '$_score', 'امتیاز'),
                      ])),
                    ]),
                  ),
                ),
                const SizedBox(height: 3),
                SizedBox(height: 20, child: Center(child: FittedBox(fit: BoxFit.scaleDown,
                  child: Text('در دو تصویر، ${level.requiredDifferences} تفاوت را پیدا کن',
                    textDirection: TextDirection.rtl, maxLines: 1,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700))))),
                Expanded(child: _photoBoard(level)),
                const SizedBox(height: 4),
                SizedBox(width: double.infinity, height: 43,
                  child: !_playing && !_finished
                    ? FilledButton.icon(
                      key: const ValueKey('difference_start'),
                      onPressed: _entryPending ? null : _startRound,
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      label: FittedBox(fit: BoxFit.scaleDown, child: Text(_entryPending
                        ? 'در حال بررسی ورود…' : _level == 0 ? 'شروع بازی' : 'شروع مرحله')),
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFF17583D),
                        foregroundColor: Colors.white, side: const BorderSide(color: _gold),
                        padding: const EdgeInsets.symmetric(horizontal: 10)))
                    : OutlinedButton.icon(
                      key: const ValueKey('difference_hint'),
                      onPressed: _playing && !_hintUsed ? _hint : null,
                      icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                      label: FittedBox(fit: BoxFit.scaleDown,
                        child: Text(_hintUsed ? 'راهنمای این مرحله استفاده شد' : 'راهنمایی (۵۰ امتیاز)')),
                      style: OutlinedButton.styleFrom(foregroundColor: _gold,
                        side: const BorderSide(color: _gold),
                        padding: const EdgeInsets.symmetric(horizontal: 10))),
                ),
                if (!_entryAccepted) const SizedBox(height: 18, child: Center(
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text('بار اول رایگان • دفعات بعد ۱ تیکت RC',
                    textDirection: TextDirection.rtl, style: TextStyle(color: Colors.white70, fontSize: 11))))),
              ]),
            ),
          ));
        })),
      ),
    );
  }
}

class _DifferencePhoto extends StatelessWidget {
  const _DifferencePhoto({
    super.key,
    required this.image,
    required this.spots,
    required this.altered,
    required this.found,
    required this.onTap,
    required this.title,
    required this.width,
  });

  final String image;
  final List<_Spot> spots;
  final bool altered;
  final Set<int> found;
  final void Function(TapDownDetails, Size) onTap;
  final String title;
  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width / 1.5;
    final size = Size(width, height);
    final diameter = math.min(47.0, math.max(22.0, width * .085));
    return SizedBox(width: width, child: Column(
      mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 18, child: Align(alignment: Alignment.centerLeft,
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(title,
            style: const TextStyle(color: _gold, letterSpacing: 1.1,
              fontWeight: FontWeight.bold, fontSize: 10))))),
        SizedBox(width: width, height: height, child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: GestureDetector(behavior: HitTestBehavior.opaque,
            onTapDown: (details) => onTap(details, size),
            child: Stack(fit: StackFit.expand, children: [
              Image.asset(image, width: width, height: height, fit: BoxFit.fill,
                filterQuality: FilterQuality.high),
              if (altered)
                for (final spot in spots)
                  _DifferencePatch(image: image, spot: spot, imageSize: size),
              for (final index in found)
                Positioned(
                  left: spots[index].position.dx * width - diameter / 2,
                  top: spots[index].position.dy * height - diameter / 2,
                  child: IgnorePointer(child: Container(
                    width: diameter, height: diameter,
                    decoration: BoxDecoration(shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF73E0A8), width: 3),
                      boxShadow: const [BoxShadow(color: Color(0x9973E0A8), blurRadius: 10)]),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
                  )),
                ),
              IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _gold, width: 1.5)))),
            ]),
          ),
        )),
      ],
    ));
  }
}

/// A feathered patch uses the same source photograph, optionally sampling
/// a neighboring detail or changing its color. The unchanged scene remains
/// photographic, and the precise location is also the game's tap target.
class _DifferencePatch extends StatelessWidget {
  const _DifferencePatch({required this.image, required this.spot, required this.imageSize});
  final String image;
  final _Spot spot;
  final Size imageSize;

  static const _filters = <List<double>>[
    [1,0,0,0,0, 0,1,0,0,0, 0,0,1,0,0, 0,0,0,1,0],
    [1.18,0,0,0,18, 0,.78,0,0,5, 0,0,.62,0,0, 0,0,0,1,0],
    [.65,.55,0,0,20, 0,.72,0,0,-12, .2,0,.85,0,25, 0,0,0,1,0],
    [.65,0,.25,0,5, 0,.86,0,0,12, .40,0,.92,0,22, 0,0,0,1,0],
    [.82,0,0,0,-14, 0,.76,0,0,-4, 0,0,1.08,0,18, 0,0,0,1,0],
  ];

  @override
  Widget build(BuildContext context) {
    final w = imageSize.width, h = imageSize.height;
    final radius = w * spot.radius;
    final x = spot.position.dx * w, y = spot.position.dy * h;
    final source = spot.source ?? spot.position;
    return Positioned(
      left: x - radius, top: y - radius,
      width: radius * 2, height: radius * 2,
      child: IgnorePointer(
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) => const RadialGradient(
            colors: [Colors.white, Colors.white, Colors.transparent],
            stops: [0, .63, 1],
          ).createShader(bounds),
          child: Stack(clipBehavior: Clip.hardEdge, children: [
            Positioned(left: radius - source.dx * w, top: radius - source.dy * h,
              width: w, height: h,
              child: ColorFiltered(
                colorFilter: ColorFilter.matrix(_filters[spot.effect]),
                child: Image.asset(image, width: w, height: h, fit: BoxFit.fill,
                  filterQuality: FilterQuality.high),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _RoyalDialog extends StatelessWidget {
  const _RoyalDialog({
    required this.title,
    required this.subtitle,
    required this.score,
    required this.button,
    required this.onPressed,
    this.footer,
    this.secondary,
    this.onSecondary,
  });

  final String title;
  final String subtitle;
  final int score;
  final String button;
  final VoidCallback onPressed;
  final String? footer;
  final String? secondary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF092B1F),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
        side: const BorderSide(color: _gold, width: 1.5),
      ),
      title: Column(
        children: [
          const Icon(Icons.workspace_premium_rounded,
              color: _gold, size: 49),
          const SizedBox(height: 6),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: _gold, fontWeight: FontWeight.w900,
                  fontSize: 22)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(subtitle, textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: const TextStyle(color: Colors.white, height: 1.5)),
          const SizedBox(height: 14),
          Text('$score POINTS',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _gold,
                  fontSize: 27, fontWeight: FontWeight.w900)),
          if (footer != null) ...[
            const SizedBox(height: 12),
            Text(footer!, textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(color: Colors.white60,
                    fontSize: 12, height: 1.5)),
          ],
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF17583D),
              foregroundColor: Colors.white),
          child: Text(button),
        ),
        if (secondary != null)
          TextButton(
            onPressed: onSecondary,
            child: Text(secondary!,
                style: const TextStyle(color: _gold)),
          ),
      ],
    );
  }
}

