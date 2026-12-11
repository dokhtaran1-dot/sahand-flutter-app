import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'royal_club_style.dart';

import 'royal_deal_audio.dart';
import 'royal_score_store.dart';

class RoyalDealPage extends StatefulWidget {
  const RoyalDealPage({super.key});

  @override
  State<RoyalDealPage> createState() => _RoyalDealPageState();
}

class _RoyalDealPageState extends State<RoyalDealPage> {
  static const _gold = Color(0xFFE8C36A);
  static const _goldBright = Color(0xFFFFE49A);
  static const _burgundy = Color(0xFF17583D);
  static const _deepBurgundy = Color(0xFF08271B);

  final _rnd = Random();
  final _music = AudioPlayer();
  final _sfx = AudioPlayer();

  final List<int> _rewards = [
    10, 25, 50, 75, 100,
    150, 200, 250, 300, 400,
    500, 650, 800, 1000, 1500,
    2000, 3000, 5000, 10000, 50000,
  ];

  late List<int> _caseValues;
  final Set<int> _opened = {};

  int? _myCase;
  int round = 1;
  int openedThisRound = 0;
  int? bankerOffer;
  bool ended = false;
  bool soundOn = true;

  Timer? _revealTimer;
  int? _revealingCase;
  bool _bankerCalling = false;
  bool _resultStarted = false;
  bool get _reduceMotion => MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  int get _toOpen =>
      round == 1 ? 5 : round == 2 ? 4 : round == 3 ? 3 : round == 4 ? 2 : 1;

  int get _remainingToOpen => max(0, _toOpen - openedThisRound);

  @override
  void initState() {
    super.initState();
    _caseValues = [..._rewards]..shuffle(_rnd);
    _startMusic();
  }

  Future<void> _startMusic() async {
    if (!soundOn) return;
    try {
      await _music.stop();
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(.30);
      await _music.play(BytesSource(RoyalDealAudio.theme()));
    } catch (_) {}
  }

  Future<void> _fx(String name, {double volume = .8}) async {
    if (!soundOn) return;
    try {
      await _sfx.stop();
      await _sfx.setReleaseMode(ReleaseMode.release);
      await _sfx.setVolume(volume);
      await _sfx.play(BytesSource(RoyalDealAudio.effect(name)));
    } catch (_) {}
  }

  Future<void> _toggleSound() async {
    setState(() => soundOn = !soundOn);
    if (soundOn) {
      await _startMusic();
      await _fx('ui_on', volume: .55);
    } else {
      await _music.stop();
      await _sfx.stop();
    }
  }

  void _pick(int i) {
    if (ended || _revealingCase != null || _bankerCalling || _opened.contains(i)) return;

    if (_myCase == null) {
      setState(() => _myCase = i);
      HapticFeedback.selectionClick();
      _fx('case_select');
      return;
    }

    if (i == _myCase || bankerOffer != null || openedThisRound >= _toOpen) return;

    setState(() => _revealingCase = i);
    HapticFeedback.lightImpact();
    _fx('case_select', volume: .55);
    final reduced = _reduceMotion;
    _revealTimer = Timer(Duration(milliseconds: reduced ? 0 : 650), () {
      if (!mounted || ended) return;
      final value = _caseValues[i];
      setState(() {
        _opened.add(i);
        openedThisRound++;
      });
      _fx('case_open', volume: .75);
      HapticFeedback.selectionClick();
      _revealTimer = Timer(Duration(milliseconds: reduced ? 0 : 850), () {
        if (!mounted || ended) return;
        setState(() => _revealingCase = null);
        if (openedThisRound >= _toOpen) _callBanker();
      });
    });
  }

  void _callBanker() {
    if (!mounted || ended || _bankerCalling || bankerOffer != null) return;
    final remaining = <int>[
      for (var i = 0; i < _caseValues.length; i++)
        if (!_opened.contains(i)) _caseValues[i],
    ];
    if (remaining.isEmpty) return;
    final avg = remaining.reduce((a, b) => a + b) / remaining.length;
    final factor = 0.58 + min(round * .07, .28);
    final offer = ((avg * factor) / 10).round() * 10;
    setState(() => _bankerCalling = true);
    _fx('banker_ring', volume: .8);
    HapticFeedback.mediumImpact();
    _revealTimer = Timer(Duration(milliseconds: _reduceMotion ? 0 : 1050), () {
      if (!mounted || ended) return;
      setState(() {
        _bankerCalling = false;
        bankerOffer = offer;
      });
    });
  }

  void _deal() {
    if (ended || bankerOffer == null) return;
    _revealTimer?.cancel();
    final win = bankerOffer ?? 0;
    setState(() => ended = true);
    _fx('deal_win', volume: 1);
    _result(
      'DEAL',
      'پیشنهاد بانکدار را قبول کردی\n$win تیکت R1',
      win,
    );
  }

  void _noDeal() {
    if (ended || bankerOffer == null) return;
    _revealTimer?.cancel();
    _fx('no_deal', volume: .95);

    setState(() {
      bankerOffer = null;
      round++;
      openedThisRound = 0;
    });

    final unopenedOthers = List.generate(20, (i) => i)
        .where((i) => !_opened.contains(i) && i != _myCase)
        .toList();

    if (unopenedOthers.isEmpty) {
      final win = _caseValues[_myCase!];
      setState(() => ended = true);
      _fx(win == 50000 ? 'jackpot' : 'final_reveal', volume: .85);
      _result(win == 50000 ? 'ROYAL JACKPOT' : 'FINAL CASE', 'جعبه شما: $win تیکت R1', win);
    }
  }

  String? _rewardImage(int value) {
    if (value == 50000) return 'assets/image/deal_jackpot.png';
    return null;
  }

  Future<void> _result(String title, String text, int points) async {
    if (_resultStarted) return;
    _resultStarted = true;
    bool saved = true;
    try {
      await RoyalScoreStore.recordScore(RoyalScoreGame.deal, points, tickets: points);
    } catch (_) { saved = false; }
    await _music.stop().catchError((_) {});

    if (!mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(.92),
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF03130C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: _gold, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RcLuxuryEmblem(icon: points == 50000 ? Icons.emoji_events_rounded : Icons.workspace_premium_rounded, size: 78),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _goldBright,
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                text,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  height: 1.7,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: points.toDouble()),
                duration: Duration(milliseconds: _reduceMotion ? 0 : 900),
                builder: (_, value, __) => FittedBox(child: Text(value.round().toString(),
                  style: const TextStyle(color: _goldBright, fontSize: 44, fontWeight: FontWeight.w900))),
              ),
              Text(saved ? 'تیکت سرگرمی ثبت شد' : 'ثبت تیکت ناموفق بود',
                textDirection: TextDirection.rtl, style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 4),
              const Text('بدون ارزش نقدی یا امکان دریافت جایزه واقعی',textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,style: TextStyle(color: Colors.white60,fontSize: 11)),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'بازگشت به رویال کلاب',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    _music.dispose();
    _sfx.dispose();
    super.dispose();
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _gold),
          ),
          Expanded(
            child: Column(
              children: [
                const Icon(
                  Icons.workspace_premium_rounded,
                  color: _gold,
                  size: 26,
                ),
                const SizedBox(height: 1),
                const Text(
                  'DEAL OR NO DEAL',
                  style: TextStyle(
                    color: _goldBright,
                    fontWeight: FontWeight.w900,
                    fontSize: 19,
                    letterSpacing: 1.7,
                  ),
                ),
                Text(
                  'ROYAL CLUB',
                  style: TextStyle(
                    color: Colors.white.withOpacity(.72),
                    fontSize: 9,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _toggleSound,
            tooltip: soundOn ? 'قطع صدا' : 'پخش صدا',
            icon: Icon(
              soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: _gold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _gameHeading() {
    if (_myCase == null) {
      return const Column(
        children: [
          Text(
            'چمدان خود را انتخاب کنید',
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 3),
          Text(
            'CHOOSE YOUR CASE',
            style: TextStyle(
              color: _gold,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 2.2,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'این چمدان تا پایان بازی با شما می‌ماند',
            textDirection: TextDirection.rtl,
            style: TextStyle(color: Colors.white60, fontSize: 11.5),
          ),
        ],
      );
    }

    return Column(
      children: [
        Text(
          'ROUND $round',
          style: const TextStyle(
            color: _gold,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '$_remainingToOpen چمدان دیگر باز کنید',
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
          decoration: BoxDecoration(
            color: _burgundy.withOpacity(.48),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _gold.withOpacity(.75)),
          ),
          child: Text(
            'چمدان شما  •  ${_myCase! + 1}',
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              color: _goldBright,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  Widget _caseOnStage(int i) {
    final isMine = i == _myCase;
    final isOpen = _opened.contains(i);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _pick(i),
        borderRadius: BorderRadius.circular(13),
        splashColor: _gold.withOpacity(.08),
        highlightColor: Colors.transparent,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.fromLTRB(3, 8, 3, 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              if (isMine)
                BoxShadow(
                  color: const Color(0xFFFF2441).withOpacity(.40),
                  blurRadius: 18,
                  spreadRadius: 3,
                ),
              if (!isMine && !isOpen)
                BoxShadow(
                  color: _gold.withOpacity(.13),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: isOpen ? _openedStageCase(i) : _closedStageCase(i, isMine),
        ),
      ),
    );
  }

  Widget _closedStageCase(int i, bool isMine) {
    final edge = isMine ? const Color(0xFFFF5A6A) : _gold;

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -5,
          width: 34,
          height: 15,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(8),
              ),
              border: Border.all(color: edge, width: 1.5),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF020F09),
                  Color(0xFF5A3718),
                  Color(0xFF0C0805),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: edge.withOpacity(.22),
                  blurRadius: 7,
                ),
              ],
            ),
          ),
        ),
        Positioned.fill(
          top: 4,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF4C2C11),
                  Color(0xFF09271B),
                  Color(0xFF050505),
                ],
                stops: [0, .42, 1],
              ),
              border: Border.all(
                color: edge,
                width: isMine ? 2.1 : 1.35,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.72),
                  blurRadius: 9,
                  offset: const Offset(0, 7),
                ),
                BoxShadow(
                  color: edge.withOpacity(isMine ? .32 : .15),
                  blurRadius: isMine ? 16 : 9,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 7,
          right: 7,
          top: 14,
          height: 2,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              gradient: const LinearGradient(
                colors: [
                  Colors.transparent,
                  Color(0xFFFFE8A3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Container(
          width: 43,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xED080706),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: edge, width: 1.35),
            boxShadow: [
              BoxShadow(
                color: edge.withOpacity(.17),
                blurRadius: 8,
              ),
            ],
          ),
          child: Text(
            '${i + 1}',
            style: const TextStyle(
              color: _goldBright,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        if (isMine)
          const Positioned(
            left: -4,
            right: -4,
            bottom: -15,
            child: Text(
              'MY CASE',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFFF6C78),
                fontSize: 7.8,
                fontWeight: FontWeight.w900,
                letterSpacing: .8,
              ),
            ),
          ),
      ],
    );
  }

  Widget _openedStageCase(int i) {
    final value = _caseValues[i];
    final jackpot = value == 50000;

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -5,
          width: 34,
          height: 15,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(8),
              ),
              border: Border.all(color: _gold.withOpacity(.7), width: 1.2),
              color: const Color(0xFF061F15),
            ),
          ),
        ),
        Positioned.fill(
          top: 4,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: jackpot
                    ? const [Color(0xFF216344), Color(0xFF062119)]
                    : const [Color(0xFF12412E), Color(0xFF03160D)],
              ),
              border: Border.all(
                color: jackpot ? _goldBright : _gold.withOpacity(.68),
                width: jackpot ? 1.8 : 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (jackpot ? _goldBright : _gold).withOpacity(.18),
                  blurRadius: jackpot ? 16 : 8,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(.70),
                  blurRadius: 9,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              jackpot
                  ? Icons.workspace_premium_rounded
                  : Icons.confirmation_number_outlined,
              color: jackpot ? _goldBright : _gold,
              size: 18,
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$value',
                style: TextStyle(
                  color: jackpot ? _goldBright : Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const Text(
              'R1',
              style: TextStyle(
                color: _gold,
                fontSize: 7.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _luxuryCaseStage() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const columns = 5;
        const rows = 4;
        const hGap = 8.0;
        const vGap = 15.0;
        const hPad = 14.0;
        const topPad = 36.0;
        const bottomPad = 22.0;

        final usableW = constraints.maxWidth - (hPad * 2) - (hGap * 4);
        final usableH =
            constraints.maxHeight - topPad - bottomPad - (vGap * 3);
        final cellW = usableW / columns;
        final cellH = usableH / rows;

        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: const _RoyalDealStagePainter(),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -.92),
                      radius: 1.05,
                      colors: [
                        _goldBright.withOpacity(.11),
                        _gold.withOpacity(.035),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: hPad,
              right: hPad,
              top: topPad,
              bottom: bottomPad,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: hGap,
                  mainAxisSpacing: vGap,
                  childAspectRatio: cellW / cellH,
                ),
                itemCount: 20,
                itemBuilder: (_, i) => _caseOnStage(i),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 6,
              child: IgnorePointer(
                child: Text(
                  _myCase == null
                      ? 'CHOOSE YOUR CASE'
                      : 'ROYAL DEAL  •  ROUND $round',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _goldBright,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.1,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _bankerOverlay() {
    final remaining = _caseValues.length - _opened.length;

    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(.92),
        alignment: Alignment.center,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 520),
            padding: const EdgeInsets.fromLTRB(17, 17, 17, 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: _gold, width: 1.5),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF164B36), Color(0xFF03160D), Colors.black],
              ),
              boxShadow: const [
                BoxShadow(color: Color(0x557C4E13), blurRadius: 34),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'ROYAL BANKER',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _goldBright,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'تماس بانکدار',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 205,
                  width: double.infinity,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: _gold, width: 1.4),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      'assets/image/deal_banker.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black,
                        border: Border.all(color: _gold, width: 1.5),
                        boxShadow: const [
                          BoxShadow(color: Color(0x557C4E13), blurRadius: 14),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.phone_in_talk_rounded,color:_goldBright,size:30),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'BANKER OFFER',
                          style: TextStyle(
                            color: _gold,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.6,
                          ),
                        ),
                        Text(
                          '${bankerOffer!}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 42,
                            height: 1,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Text(
                          'R1 TICKETS',
                          style: TextStyle(
                            color: _gold,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.8,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('$remaining چمدان باقی مانده • بدون محدودیت زمان تصمیم',textDirection:TextDirection.rtl,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white70,fontSize:12)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _deal,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _gold,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text(
                            'DEAL\nقبول',
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _noDeal,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _burgundy,
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: _gold, width: 1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text(
                            'NO DEAL\nادامه',
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _lockedCaseHotspot(int i, Rect r) {
    final isMine = i == _myCase;
    final isOpen = _opened.contains(i);
    final value = _caseValues[i];

    return Positioned(
      left: r.left,
      top: r.top,
      width: r.width,
      height: r.height,
      child: Semantics(
        button: true,
        label: 'Case ${i + 1}',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _pick(i),
            borderRadius: BorderRadius.circular(18),
            splashColor: _goldBright.withOpacity(.12),
            highlightColor: Colors.transparent,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: isOpen
                    ? const Color(0xCC092D20)
                    : Colors.transparent,
                border: Border.all(
                  color: isMine
                      ? const Color(0xFFFF4056)
                      : isOpen
                          ? _goldBright.withOpacity(.85)
                          : Colors.transparent,
                  width: isMine ? 4 : isOpen ? 2.5 : 0,
                ),
                boxShadow: [
                  if (isMine)
                    BoxShadow(
                      color: const Color(0xFFFF2943).withOpacity(.60),
                      blurRadius: 24,
                      spreadRadius: 5,
                    ),
                  if (isOpen)
                    BoxShadow(
                      color: _gold.withOpacity(.26),
                      blurRadius: 18,
                      spreadRadius: 2,
                    ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  if (isOpen)
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          value == 50000
                              ? Icons.workspace_premium_rounded
                              : Icons.confirmation_number_rounded,
                          color: value == 50000 ? _goldBright : _gold,
                          size: 25,
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '$value',
                            style: TextStyle(
                              color: value == 50000
                                  ? _goldBright
                                  : Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const Text(
                          'R1',
                          style: TextStyle(
                            color: _gold,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ],
                    ),
                  if (isMine && !isOpen)
                    const Positioned(
                      left: -8,
                      right: -8,
                      bottom: -22,
                      child: Text(
                        'MY CASE',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFFFD7DD),
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          shadows: [
                            Shadow(
                              color: Color(0xFFFF243E),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cinematicOverlay() {
    final index = _revealingCase;
    final revealed = index != null && _opened.contains(index);
    final value = revealed ? _caseValues[index!] : null;
    final title = _bankerCalling ? 'INCOMING CALL' : 'CASE ${(index ?? 0) + 1}';
    return Positioned.fill(child:Semantics(liveRegion:true,
      label: _bankerCalling ? 'تماس بانکدار' : revealed ? 'چمدان باز شد: $value' : 'در حال باز کردن چمدان',
      child:AbsorbPointer(child:ColoredBox(color:const Color(0xB9000804),
        child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:320),
          child:Padding(padding:const EdgeInsets.all(20),
            child:TweenAnimationBuilder<double>(key:ValueKey('$index-$revealed-$_bankerCalling'),
              tween:Tween(begin:0.0,end:1.0),
              duration:Duration(milliseconds:_reduceMotion?0:300),
              curve:Curves.easeOutCubic,
              builder:(_,p,child)=>Opacity(opacity:p,child:Transform.scale(scale:.96+.04*p,child:child)),
              child:CustomPaint(foregroundPainter:const RcJewelledFrame(),
                child:Container(padding:const EdgeInsets.all(22),decoration:RcStyle.panel(radius:25),
                  child:Column(mainAxisSize:MainAxisSize.min,children:[
                    Text(title,style:const TextStyle(color:_gold,letterSpacing:2,fontWeight:FontWeight.w800)),
                    const SizedBox(height:12),
                    RcLuxuryEmblem(icon:_bankerCalling?Icons.phone_in_talk_rounded:revealed?Icons.inventory_2_outlined:Icons.work_outline,size:80),
                    const SizedBox(height:12),
                    FittedBox(child:Text(revealed?value.toString():_bankerCalling?'ROYAL BANKER':'OPENING',
                      style:const TextStyle(color:_goldBright,fontSize:34,fontWeight:FontWeight.w900))),
                    Text(_bankerCalling?'پیشنهاد بانکدار در حال نمایش است':revealed?'مبلغ چمدان بازشده (حذف شد)':'در حال باز شدن چمدان',
                      textDirection:TextDirection.rtl,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white70)),
                    if(revealed)const Text('تیکت سرگرمی',style:TextStyle(color:Colors.white60,fontSize:11)),
                  ])),
              ),
            ),
          ),
        )),
      )),
    ));
  }

  Widget _lockedGameArtwork() {
    const artW = 941.0;
    const artH = 1672.0;
    const art = 'assets/image/royal_deal_game_final.png';

    final boxes = <Rect>[
      const Rect.fromLTWH(18, 900, 170, 182),
      const Rect.fromLTWH(195, 900, 170, 182),
      const Rect.fromLTWH(380, 900, 170, 182),
      const Rect.fromLTWH(555, 900, 170, 182),
      const Rect.fromLTWH(738, 900, 170, 182),

      const Rect.fromLTWH(18, 1075, 170, 160),
      const Rect.fromLTWH(195, 1075, 170, 160),
      const Rect.fromLTWH(380, 1075, 170, 160),
      const Rect.fromLTWH(555, 1075, 170, 160),
      const Rect.fromLTWH(738, 1075, 170, 160),

      const Rect.fromLTWH(18, 1240, 170, 170),
      const Rect.fromLTWH(195, 1240, 170, 170),
      const Rect.fromLTWH(380, 1240, 170, 170),
      const Rect.fromLTWH(555, 1240, 170, 170),
      const Rect.fromLTWH(738, 1240, 170, 170),

      const Rect.fromLTWH(18, 1415, 170, 170),
      const Rect.fromLTWH(195, 1415, 170, 170),
      const Rect.fromLTWH(380, 1415, 170, 170),
      const Rect.fromLTWH(555, 1415, 170, 170),
      const Rect.fromLTWH(738, 1415, 170, 170),
    ];

    return RcArtworkViewport(
        artWidth: artW,
        artHeight: artH,
        fitScreen: true, backdropAsset: 'assets/image/royal_deal_game_locked.png',
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              art,
              width: artW,
              height: artH,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.high,
              isAntiAlias: true,
              gaplessPlayback: true,
            ),

            Positioned(
              left: 22,
              top: 28,
              width: 105,
              height: 104,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  customBorder: const CircleBorder(),
                  splashColor: _gold.withOpacity(.08),
                ),
              ),
            ),
            Positioned(
              right: 22,
              top: 28,
              width: 105,
              height: 104,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _toggleSound,
                  customBorder: const CircleBorder(),
                  splashColor: _gold.withOpacity(.08),
                ),
              ),
            ),

            Positioned(left: 145, right: 145, top: 792, height: 94,
              child: IgnorePointer(child: Container(
                decoration: RcStyle.panel(radius: 22),
                alignment: Alignment.center,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('50,000 · ${_opened.any((i) => _caseValues[i] == 50000) ? 'ELIMINATED' : 'IN PLAY'}', style: const TextStyle(color: _goldBright, fontSize: 30, fontWeight: FontWeight.w900)),
                  Text(_myCase == null ? '۲۰ چمدان · یک چمدان انتخاب کنید' : 'مرحله $round · $_remainingToOpen چمدان دیگر',
                    textDirection: TextDirection.rtl, style: const TextStyle(color: Colors.white, fontSize: 23)),
                  const Text('تیکت سرگرمی · بدون جایزه واقعی',textDirection: TextDirection.rtl, style: TextStyle(color: Colors.white70,fontSize: 17)),
                ]),
              )),
            ),
            for (var i = 0; i < boxes.length; i++)
              _lockedCaseHotspot(i, boxes[i]),

            if (!soundOn)
              const Positioned(
                right: 52,
                top: 58,
                child: IgnorePointer(
                  child: Icon(
                    Icons.volume_off_rounded,
                    color: Color(0xFFFFE49A),
                    size: 33,
                  ),
                ),
              ),
          ],
        ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _lockedGameArtwork(),
          if (_revealingCase != null || _bankerCalling) _cinematicOverlay(),
          if (bankerOffer != null) _bankerOverlay(),
        ],
      ),
    );
  }
}

class _RoyalDealStagePainter extends CustomPainter {
  const _RoyalDealStagePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const gold = Color(0xFFE8C36A);

    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF031A10),
          Color(0xFF0C3828),
          Color(0xFF090606),
          Colors.black,
        ],
        stops: [0, .36, .72, 1],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);

    final curtain = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF041F15),
          Color(0xFF1F5E41),
          Color(0xFF093121),
        ],
      ).createShader(Offset.zero & size);

    final left = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * .18, 0)
      ..quadraticBezierTo(
        size.width * .14,
        size.height * .24,
        size.width * .08,
        size.height * .55,
      )
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(left, curtain);

    final right = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width * .82, 0)
      ..quadraticBezierTo(
        size.width * .86,
        size.height * .24,
        size.width * .92,
        size.height * .55,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(right, curtain);

    final tierFill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF2C2115),
          Color(0xFF0B0806),
          Color(0xFF020202),
        ],
      ).createShader(Offset.zero & size);
    final edge = Paint()
      ..color = gold.withOpacity(.74)
      ..strokeWidth = 1.2;

    for (var row = 0; row < 4; row++) {
      final top = size.height * (.205 + row * .195);
      final bottom = top + size.height * .155;
      final inset = size.width * (.06 - row * .008);
      final path = Path()
        ..moveTo(inset, top)
        ..lineTo(size.width - inset, top)
        ..lineTo(size.width - inset * .55, bottom)
        ..lineTo(inset * .55, bottom)
        ..close();
      canvas.drawPath(path, tierFill);
      canvas.drawLine(
        Offset(inset, top),
        Offset(size.width - inset, top),
        edge,
      );
    }

    final aisle = Path()
      ..moveTo(size.width * .43, size.height * .10)
      ..lineTo(size.width * .57, size.height * .10)
      ..lineTo(size.width * .78, size.height)
      ..lineTo(size.width * .22, size.height)
      ..close();
    final aislePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          gold.withOpacity(.045),
          gold.withOpacity(.018),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(aisle, aislePaint);

    final floor = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          gold.withOpacity(.025),
          Colors.black.withOpacity(.72),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, floor);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

