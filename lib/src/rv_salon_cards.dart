import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'imperial_black_diamond_page.dart';
import 'rv_reservation_tariffs.dart';

const _stories = 'https://royal-village-ame-du-poete.dokhtaran1.chatgpt.site';
const _gold = Color(0xFFF2D48C);
const _ink = Color(0xFF021710);

class _Salon {
  const _Salon(this.name, this.title, this.photo, {this.story});

  final String name;
  final String title;
  final String photo;
  final String? story;
}

const _salons = [
  _Salon('Salon Doré', 'Doré', 'rv_real_dore.jpg',
      story: '$_stories/stories/dore/'),
  _Salon('Salon Jardin', 'Jardin', 'rv_real_jardin.jpg',
      story: '$_stories/stories/jardin/'),
  _Salon('Salon Âme du Poète', 'Âme du Poète', 'rv_real_poete.jpg', story: '$_stories/'),
  _Salon(imperialSalonName, 'RV Imperial Classique', 'rv_real_imperial.jpg'),
];

/// An individual salon booking keeps its fixed room. The general form can
/// browse a story without changing which room is sent with the request.
class RvSalonCards extends StatelessWidget {
  const RvSalonCards({
    super.key,
    required this.selected,
    this.onSelected,
    this.launcher,
  });

  final String selected;
  final ValueChanged<String>? onSelected;
  final Future<bool> Function(Uri)? launcher;

  Future<void> _open(BuildContext context, _Salon salon) async {
    if (salon.name == imperialSalonName) {
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => const ImperialBlackDiamondPage(),
      ));
      return;
    }
    final uri = Uri.parse(salon.story!);
    final open = launcher;
    try {
      final success = open != null
          ? await open(uri)
          : await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      if (success) return;
    } catch (_) {
      // Some Android devices have no Custom Tabs provider.
    }
    if (!context.mounted) return;
    if (open == null) {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      } catch (_) {
        // Keep the reservation usable even if no browser is installed.
      }
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('داستان سالن باز نشد. دوباره تلاش کنید.',
          textDirection: TextDirection.rtl),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final rooms = onSelected == null
        ? _salons.where((room) => room.name == selected).toList()
        : _salons;
    if (rooms.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(children: [
        Row(children: [
          const Expanded(child: Divider(color: Color(0x887D622E))),
          Flexible(flex: 6, child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(rooms.length == 1 ? 'تعرفه رزرو' : 'سالن‌های اختصاصی',
              textAlign: TextAlign.center, textDirection: TextDirection.rtl,
              style: const TextStyle(color: _gold, fontSize: 17,
                  fontWeight: FontWeight.w700)),
          )),
          const Expanded(child: Divider(color: Color(0x887D622E))),
        ]),
        const SizedBox(height: 10),
        LayoutBuilder(builder: (context, box) {
          const gap = 10.0;
          final single = rooms.length == 1 || box.maxWidth < 274 ||
              MediaQuery.textScalerOf(context).scale(14) > 20;
          final width = single ? box.maxWidth : (box.maxWidth - gap) / 2;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            textDirection: TextDirection.ltr,
            children: [
              for (final room in rooms)
                SizedBox(width: width, child: _card(context, room, width)),
            ],
          );
        }),
      ]),
    );
  }

  Widget _card(BuildContext context, _Salon room, double width) {
    final imperial = room.name == imperialSalonName;
    final chosen = selected == room.name;
    final selectable = !imperial && onSelected != null;
    final action = imperial ? 'رزرو اختصاصی' : 'داستان سالن';
    void open() => _open(context, room);
    final base = imperial ? rvImperialHourlyTariff : rvThreeHourTariffs[room.name]!;
    final duration = imperial ? '۱ ساعت' : '۳ ساعت';
    final amount = '${rvPersianNumber(base)} تومان / $duration';
    return Material(
      color: _ink,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: chosen ? _gold : const Color(0xFFAF8844),
            width: chosen ? 2 : 1),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Semantics(
          label: '$action ${room.title}',
          button: true, excludeSemantics: true, onTap: open,
          child: InkWell(
            key: ValueKey('rv:story:${room.name}'),
            onTap: open,
            child: Stack(alignment: Alignment.bottomCenter, children: [
              SizedBox(
                width: double.infinity,
                height: (width * .62).clamp(104.0, 186.0).toDouble(),
                child: Image.asset('assets/image/${room.photo}',
                  fit: BoxFit.cover, cacheWidth: 960,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.photo_outlined, color: _gold)),
              ),
              const Positioned.fill(child: DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0x20021710), _ink],
                  stops: [0, .4, 1],
                )),
              )),
              Positioned(top: 7, right: 7, child: DecoratedBox(
                decoration: BoxDecoration(color: const Color(0xE0021710),
                  borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(imperial ? Icons.lock_outline : Icons.auto_stories_outlined,
                        size: 14, color: _gold),
                    const SizedBox(width: 4),
                    Text(imperial ? 'VVVIP' : 'داستان', style: const TextStyle(
                        color: _gold, fontSize: 12, fontWeight: FontWeight.w600)),
                  ]),
                ),
              )),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                child: FittedBox(fit: BoxFit.scaleDown, child: Text(
                  room.title, textDirection: TextDirection.ltr, maxLines: 1,
                  style: const TextStyle(fontFamily: 'serif', fontSize: 21,
                    fontWeight: FontWeight.w600, fontStyle: FontStyle.italic,
                    color: Color(0xFFFFE6B1), shadows: [
                      Shadow(color: Colors.black, blurRadius: 5),
                    ]),
                )),
              ),
            ]),
          ),
        ),
        InkWell(
          key: ValueKey('rv:price:${room.name}'),
          onTap: imperial ? open : selectable ? () => onSelected!(room.name) : null,
          child: Ink(
            color: chosen ? const Color(0xFF124733) : _ink,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  if (selectable || imperial) ...[
                    Icon(imperial ? Icons.lock_outline : chosen
                        ? Icons.check_circle : Icons.radio_button_unchecked,
                      semanticLabel: imperial ? action : chosen
                          ? 'سالن انتخاب‌شده' : 'انتخاب ${room.title}',
                      size: 17, color: _gold),
                    const SizedBox(width: 5),
                  ],
                  Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(
                    amount, textDirection: TextDirection.rtl, maxLines: 1,
                    style: const TextStyle(color: _gold, fontSize: 15,
                        fontWeight: FontWeight.bold),
                  ))),
                ]),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(7, 0, 7, 7),
          child: OutlinedButton(
            key: ValueKey('rv:history:${room.name}'),
            onPressed: open,
            style: OutlinedButton.styleFrom(
              foregroundColor: _gold,
              side: const BorderSide(color: Color(0xFFAF8844)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size.fromHeight(40),
              padding: const EdgeInsets.symmetric(horizontal: 6),
            ),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(
              imperial ? 'ورود اختصاصی VVVIP' : 'داستان و تاریخچه سالن',
              textDirection: TextDirection.rtl,
              style: const TextStyle(color: _gold, fontWeight: FontWeight.w600))),
          ),
        ),
      ]),
    );
  }
}
