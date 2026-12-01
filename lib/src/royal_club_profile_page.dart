import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'royal_club_membership_page.dart';
import 'royal_club_privileges_page.dart';
import 'royal_score_store.dart';

class RoyalClubProfilePage extends StatefulWidget {
  const RoyalClubProfilePage({super.key});

  @override
  State<RoyalClubProfilePage> createState() => _RoyalClubProfilePageState();
}

class _RoyalClubProfilePageState extends State<RoyalClubProfilePage> {
  static const gold = Color(0xFFE8C36A);

  String name = '';
  String phone = '';
  String displayName = '';
  int tickets = 0;
  int lifetime = 0;
  bool loading = true;
  StreamSubscription<Map<String, int>>? _liveTickets;

  @override
  void initState() {
    super.initState();
    _load();
    RoyalScoreStore.revision.addListener(_load);
    _liveTickets = RoyalScoreStore.liveTicketStats().listen((stats) {
      if (!mounted) return;
      setState(() {
        tickets = stats['balance'] ?? 0;
        lifetime = stats['lifetime'] ?? 0;
        loading = false;
      });
    });
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final currentDisplay = await RoyalScoreStore.displayName();
    final currentTickets = await RoyalScoreStore.ticketBalance();
    final currentLifetime = await RoyalScoreStore.lifetimeTickets();
    if (!mounted) return;
    setState(() {
      name =
          prefs.getString(RoyalClubMembershipPage.fullNameKey)?.trim() ?? '';
      phone = prefs.getString(RoyalClubMembershipPage.phoneKey)?.trim() ?? '';
      displayName = currentDisplay ?? '';
      tickets = currentTickets;
      lifetime = currentLifetime;
      loading = false;
    });
  }

  @override
  void dispose() {
    RoyalScoreStore.revision.removeListener(_load);
    _liveTickets?.cancel();
    super.dispose();
  }

  String get level {
    if (lifetime >= 15000) return 'DIAMOND';
    if (lifetime >= 5000) return 'BLACK';
    if (lifetime >= 1000) return 'GOLD';
    return 'SILVER';
  }

  Future<void> _editDisplayName() async {
    final controller = TextEditingController(text: displayName);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF061C14),
        title: const Text(
          'نام نمایشی بازی‌ها',
          textDirection: TextDirection.rtl,
          style: TextStyle(color: gold),
        ),
        content: TextField(
          controller: controller,
          textDirection: TextDirection.rtl,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'نام نمایشی',
            hintStyle: TextStyle(color: Colors.white38),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: gold),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: gold),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('لغو'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('ذخیره', style: TextStyle(color: gold)),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null) return;
    try {
      await RoyalScoreStore.saveDisplayName(result);
      await _load();
    } on FormatException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  // The exact approved artwork is the presentation layer, not a source
  // of membership or ticket data. Dynamic text is rendered over its slots.
  static const _art = 'assets/image/ROYAL_CLUB_PROFILE_APPROVED.png';
  static const _width = 998.0;
  static const _height = 1576.0;
  static const _statusCrop = 80.0;

  @override
  Widget build(BuildContext context) {
    final member = name.isNotEmpty && phone.isNotEmpty;
    final memberTitle = loading ? '…' : member ? name : 'ROYAL CLUB MEMBER';

    Widget slot(double x, double y, double w, double h, Widget child) =>
      Positioned(left: x, top: y - _statusCrop, width: w, height: h, child: child);

    Widget liveText(String value, {double size = 42, Color color = gold,
        Color background = const Color(0xFF061A11), bool serif = true}) =>
      DecoratedBox(
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(5)),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          child: Center(child: FittedBox(fit: BoxFit.scaleDown,
            child: Text(value, textAlign: TextAlign.center, style: TextStyle(
              color: color, fontSize: size, fontFamily: serif ? 'serif' : null,
              fontWeight: FontWeight.w600))))),
      );

    Widget touch(String keyName, String label, double x, double y, double w,
        double h, VoidCallback action) => slot(x, y, w, h,
      Semantics(button: true, label: label, child: Material(
        color: Colors.transparent, borderRadius: BorderRadius.circular(30),
        child: InkWell(key: Key(keyName), onTap: action,
          borderRadius: BorderRadius.circular(30),
          splashColor: gold.withOpacity(.16), highlightColor: gold.withOpacity(.08)),
      )));

    Widget stat(String label, String value, double centerX) => slot(
      centerX - 160, 784, 320, 52,
      Semantics(label: '$label: $value', child: ExcludeSemantics(
        child: value == '0' && !loading
          ? const SizedBox.expand()
          : liveText(loading ? '…' : value, size: 53, background: const Color(0xFF071B10)))),
    );

    Future<void> editMembership() async {
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const RoyalClubMembershipPage()));
      await _load();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF020C07),
      body: SafeArea(child: Center(child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(width: _width, height: _height - _statusCrop,
          child: ClipRect(child: Stack(children: [
            Positioned(left: 0, top: -_statusCrop, width: _width, height: _height,
              child: Image.asset(_art, fit: BoxFit.fill, filterQuality: FilterQuality.high,
                excludeFromSemantics: true)),
            // Use the real Android status bar rather than the one in the mockup.
            touch('rc:profile-back', 'بازگشت', 12, 93, 120, 115,
              () => Navigator.of(context).maybePop()),
            slot(200, 495, 598, 59, Semantics(label: memberTitle,
              child: ExcludeSemantics(child: loading || member
                ? liveText(memberTitle, size: 47, serif: !member)
                : const SizedBox.expand()))),
            if (member) slot(304, 546, 390, 23,
              liveText(phone, size: 20, color: Colors.white70)),
            slot(406, 573, 186, 39, Semantics(label: level,
              child: ExcludeSemantics(child: level == 'SILVER'
                ? const SizedBox.expand()
                : liveText(level, size: 28,
                    color: level == 'BLACK' ? gold : const Color(0xFF15120D),
                    background: level == 'BLACK' ? const Color(0xFF171917)
                      : level == 'GOLD' ? const Color(0xFFE7C77D) : const Color(0xFFE1EFF0))))),
            stat('تیکت', '$tickets', 266),
            stat('کل تیکت', '$lifetime', 733),
            if (member) slot(282, 965, 520, 55,
              liveText('ویرایش عضویت', size: 35, color: Colors.white, serif: false)),
            if (displayName.isNotEmpty) slot(280, 1104, 524, 55,
              liveText('نام نمایشی: $displayName', size: 33, color: Colors.white, serif: false)),
            touch('rc:profile-membership', member ? 'ویرایش عضویت' : 'فعال‌سازی عضویت',
              35, 930, 928, 120, editMembership),
            touch('rc:profile-display-name', displayName.isEmpty ? 'ثبت نام نمایشی بازی‌ها' : 'نام نمایشی: $displayName',
              35, 1068, 928, 120, _editDisplayName),
            touch('rc:profile-privileges', 'امتیازات و مزایا',
              35, 1205, 928, 120, () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RoyalClubPrivilegesPage()))),
          ])),
        ),
      ))),
    );
  }
}
