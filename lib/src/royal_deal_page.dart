import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'royal_club_style.dart';

import 'royal_deal_audio.dart';
import 'royal_deal_live_host.dart';
import 'royal_deal_case_reaction.dart';
import 'royal_deal_case_cinema.dart';
import 'royal_deal_rules.dart';
import 'royal_selected_case_page.dart';
import 'royal_score_store.dart';
import 'royal_club_membership_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'royal_rewards_page.dart';
import 'royal_leaderboard_page.dart';

class RoyalDealPage extends StatefulWidget {
  const RoyalDealPage({super.key, this.initialSoundOn = true});

  final bool initialSoundOn;

  @override
  State<RoyalDealPage> createState() => _RoyalDealPageState();
}

class _RoyalDealPageState extends State<RoyalDealPage> {
  static const _gold = Color(0xFFE8C36A);
  static const _goldBright = Color(0xFFFFE49A);
  static const _burgundy = Color(0xFF17583D);
  static const _deepBurgundy = Color(0xFF08271B);
  static const _gameMusicVolume = .65;
  static const _bankerMusicVolume = .32;
  static const _resultMusicVolume = .48;
  static const _bankerRingDuration = Duration(milliseconds: 3700);
  static const _caseReactionDuration = Duration(milliseconds: 2800);
  static const _caseDecisionSeconds = 30;
  static const _offerDecisionSeconds = 20;

  final _rnd = Random();
  final _music = AudioPlayer();
  final _sfx = AudioPlayer();

  final List<int> _rewards = RoyalDealRules.rewards;

  late List<int> _caseValues;
  final Set<int> _opened = {};

  int? _myCase;
  bool _caseSelectionShowing = false;
  int round = 1;
  int openedThisRound = 0;
  int? bankerOffer;
  bool ended = false;
  late bool soundOn;

  Timer? _revealTimer;
  Timer? _decisionTimer;
  int _decisionSeconds = _caseDecisionSeconds;
  int? _revealingCase;
  bool? _favorableReveal;
  bool _bankerCalling = false;
  bool _resultStarted = false;
  bool _liveStudio = false;
  bool _caseFramesCached = false;
  int? _entertainmentBalance;
  bool get _reduceMotion => MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  int get _toOpen =>
      RoyalDealRules.casesToOpen(round);

  int get _remainingToOpen => max(0, _toOpen - openedThisRound);

  @override
  void initState() {
    super.initState();
    soundOn = widget.initialSoundOn;
    _caseValues = [..._rewards]..shuffle(_rnd);
    _startMusic();
    _loadBalance();
    _startDecisionClock(offer: false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_caseFramesCached) {
      _caseFramesCached = true;
      for (final frame in RoyalDealCaseCinema.frames) {
        unawaited(precacheImage(AssetImage(frame), context, onError: (_, __) {}));
      }
    }
  }

  bool get _choosingCase => !ended && !_caseSelectionShowing &&
      _revealingCase == null && !_bankerCalling && bankerOffer == null;

  void _stopDecisionClock() {
    _decisionTimer?.cancel();
    _decisionTimer = null;
  }

  void _startDecisionClock({required bool offer}) {
    _stopDecisionClock();
    if (!mounted || ended) return;
    setState(() => _decisionSeconds = offer ? _offerDecisionSeconds : _caseDecisionSeconds);
    _decisionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || ended) {
        timer.cancel();
        return;
      }
      // Do not run down the player's time behind a dialog or while the app
      // is in the background. The next valid action resets the full clock.
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (ModalRoute.of(context)?.isCurrent == false ||
          (lifecycle != null && lifecycle != AppLifecycleState.resumed)) return;
      if (offer ? bankerOffer == null : !_choosingCase) return;
      setState(() => _decisionSeconds = max(0, _decisionSeconds - 1));
      if (_decisionSeconds != 0) return;
      _stopDecisionClock();
      if (offer) {
        // The owner chose automatic DEAL when the offer expires.
        _deal(automatic: true);
      } else {
        // Draw only from cases the player could legally select; never
        // change the pre-shuffled hidden ticket values.
        final eligible = List<int>.generate(_caseValues.length, (i) => i)
            .where((i) => i != _myCase && !_opened.contains(i)).toList();
        if (eligible.isNotEmpty) _pick(eligible[_rnd.nextInt(eligible.length)]);
      }
    });
  }

  Widget _decisionClock({required bool offer, double fontSize = 14}) {
    final limit = offer ? _offerDecisionSeconds : _caseDecisionSeconds;
    final seconds = _decisionSeconds.clamp(0, limit).toInt();
    final color = seconds <= 5 ? const Color(0xFFFF9C73) : _goldBright;
    return Semantics(
      label: offer ? '$seconds ثانیه تا قبول خودکار پیشنهاد' : '$seconds ثانیه تا انتخاب خودکار چمدان',
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.timer_outlined, color: color, size: fontSize * 1.15),
          SizedBox(width: fontSize * .3),
          Text('00:${seconds.toString().padLeft(2, '0')}',
            style: TextStyle(color: color, fontSize: fontSize * 1.32,
              fontWeight: FontWeight.w900, fontFamily: 'monospace')),
          SizedBox(width: fontSize * .4),
          Flexible(child: Text(offer ? 'تا قبول خودکار' : 'تا انتخاب خودکار',
            textDirection: TextDirection.rtl, maxLines: 1,
            style: TextStyle(color: Colors.white70, fontSize: fontSize))),
        ]),
        SizedBox(height: fontSize * .23),
        ClipRRect(borderRadius: BorderRadius.circular(9),
          child: LinearProgressIndicator(value: seconds / limit,
            minHeight: fontSize * .19, color: color,
            backgroundColor: const Color(0xFF293C30))),
      ]),
    );
  }

  Future<void> _loadBalance() async {
    try {
      final balance=await RoyalScoreStore.ticketBalance();
      if(mounted)setState(()=>_entertainmentBalance=balance);
    } catch (_) {}
  }

  Future<void> _startMusic() async {
    if (!mounted || !soundOn || ended) return;
    try {
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(_bankerCalling ? _bankerMusicVolume : _gameMusicVolume);
      if (mounted && soundOn && !ended && _music.state != PlayerState.playing) {
        await _music.play(AssetSource('audio/royal_deal_gameplay.mp3'));
      }
    } catch (_) {}
  }

  Future<void> _fx(String name, {double volume = .8}) async {
    if (!soundOn) return;
    try {
      await _sfx.stop();
      // Effects mix with the existing soundtrack instead of requesting
      // Android audio focus and pausing the music player.
      await _sfx.setAudioContext(AudioContext(
        android: AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
      ));
      await _sfx.setReleaseMode(ReleaseMode.release);
      await _sfx.setVolume(volume);
      if (!mounted || !soundOn) return;
      if (name == 'banker_ring') {
        if (!_bankerCalling) return;
        await _music.setVolume(_bankerMusicVolume);
        if (!mounted || !soundOn || !_bankerCalling) return;
        await _sfx.play(AssetSource('audio/royal_deal_banker_ring.mp3'));
      } else if (name == 'case_favorable' || name == 'case_unfavorable') {
        await _sfx.play(AssetSource('audio/royal_deal_${name}.mp3'));
      } else {
        await _sfx.play(BytesSource(RoyalDealAudio.effect(name)));
      }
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
    if (ended || _caseSelectionShowing || _revealingCase != null || _bankerCalling || _opened.contains(i)) return;

    if (_myCase == null) {
      _stopDecisionClock();
      setState(() {
        _myCase = i;
        _caseSelectionShowing = true;
      });
      HapticFeedback.mediumImpact();
      unawaited(_fx('case_big', volume: .65));
      unawaited(_showSelectedCase(i));
      return;
    }

    if (i == _myCase || bankerOffer != null || openedThisRound >= _toOpen) return;

    _stopDecisionClock();
    setState(() { _revealingCase = i; _favorableReveal = null; });
    HapticFeedback.lightImpact();
    _fx('case_select', volume: .55);
    final reduced = _reduceMotion;
    _revealTimer = Timer(reduced ? Duration.zero : RoyalDealCaseCinema.openingDuration, () {
      if (!mounted || ended) return;
      final value = _caseValues[i];
      final favorable = raisesRemainingAverage(value, [
        for (var index = 0; index < _caseValues.length; index++)
          if (!_opened.contains(index)) _caseValues[index],
      ]);
      setState(() {
        _opened.add(i);
        openedThisRound++;
        _favorableReveal = favorable;
      });
      _fx(favorable ? 'case_favorable' : 'case_unfavorable',
        volume: favorable ? .95 : .82);
      HapticFeedback.selectionClick();
      _revealTimer = Timer(soundOn ? _caseReactionDuration : Duration(milliseconds: reduced ? 0 : 1650), () {
        if (!mounted || ended) return;
        setState(() { _revealingCase = null; _favorableReveal = null; });
        if (_opened.length == _caseValues.length - 1) {
          final win = _caseValues[_myCase!];
          setState(() => ended = true);
          _fx(win == RoyalDealRules.jackpot ? 'jackpot' : 'final_reveal', volume: .85);
          _result(win == RoyalDealRules.jackpot ? 'ROYAL JACKPOT' : 'FINAL CASE',
            'چمدان شما: $win تیکت سرگرمی', win);
        } else if (openedThisRound >= _toOpen) {
          _callBanker();
        } else {
          _startDecisionClock(offer: false);
        }
      });
    });
  }

  Future<void> _showSelectedCase(int index) async {
    // The animation receives only the chosen number, never its hidden value.
    // The existing round and shuffled values remain untouched behind it.
    final duration = Duration(milliseconds: _reduceMotion ? 0 : 360);
    try {
      await Navigator.of(context).push<void>(PageRouteBuilder<void>(
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        pageBuilder: (_, __, ___) => RoyalSelectedCasePage(caseNumber: index + 1),
        transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
      ));
    } finally {
      if (mounted) {
        setState(() => _caseSelectionShowing = false);
        _startDecisionClock(offer: false);
      }
    }
  }

  void _callBanker() {
    if (!mounted || ended || _bankerCalling || bankerOffer != null) return;
    final remaining = <int>[
      for (var i = 0; i < _caseValues.length; i++)
        if (!_opened.contains(i)) _caseValues[i],
    ];
    if (remaining.length < 2) return;
    final offer = RoyalDealRules.bankerOffer(remaining, round);
    setState(() => _bankerCalling = true);
    _fx('banker_ring', volume: .8);
    HapticFeedback.mediumImpact();
    _revealTimer = Timer(soundOn ? _bankerRingDuration : Duration(milliseconds: _reduceMotion ? 0 : 1050), () {
      if (!mounted || ended) return;
      setState(() {
        _bankerCalling = false;
        bankerOffer = offer;
      });
      unawaited(_sfx.stop().catchError((_) {}));
      unawaited(_music.setVolume(_gameMusicVolume).catchError((_) {}));
      _startDecisionClock(offer: true);
    });
  }

  void _deal({bool automatic = false}) {
    if (ended || bankerOffer == null) return;
    _stopDecisionClock();
    _revealTimer?.cancel();
    final win = bankerOffer ?? 0;
    setState(() { ended = true; bankerOffer = null; });
    _fx('deal_win', volume: 1);
    _result(
      'DEAL',
      automatic ? 'زمان پایان یافت؛ پیشنهاد بانکدار خودکار قبول شد' : 'پیشنهاد بانکدار را پذیرفتید',
      win,
    );
  }

  void _noDeal() {
    if (ended || bankerOffer == null) return;
    _stopDecisionClock();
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
    } else {
      _startDecisionClock(offer: false);
    }
  }

  String? _rewardImage(int value) {
    if (value == 50000) return 'assets/image/deal_jackpot.png';
    return null;
  }

  Future<void> _result(String title, String text, int points) async {
    if (_resultStarted) return;
    _resultStarted = true;
    _stopDecisionClock();
    // Audio plugin completion must never block the score/result UI.
    // Keep the game soundtrack audible through the final result screen.
    // Leaving the route disposes the player.
    if (soundOn) unawaited(_music.setVolume(_resultMusicVolume).catchError((_) {}));
    bool saved = true;
    try {
      await RoyalScoreStore.recordScore(RoyalScoreGame.deal, points, tickets: points);
    } catch (_) { saved = false; }
    await _loadBalance();

    if (!mounted) return;

    final personal = title == 'DEAL' ? _myCase : null;
    String owner = 'شما';
    if (personal != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final member = prefs.getString(RoyalClubMembershipPage.fullNameKey)?.trim();
        final display = member != null && member.isNotEmpty
            ? member : await RoyalScoreStore.displayName();
        if (display != null && display.trim().isNotEmpty) {
          owner = display.trim().split(RegExp(r'\s+')).first;
        }
      } catch (_) { /* Anonymous players can still see the reveal. */ }
    }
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (personal != null) ...[
                Text('چمدان $owner  ·  ${personal+1}', textDirection: TextDirection.rtl,
                  style: const TextStyle(fontSize:19, color:_goldBright)),
                const SizedBox(height:8),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin:0.0, end:1.0),
                  duration: _reduceMotion ? Duration.zero : const Duration(milliseconds:1800),
                  builder: (_, progress, __) => Column(children:[
                    SizedBox(height:148, width:200, child:ClipRRect(
                      borderRadius:BorderRadius.circular(16),
                      child:Stack(fit:StackFit.expand,children:[
                        for(int i=0;i<3;i++) Opacity(
                          opacity:i==0 ? 1.0 : ((progress-(i-1)*.34)/.34).clamp(0.0,1.0).toDouble(),
                          child:Image.asset(RoyalDealCaseCinema.frames[i],fit:BoxFit.cover,
                            excludeFromSemantics:true)),
                      ]))),
                    const SizedBox(height:6),
                    if(progress>=.7) Semantics(liveRegion:true,child:Text(
                      'داخل چمدان شما ${_caseValues[personal]} تیکت بود',
                      textAlign:TextAlign.center,textDirection:TextDirection.rtl,
                      style:const TextStyle(color:_gold,fontSize:17,fontWeight:FontWeight.bold)))
                    else const SizedBox(height:24),
                  ])),
              ] else RcLuxuryEmblem(icon: points == 50000 ? Icons.emoji_events_rounded : Icons.workspace_premium_rounded, size: 78),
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
              if (personal != null) const Text('مبلغ پیشنهاد پذیرفته‌شده (RC)',
                textDirection:TextDirection.rtl,style:TextStyle(color:Colors.white70)),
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
    _stopDecisionClock();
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
                  width: double.infinity,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: _gold, width: 1.4),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: AspectRatio(aspectRatio: 16 / 9,
                      child: Image.asset(
                        'assets/image/royal_deal_banker_wide.webp',
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                        filterQuality: FilterQuality.high,
                      ),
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
                Text('$remaining چمدان باقی مانده',textDirection:TextDirection.rtl,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white70,fontSize:12)),
                const SizedBox(height: 8),
                _decisionClock(offer: true, fontSize: 15),
                const SizedBox(height: 15),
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
    if (!_bankerCalling && index != null) {
      final revealed = _opened.contains(index);
      return Positioned.fill(
        child: RoyalDealCaseCinema(
          key: ValueKey('case-cinema:$index'),
          caseNumber: index + 1,
          value: revealed ? _caseValues[index] : null,
          favorable: revealed ? _favorableReveal : null,
          reduceMotion: _reduceMotion,
        ),
      );
    }
    return Positioned.fill(child:Semantics(liveRegion:true,
      label: 'تماس بانکدار',
      child:AbsorbPointer(child:ColoredBox(color:const Color(0xB9000804),
        child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:320),
          child:Padding(padding:const EdgeInsets.all(20),
            child:TweenAnimationBuilder<double>(
              tween:Tween(begin:0.0,end:1.0),
              duration:Duration(milliseconds:_reduceMotion?0:300),
              curve:Curves.easeOutCubic,
              builder:(_,p,child)=>Opacity(opacity:p,child:Transform.scale(scale:.96+.04*p,child:child)),
              child:CustomPaint(foregroundPainter:const RcJewelledFrame(),
                child:Container(padding:const EdgeInsets.all(22),decoration:RcStyle.panel(radius:25),
                  child:Column(mainAxisSize:MainAxisSize.min,children:[
                    const Text('INCOMING CALL',style:TextStyle(color:_gold,letterSpacing:2,fontWeight:FontWeight.w800)),
                    const SizedBox(height:12),
                    ClipRRect(borderRadius:BorderRadius.circular(14),
                      child:SizedBox(height:124,width:220,
                        child:Image.asset('assets/image/royal_deal_banker_wide.webp',fit:BoxFit.cover))),
                    const SizedBox(height:12),
                    const FittedBox(child:Text('ROYAL BANKER',
                      style:TextStyle(color:_goldBright,fontSize:34,fontWeight:FontWeight.w900))),
                    const Text('پیشنهاد بانکدار در حال نمایش است',
                      textDirection:TextDirection.rtl,textAlign:TextAlign.center,
                      style:TextStyle(color:Colors.white70)),
                  ])),
              ),
            ),
          ),
        )),
      )),
    ));
  }

  // The actual board is now composed of live widgets, not a flat poster.
  Widget _studioBoard() {
    final jackpotAlive = !_opened.any((i) => _caseValues[i] == 50000);
    final instruction = _myCase == null ? 'یک چمدان برای خود انتخاب کنید'
      : 'مرحله $round · $_remainingToOpen چمدان دیگر باز کنید';
    return SafeArea(child:LayoutBuilder(builder:(context, bounds){
      final wide = bounds.maxWidth > bounds.maxHeight;
      return Center(child:FittedBox(fit:BoxFit.contain,child:SizedBox(
        width:wide?760:410,height:wide?570:720,
        child:Stack(fit:StackFit.expand,children:[
          const CustomPaint(painter:_StudioLightPainter()),
          Padding(padding:const EdgeInsets.fromLTRB(13,8,13,9),
            child:Column(children:[
              Row(children:[
                IconButton(onPressed:()=>Navigator.of(context).pop(),
                  icon:const Icon(Icons.arrow_back_ios_new,color:_gold)),
                const Expanded(child:Column(children:[
                  Text('ROYAL DEAL',style:TextStyle(color:_goldBright,fontFamily:'serif',fontSize:30,fontWeight:FontWeight.w900,letterSpacing:2)),
                  Text('CINEMATIC STUDIO',style:TextStyle(color:_gold,fontSize:10,letterSpacing:3)),
                ])),
                IconButton(onPressed:_studioInfo,tooltip:'راهنما و تغییر نمای بازی',icon:const Icon(Icons.info_outline,color:_gold)),
                IconButton(onPressed:_toggleSound,icon:Icon(soundOn?Icons.volume_up:Icons.volume_off,color:_gold)),
              ]),
              const SizedBox(height:8),
              Expanded(flex:wide?3:4,child:Row(children:[
                Expanded(flex:5,child:CustomPaint(foregroundPainter:const RcJewelledFrame(),
                  child:Container(decoration:RcStyle.panel(radius:17),
                    padding:const EdgeInsets.all(10),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
                      const Icon(Icons.emoji_events_outlined,color:_gold,size:29),
                      const Text('ROYAL JACKPOT',style:TextStyle(color:_gold,fontSize:13,letterSpacing:1.5,fontWeight:FontWeight.bold)),
                      FittedBox(child:Text('50,000',style:TextStyle(color:jackpotAlive?_goldBright:Colors.white38,
                        fontSize:47,fontFamily:'serif',fontWeight:FontWeight.w900,
                        decoration:jackpotAlive?TextDecoration.none:TextDecoration.lineThrough))),
                      Text(jackpotAlive?'در بازی باقی مانده':'از بازی حذف شده',textDirection:TextDirection.rtl,
                        style:const TextStyle(color:Colors.white70,fontSize:12)),
                    ])))),
                const SizedBox(width:8),
                Expanded(flex:3,child:ClipRRect(borderRadius:BorderRadius.circular(15),
                  child:Stack(fit:StackFit.expand,children:[
                    Image.asset('assets/image/royal_deal_banker_wide.webp',fit:BoxFit.cover,alignment:const Alignment(-.35,0)),
                    const DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(
                      begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Color(0xE6000805)],stops:[.45,1]))),
                    const Align(alignment:Alignment.bottomCenter,child:Padding(padding:EdgeInsets.all(7),
                      child:Text('THE BANKER',style:TextStyle(color:_goldBright,fontWeight:FontWeight.bold,fontSize:11,letterSpacing:1)))),
                  ]))),
              ])),
              const SizedBox(height:8),
              Container(width:double.infinity,padding:const EdgeInsets.symmetric(vertical:8,horizontal:10),
                decoration:RcStyle.panel(radius:14),
                child:Column(children:[
                  Text(instruction,textDirection:TextDirection.rtl,textAlign:TextAlign.center,
                    style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:14)),
                  const SizedBox(height:3),
                  Text(_myCase==null?'20 CASES  ·  ROYAL DEAL':'MY CASE ${_myCase!+1}  ·  ${20-_opened.length} REMAINING',
                    style:const TextStyle(color:_gold,fontSize:10,letterSpacing:1.2)),
                  if (_choosingCase) ...[const SizedBox(height: 4), _decisionClock(offer: false, fontSize: 10)],
                ])),
              const SizedBox(height:8),
              Expanded(flex:wide?6:9,child:Column(children:[
                for(int row=0;row<4;row++)
                  Expanded(child:Padding(padding:const EdgeInsets.only(bottom:5),child:Row(children:[
                    for(int col=0;col<5;col++)...[
                      if(col>0)const SizedBox(width:5),
                      Expanded(child:_StudioBriefcase(
                        index:row*5+col,
                        opened:_opened.contains(row*5+col),
                        selected:_myCase==row*5+col,
                        value:_opened.contains(row*5+col)?_caseValues[row*5+col]:null,
                        onTap:()=>_pick(row*5+col),
                      )),
                    ],
                  ]))),
              ])),
              const SizedBox(height:3),
              Text('تیکت سرگرمی · بدون جایزه واقعی',textDirection:TextDirection.rtl,
                textAlign:TextAlign.center,style:const TextStyle(color:Colors.white70,fontSize:10)),
            ])),
        ]),
      )));
    }));
  }


  String _formatTickets(int value)=>value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),(_)=>',');

  Future<void> _openStudioPage(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>page));
    if(mounted)await _loadBalance();
  }
  void _studioInfo()=>showDialog<void>(context:context,builder:(ctx)=>AlertDialog(
    backgroundColor:RcStyle.dark,
    title:const Text('ROYAL DEAL',style:TextStyle(color:RcStyle.gold)),
    content:const Text('ورود اول رایگان و ورودهای بعدی ۲ تیکت RC است. از ۲۰ چمدان، یکی را برای خود انتخاب کنید. سپس در هر مرحله ۵، ۴، ۳، ۲ و بعد یک چمدان باز کنید. بزرگ‌ترین امتیاز ۵۰٬۰۰۰ تیکت سرگرمی است. برای هر انتخاب چمدان ۳۰ ثانیه فرصت دارید؛ پس از پایان زمان چمدان به‌طور تصادفی انتخاب می‌شود. برای تصمیم درباره پیشنهاد بانکدار ۲۰ ثانیه فرصت دارید؛ اگر زمان تمام شود پیشنهاد خودکار قبول می‌شود. تیکت‌های این بازی صرفاً سرگرمی هستند و ارزش نقدی یا امکان دریافت جایزه واقعی ندارند.',
      textDirection:TextDirection.rtl,style:TextStyle(color:Colors.white,height:1.6)),
    actions:[
      TextButton(onPressed:(){Navigator.pop(ctx);setState(()=>_liveStudio=!_liveStudio);},
        child:Text(_liveStudio?'نمای اصلی تأییدشده':'استودیو زنده سه‌بعدی')),
      TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('بستن')),
    ],
  ));
  void _roundHistory()=>showDialog<void>(context:context,builder:(ctx)=>AlertDialog(
    backgroundColor:RcStyle.dark,
    title:const Text('سابقه این دور',textDirection:TextDirection.rtl,style:TextStyle(color:RcStyle.gold)),
    content:SizedBox(width:280,child:_opened.isEmpty
      ?const Text('هنوز چمدانی باز نشده است.',textDirection:TextDirection.rtl)
      :ListView(shrinkWrap:true,children:[
        for(final index in _opened)ListTile(
          title:Text('چمدان ${index+1}',textDirection:TextDirection.rtl),
          trailing:Text(_formatTickets(_caseValues[index]),style:const TextStyle(color:RcStyle.gold)),
        ),
      ])),
    actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('بستن'))],
  ));

  Widget _artHit(Rect r,String label,VoidCallback onTap,{Widget? child})=>Positioned.fromRect(
    rect:r,child:Semantics(button:true,label:label,
      child:Material(color:Colors.transparent,
        child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(20),
          splashColor:_gold.withOpacity(.16),child:child??const SizedBox.expand()))));

  Widget _approvedCase(int index,Rect r){
    final selected=_myCase==index,opened=_opened.contains(index);
    return Positioned.fromRect(rect:r,child:Semantics(
      button:!selected&&!opened,label:opened?'Case ${index+1}, eliminated ${_caseValues[index]}':selected?'My case ${index+1}':'Case ${index+1}',
      child:Material(color:Colors.transparent,child:InkWell(
        onTap:selected||opened||ended||_caseSelectionShowing||_revealingCase!=null||_bankerCalling||bankerOffer!=null?null:()=>_pick(index),
        borderRadius:BorderRadius.circular(13),
        child:AnimatedContainer(duration:Duration(milliseconds:_reduceMotion?0:200),
          decoration:BoxDecoration(
            borderRadius:BorderRadius.circular(13),
            border:Border.all(color:selected?_goldBright:opened?const Color(0x66D2B56D):Colors.transparent,width:selected?4:opened?1.5:0),
            color:opened?const Color(0xE9091B13):Colors.transparent,
            boxShadow:selected?const [BoxShadow(color:Color(0xAAFFD56C),blurRadius:19,spreadRadius:2)]:const [],
          ),
          child:opened?Column(mainAxisAlignment:MainAxisAlignment.center,children:[
            const Text('OUT',style:TextStyle(color:Colors.white70,fontSize:15,letterSpacing:2)),
            FittedBox(child:Text(_formatTickets(_caseValues[index]),
              style:const TextStyle(color:_goldBright,fontSize:29,fontWeight:FontWeight.w900))),
          ]):selected?const Align(alignment:Alignment.bottomCenter,child:DecoratedBox(
            decoration:BoxDecoration(color:Color(0xFF174E36),borderRadius:BorderRadius.all(Radius.circular(7))),
            child:Padding(padding:EdgeInsets.symmetric(horizontal:8,vertical:2),child:Text('MY CASE',style:TextStyle(color:_goldBright,fontSize:14,fontWeight:FontWeight.w900))))):null,
        ),
      )),
    ));
  }

  /// Pixel-aligned interactive layer on the exact artwork approved by the owner.
  Widget _approvedStudio(){
    const art='assets/image/royal_deal_rv_stage.webp';
    final jackpotAlive=!_opened.any((i)=>_caseValues[i]==50000);
    const xs = [
      [154,315,470,628,787], [116,291,466,644,823],
      [104,291,469,643,827], [100,283,470,656,839],
    ];
    const ys = [385,535,710,917];
    final cases = [
      for (int row=0; row<4; row++)
        for (final x in xs[row])
          Rect.fromCenter(center:Offset(x.toDouble(),ys[row].toDouble()),
            width:row==0?130:148,height:row==0?98:110),
    ];
    Widget panel(Widget child) => DecoratedBox(
      decoration:BoxDecoration(
        borderRadius:BorderRadius.circular(35),
        border:Border.all(color:_gold,width:2),
        gradient:const LinearGradient(colors:[Color(0xFF103A2B),Color(0xFF03150F)])),
      child:Center(child:child));
    Widget action(double x,double y,double width,IconData icon,String name,
        VoidCallback tap,{bool compact=false}) =>
      _artHit(Rect.fromLTWH(x,y,width,96),name,tap,child:panel(
        Row(mainAxisAlignment:MainAxisAlignment.center,children:[
          Icon(icon,color:_goldBright,size:compact?45:37),
          if(!compact)...[
            const SizedBox(width:10),
            Flexible(child:FittedBox(fit:BoxFit.scaleDown,
              child:Text(name,textDirection:TextDirection.rtl,
                style:const TextStyle(color:_goldBright,fontSize:26,fontWeight:FontWeight.bold)))),
          ],
        ])));
    return RcArtworkViewport(artWidth:940,artHeight:1672,fitScreen:true,backdropAsset:art,
      child:Stack(fit:StackFit.expand,children:[
        Image.asset(art,fit:BoxFit.fill,filterQuality:FilterQuality.high,isAntiAlias:true),
        Positioned.fromRect(rect:RoyalDealHostMotion.region,
          child:RoyalDealLiveHost(asset:art,active:_choosingCase)),
        for(int i=0;i<cases.length;i++)_approvedCase(i,cases[i]),
        action(18,30,96,Icons.arrow_back,'Back',()=>Navigator.of(context).pop(),compact:true),
        action(128,30,96,Icons.home_outlined,'Home',
          ()=>Navigator.of(context).popUntil((route)=>route.isFirst),compact:true),
        action(25,1060,265,Icons.card_giftcard,'جدول جوایز',
          ()=>_openStudioPage(const RoyalRewardsPage())),
        action(25,1174,265,Icons.leaderboard_outlined,'برندگان برتر',
          ()=>_openStudioPage(const RoyalLeaderboardPage())),
        action(25,1288,265,Icons.history,'سابقه این دور',_roundHistory),
        action(662,1060,250,Icons.confirmation_number_outlined,
          _entertainmentBalance==null?'—':_formatTickets(_entertainmentBalance!),_studioInfo),
        action(662,1174,250,Icons.info_outline,'راهنما',_studioInfo),
        action(662,1288,250,soundOn?Icons.volume_up:Icons.volume_off,
          soundOn?'قطع صدا':'پخش صدا',_toggleSound),
        if(!jackpotAlive) Positioned(right:8,top:52,width:218,height:76,
          child:panel(const Text('حذف شد',style:TextStyle(color:_gold,fontSize:30)))),
        Positioned(left:244,top:1478,width:452,height:96,
          child:panel(Padding(padding:const EdgeInsets.symmetric(horizontal:22),
            child:_choosingCase?_decisionClock(offer:false,fontSize:33):
              const Icon(Icons.hourglass_top,color:_gold,size:40)))),
        if(_myCase!=null) Positioned(left:70,right:70,top:1580,height:82,
          child:panel(FittedBox(fit:BoxFit.scaleDown,child:Text(
            'چمدان شما: ${_myCase!+1}  ·  مرحله $round  ·  $_remainingToOpen چمدان دیگر',
            textDirection:TextDirection.rtl,
            style:const TextStyle(color:_goldBright,fontSize:32,fontWeight:FontWeight.bold))))),
      ]));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_liveStudio) _studioBoard() else _approvedStudio(),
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



class _StudioBriefcase extends StatelessWidget {
  final int index;
  final bool opened, selected;
  final int? value;
  final VoidCallback? onTap;
  const _StudioBriefcase({required this.index,required this.opened,required this.selected,required this.value,required this.onTap});
  @override
  Widget build(BuildContext context)=>Semantics(button:onTap!=null,
    label:opened?'Case ${index+1}, eliminated $value':'Case ${index+1}${selected?', selected':''}',
    child:GestureDetector(onTap:opened||selected?null:onTap,
      child:LayoutBuilder(builder:(_,box)=>Center(child:AspectRatio(aspectRatio:1.25,child:CustomPaint(
        painter:_MetalCasePainter(opened:opened,selected:selected),
        child:Padding(padding:const EdgeInsets.fromLTRB(8,15,8,5),
          child:Center(child:FittedBox(fit:BoxFit.scaleDown,child:Column(mainAxisSize:MainAxisSize.min,children:[
            Text(opened?'$value':'${index+1}',style:TextStyle(color:opened?Colors.white70:const Color(0xFFFFE6A0),
              fontFamily:'serif',fontSize:opened?19:29,fontWeight:FontWeight.w900,
              shadows:const [Shadow(color:Colors.black,blurRadius:3,offset:Offset(1,2))])),
            if(selected||opened)Text(selected?'MY CASE':'OUT',style:const TextStyle(color:Colors.white70,fontSize:8,letterSpacing:1)),
          ]))))),
      )))));
}

class _MetalCasePainter extends CustomPainter {
  final bool opened,selected;
  const _MetalCasePainter({required this.opened,required this.selected});
  @override
  void paint(Canvas canvas,Size size){
    final w=size.width,h=size.height;
    final body=RRect.fromRectAndRadius(Rect.fromLTWH(w*.035,h*.22,w*.93,h*.72),Radius.circular(w*.085));
    final metal=selected?const [Color(0xFFFFE9A3),Color(0xFFAB6C21),Color(0xFFFFEEC0),Color(0xFF604013)]
      :const [Color(0xFFE9D9B3),Color(0xFF776E60),Color(0xFFF2E5CA),Color(0xFF4A443A)];
    final shadow=Paint()..color=const Color(0xC0000000)..maskFilter=const MaskFilter.blur(BlurStyle.normal,4);
    canvas.drawOval(Rect.fromLTWH(w*.03,h*.83,w*.94,h*.16),shadow);
    final handle=RRect.fromRectAndRadius(Rect.fromLTWH(w*.34,h*.075,w*.32,h*.25),Radius.circular(w*.06));
    canvas.drawRRect(handle,Paint()..color=const Color(0xFF30271B)..style=PaintingStyle.stroke..strokeWidth=w*.055);
    canvas.drawRRect(handle,Paint()..color=const Color(0xFFE1C38B)..style=PaintingStyle.stroke..strokeWidth=w*.022);
    canvas.drawRRect(body,Paint()..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:metal).createShader(body.outerRect));
    canvas.save();canvas.clipRRect(body);
    final grain=Paint()..color=const Color(0x25564A35)..strokeWidth=.5;
    for(double x=-h;x<w;x+=3){canvas.drawLine(Offset(x,h),Offset(x+h,0),grain);}
    canvas.restore();
    canvas.drawRRect(body,Paint()..color=const Color(0xFF523E25)..style=PaintingStyle.stroke..strokeWidth=1.6);
    canvas.drawRRect(body.deflate(2),Paint()..color=const Color(0xFFFCE6AC)..style=PaintingStyle.stroke..strokeWidth=.8);
    final plaque=RRect.fromRectAndRadius(Rect.fromLTWH(w*.21,h*.36,w*.58,h*.47),Radius.circular(w*.055));
    canvas.drawRRect(plaque,Paint()..shader=const LinearGradient(colors:[Color(0xFF122C21),Color(0xFF040806)]).createShader(plaque.outerRect));
    canvas.drawRRect(plaque,Paint()..color=(selected?const Color(0xFFFFD86D):const Color(0xFFB89B66))..style=PaintingStyle.stroke..strokeWidth=1);
    for(final x in [w*.10,w*.82]){
      final latch=RRect.fromRectAndRadius(Rect.fromLTWH(x,h*.25,w*.08,h*.15),const Radius.circular(2));
      canvas.drawRRect(latch,Paint()..color=const Color(0xFFDAC28B));
      canvas.drawRRect(latch,Paint()..color=const Color(0xFF5C4524)..style=PaintingStyle.stroke..strokeWidth=.7);
    }
    if(opened)canvas.drawRRect(body,Paint()..color=const Color(0xA9000906));
    if(selected)canvas.drawRRect(body,Paint()..color=const Color(0xFFFFD56D)..style=PaintingStyle.stroke..strokeWidth=2.2);
  }
  @override
  bool shouldRepaint(covariant _MetalCasePainter old)=>old.opened!=opened||old.selected!=selected;
}

class _StudioLightPainter extends CustomPainter {
  const _StudioLightPainter();
  @override
  void paint(Canvas canvas,Size size){
    final rect=Offset.zero&size;
    canvas.drawRect(rect,Paint()..shader=const RadialGradient(center:Alignment(0,-.30),radius:1.05,
      colors:[Color(0xFF1E5340),Color(0xFF071B13),Color(0xFF020604)]).createShader(rect));
    final w=size.width,h=size.height;
    for(final x in [w*.09,w*.91]){
      final beam=Path()..moveTo(x,0)..lineTo(w*.50-65,h*.57)..lineTo(w*.50+65,h*.57)..close();
      canvas.drawPath(beam,Paint()..shader=LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
        colors:const [Color(0x55FFDE9B),Color(0x00FFDE9B)]).createShader(rect));
    }
    final floor=Rect.fromLTWH(0,h*.50,w,h*.50);
    canvas.drawRect(floor,Paint()..shader=const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
      colors:[Color(0xFF061B13),Color(0xFF010503)]).createShader(floor));
    for(int i=0;i<5;i++){
      final y=h*(.55+i*.085);
      canvas.drawLine(Offset(12,y),Offset(w-12,y),Paint()..color=const Color(0x55896E37)..strokeWidth=1);
    }
  }
  @override
  bool shouldRepaint(covariant _StudioLightPainter old)=>false;
}
