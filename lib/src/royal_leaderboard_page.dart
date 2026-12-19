import 'package:flutter/material.dart';
import 'royal_club_style.dart';

import 'royal_score_store.dart';

/// Top-ten prototype for players on this device. Do not describe this as an
/// online ranking until a secured, verified leaderboard API is connected.
class RoyalLeaderboardPage extends StatefulWidget {
  const RoyalLeaderboardPage({super.key});

  @override
  State<RoyalLeaderboardPage> createState() => _RoyalLeaderboardPageState();
}

class _RoyalLeaderboardPageState extends State<RoyalLeaderboardPage> {
  static const Color gold = Color(0xFFE8C36A);
  static const Color dark = Color(0xFF020D08);
  RoyalScoreGame? _selected;
  late Stream<List<RoyalPlayerScore>> _stream;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    _stream = RoyalScoreStore.liveTopTen(game: _selected);
  }

  void _filter(RoyalScoreGame? game) {
    setState(() {
      _selected = game;
      _refresh();
    });
  }

  Future<void> _register() async {
    final current = await RoyalScoreStore.displayName();
    if (!mounted) return;
    final controller = TextEditingController(text: current ?? '');
    final form = GlobalKey<FormState>();
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          backgroundColor: const Color(0xFF08291D),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(23),
              side: const BorderSide(color: gold)),
          title: const Text('نام نمایشی',
              textAlign: TextAlign.center,
              style: TextStyle(color: gold, fontWeight: FontWeight.w800)),
          content: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('این نام در جدول امتیازات نمایش داده می‌شود. شماره موبایل نمایش داده نمی‌شود.',
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 15),
                TextFormField(
                  controller: controller,
                  maxLength: 30,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'نام یا لقب بازیکن',
                    labelStyle: const TextStyle(color: Colors.white70),
                    errorText: error,
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: gold)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: gold, width: 2)),
                  ),
                  validator: (value) => (value?.trim().length ?? 0) < 2
                      ? 'حداقل ۲ کاراکتر وارد کنید.' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('انصراف', style: TextStyle(color: gold)),
            ),
            FilledButton(
              onPressed: () async {
                if (form.currentState?.validate() != true) return;
                try {
                  await RoyalScoreStore.saveDisplayName(controller.text);
                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext, true);
                  }
                } on FormatException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF17583D),
                  foregroundColor: Colors.white),
              child: const Text('ثبت نام نمایشی'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (saved == true && mounted) setState(_refresh);
  }

  @override
  Widget build(BuildContext context) {
    return RcScaffold(
      appBar: AppBar(
        backgroundColor: dark,
        title: const Text('ROYAL TOP 10'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'به‌روزرسانی',
            onPressed: () => setState(_refresh),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(13, 8, 13, 28),
              children: [
                const _ChampionsHero(),
                const SizedBox(height: 10),
                _accountBar(),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _chip(null, 'همه بازی‌ها'),
                    _chip(RoyalScoreGame.deal, 'DEAL'),
                    _chip(RoyalScoreGame.crown, 'CROWN'),
                    _chip(RoyalScoreGame.difference, 'DIFFERENCE'),
                  ],
                ),
                const SizedBox(height: 15),
                StreamBuilder<List<RoyalPlayerScore>>(
                  stream: _stream,
                  builder: (context, snap) {
                    if (snap.hasError) {
                      return _message(
                        Icons.cloud_off_rounded,
                        'دریافت رتبه‌بندی ممکن نیست',
                        'برای تلاش دوباره، دکمه به‌روزرسانی را بزنید.',
                      );
                    }
                    if (snap.connectionState == ConnectionState.waiting ||
                        !snap.hasData) {
                      return const Padding(
                        padding: EdgeInsets.all(28),
                        child: Center(child: CircularProgressIndicator(color: gold)),
                      );
                    }
                    final players = snap.data!;
                    return Column(
                      children: [
                        _RoyalPodium(players: players, game: _selected),
                        const SizedBox(height: 16),
                        if (players.isEmpty)
                          _message(Icons.workspace_premium_outlined,
                            'هنوز امتیازی ثبت نشده است',
                            'با ثبت نام نمایشی و بازی، جایگاه خود را به دست آورید.')
                        else ...[
                          if (players.length > 3) ...[
                            const Row(
                              children: [
                                Expanded(child: Divider(color: Color(0x687D6234))),
                                Padding(padding: EdgeInsets.symmetric(horizontal: 13),
                                  child: Text('رتبه‌های بعدی',
                                    textDirection: TextDirection.rtl,
                                    style: TextStyle(color: gold, fontWeight: FontWeight.w700))),
                                Expanded(child: Divider(color: Color(0x687D6234))),
                              ],
                            ),
                            const SizedBox(height: 8),
                            for (var index = 3; index < players.length; index++)
                              _RankRow(player: players[index], rank: index + 1,
                                points: players[index].pointsFor(_selected)),
                          ],
                        ],
                      ],
                    );
                  },
                ),
                if (!RoyalScoreStore.backendReady) ...[
                  const SizedBox(height: 14),
                  const Text('رتبه‌بندی این نسخه آزمایشی محدود به همین دستگاه است.',
                    textDirection: TextDirection.rtl, textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, fontSize: 11, height: 1.5)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _accountBar() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      gradient: const LinearGradient(colors: [Color(0xFF123C2A), Color(0xFF071A12)]),
      border: Border.all(color: gold.withOpacity(.35)),
    ),
    child: Row(children: [
      const Icon(Icons.circle, size: 7,
        color: RoyalScoreStore.backendReady ? Color(0xFF7BE8A7) : Color(0xFFB7A58B)),
      const SizedBox(width: 6),
      const Expanded(flex: 2, child: Text(
        RoyalScoreStore.backendReady ? 'آنلاین' : 'امتیازات دستگاه',
        textDirection: TextDirection.rtl, maxLines: 2,
        style: TextStyle(color: Color(0xFFD8CCB4), fontSize: 11),
      )),
      Expanded(flex: 3, child: TextButton.icon(
        onPressed: _register,
        icon: const Icon(Icons.edit_outlined, size: 16),
        label: const FittedBox(fit: BoxFit.scaleDown, child: Text('ثبت یا ویرایش نام نمایشی',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
        style: TextButton.styleFrom(foregroundColor: gold,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8)),
      )),
    ]),
  );

  Widget _message(IconData icon, String title, String subtitle) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 19, horizontal: 15),
    decoration: RcStyle.panel(radius: 18),
    child: Column(children: [
      Icon(icon, size: 28, color: gold),
      const SizedBox(height: 7),
      Text(title, textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xFFFFF1D4), fontSize: 15,
          fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text(subtitle, textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.5)),
    ]),
  );

  Widget _chip(RoyalScoreGame? game, String title) {
    final selected = game == _selected;
    return ChoiceChip(
      key: ValueKey('leaderboard-filter:${game?.name ?? 'all'}'),
      label: Text(title),
      selected: selected,
      onSelected: (_) => _filter(game),
      showCheckmark: false,
      selectedColor: const Color(0xFFEAC875),
      backgroundColor: const Color(0xFF09241A),
      side: BorderSide(color: gold.withOpacity(selected ? 1 : .45)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelPadding: const EdgeInsets.symmetric(horizontal: 1),
      labelStyle: TextStyle(color: selected ? dark : gold,
        fontSize: 11, fontWeight: FontWeight.w800),
    );
  }
}

class _ChampionsHero extends StatelessWidget {
  const _ChampionsHero();
  static const asset = 'assets/image/royal_leaderboard_champions.webp';
  @override
  Widget build(BuildContext context) {
    final disableAnimation = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: disableAnimation ? 1.0 : .65, end: 1.0),
      duration: disableAnimation ? Duration.zero : const Duration(milliseconds: 850),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: CustomPaint(
        foregroundPainter: const RcJewelledFrame(),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: AspectRatio(
            aspectRatio: 1.65,
            child: Stack(fit: StackFit.expand, children: [
              Image.asset(asset, fit: BoxFit.cover, alignment: Alignment.topCenter,
                filterQuality: FilterQuality.high, excludeFromSemantics: true,
                errorBuilder: (_, __, ___) => const DecoratedBox(
                  decoration: BoxDecoration(gradient: RcStyle.cardGradient),
                  child: Align(alignment: Alignment(0, -.55),
                    child: Icon(Icons.emoji_events_rounded,
                      color: RcStyle.gold, size: 75)),
                )),
              const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0x16020D08), Color(0xF2020D08)],
                stops: [0, .35, 1],
              ))),
              const Positioned(left: 14, right: 14, bottom: 12,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  FittedBox(fit: BoxFit.scaleDown,
                    child: Text('ROYAL LEADERBOARD',
                      style: TextStyle(color: Color(0xFFFFDF94), fontFamily: 'serif',
                        fontSize: 24, letterSpacing: 2, fontWeight: FontWeight.w900,
                        shadows: [Shadow(color: Colors.black, blurRadius: 12)]))),
                  SizedBox(height: 4),
                  Text('ده بازیکن برتر رویال کلاب',
                    textDirection: TextDirection.rtl, textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFFFF0D8), fontSize: 13,
                      fontWeight: FontWeight.w600)),
                ])),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Occupied slots always come from the selected score stream, never mock data.
class _RoyalPodium extends StatelessWidget {
  const _RoyalPodium({required this.players, required this.game});
  final List<RoyalPlayerScore> players;
  final RoyalScoreGame? game;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      for (final rank in [2, 1, 3]) ...[
        if (rank != 2) const SizedBox(width: 7),
        Expanded(child: _PodiumSlot(
          key: ValueKey('leaderboard-rank:$rank'),
          rank: rank,
          player: players.length >= rank ? players[rank - 1] : null,
          points: players.length >= rank ? players[rank - 1].pointsFor(game) : null,
        )),
      ]
    ],
  );
}

class _PodiumSlot extends StatelessWidget {
  const _PodiumSlot({super.key, required this.rank, required this.player, required this.points});
  final int rank;
  final RoyalPlayerScore? player;
  final int? points;

  @override
  Widget build(BuildContext context) {
    final medal = switch (rank) {
      1 => const Color(0xFFFFDB7A),
      2 => const Color(0xFFD8E1E9),
      _ => const Color(0xFFD7A36A),
    };
    final isFirst = rank == 1;
    return Container(
      padding: EdgeInsets.fromLTRB(5, isFirst ? 12 : 9, 5, 9),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(17)),
        border: Border.all(color: medal.withOpacity(player != null || isFirst ? 1 : .55),
          width: isFirst ? 1.6 : 1),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [medal.withOpacity(.24), const Color(0xFF153D2C),
            const Color(0xFF061911)], stops: const [0, .40, 1]),
        boxShadow: [BoxShadow(color: medal.withOpacity(isFirst ? .20 : .07),
          blurRadius: isFirst ? 13 : 7, spreadRadius: 1)],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (isFirst) ...[
          Icon(Icons.workspace_premium_rounded, color: medal, size: 20),
          const SizedBox(height: 3),
        ],
        Container(
          width: isFirst ? 48 : 40,
          height: isFirst ? 48 : 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [medal.withOpacity(.38),
              const Color(0xFF08251A)]),
            border: Border.all(color: medal, width: 1.2)),
          alignment: Alignment.center,
          child: Icon(player == null ? Icons.emoji_events_outlined : Icons.person_rounded,
            color: medal, size: isFirst ? 25 : 21),
        ),
        const SizedBox(height: 6),
        Text('#$rank', style: TextStyle(color: medal, fontFamily: 'serif',
          fontSize: isFirst ? 20 : 17, fontWeight: FontWeight.w900)),
        const SizedBox(height: 3),
        Text(player?.name ?? 'بدون امتیاز',
          maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: TextStyle(fontSize: 12, color: player == null
            ? Colors.white60 : const Color(0xFFFFF2DB), fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        FittedBox(fit: BoxFit.scaleDown, child: Text(
          points == null ? '—' : _formattedPoints(points!),
          style: TextStyle(color: medal, fontSize: isFirst ? 20 : 16,
            fontWeight: FontWeight.w900))),
        const Text('POINTS', style: TextStyle(color: Colors.white54,
          letterSpacing: 1.4, fontSize: 8)),
      ]),
    );
  }
}

String _formattedPoints(int value) => value.toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

class _RankRow extends StatelessWidget {
  const _RankRow({required this.player, required this.rank, required this.points});
  final RoyalPlayerScore player;
  final int rank;
  final int points;

  @override
  Widget build(BuildContext context) {
    const gold = RcStyle.gold;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [
          Color(0xFF123B2A), Color(0xFF071C13), Color(0xFF0B2B20)]),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: gold.withOpacity(.30)),
      ),
      child: Row(children: [
        SizedBox(width: 32, child: Text('#$rank',
          textAlign: TextAlign.center,
          style: const TextStyle(color: gold, fontFamily: 'serif',
            fontSize: 16, fontWeight: FontWeight.w800))),
        const SizedBox(width: 8),
        const Icon(Icons.account_circle_outlined, color: gold, size: 26),
        const SizedBox(width: 8),
        Expanded(child: Text(player.name, textDirection: TextDirection.rtl,
          overflow: TextOverflow.ellipsis, maxLines: 1,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
        const SizedBox(width: 8),
        Text(_formattedPoints(points), style: const TextStyle(color: gold,
          fontSize: 15, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}
