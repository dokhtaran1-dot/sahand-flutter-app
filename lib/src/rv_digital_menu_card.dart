import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'royal_club_style.dart';

typedef RvMenuLauncher = Future<bool> Function(Uri uri);

/// A direct link and an actual, independently decodable offline QR encoding
/// the exact owner-supplied menu destination. The decorative frame is never
/// painted over the QR modules or quiet zone.
class RvDigitalMenuCard extends StatelessWidget {
  const RvDigitalMenuCard({super.key, this.launcher});

  static const menuUrl = 'https://sahand-consortium.com/rv/menu.html';
  static const qrAsset = 'assets/image/rv_digital_menu_qr.png';
  static const gold = Color(0xFFE6C482);
  static const dark = Color(0xFF062218);
  final RvMenuLauncher? launcher;

  Future<void> _open(BuildContext context) => _openMenu(context, launcher);

  void _showQr(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => RvMenuQrPage(launcher: launcher)),
  );

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: const RcJewelledFrame(),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: RcStyle.panel(radius: 22),
      child: LayoutBuilder(builder: (context, box) {
        final qrSize = box.maxWidth >= 520 ? 112.0 : 86.0;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min, children: [
                  FittedBox(fit: BoxFit.scaleDown,
                    child: const Text('La Carte Royale',
                      style: TextStyle(color: gold, fontFamily: 'serif', fontSize: 25,
                        fontStyle: FontStyle.italic, fontWeight: FontWeight.w700))),
                  const SizedBox(height: 4),
                  const Text('منوی دیجیتال رویال ویلاژ',
                    textDirection: TextDirection.rtl, maxLines: 2,
                    style: TextStyle(color: Color(0xFFFFF0D8), fontSize: 13,
                      fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('rv:menu-link'),
                      style: FilledButton.styleFrom(backgroundColor: gold,
                        foregroundColor: dark, padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
                      onPressed: () => _open(context),
                      icon: const Icon(Icons.restaurant_menu_rounded, size: 19),
                      label: const FittedBox(fit: BoxFit.scaleDown,
                        child: Text('مشاهده منو', textDirection: TextDirection.rtl,
                          style: TextStyle(fontWeight: FontWeight.w800))),
                    ),
                  ),
                ]),
            ),
            const SizedBox(width: 13),
            Semantics(button: true, label: 'بزرگ‌نمایی QR منو',
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const ValueKey('rv:menu-qr'),
                  onTap: () => _showQr(context),
                  borderRadius: BorderRadius.circular(14),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    _QrFrame(size: qrSize),
                    const SizedBox(height: 6),
                    const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.open_in_full_rounded, size: 12, color: gold),
                      SizedBox(width: 4),
                      Text('QR منو', style: TextStyle(color: gold, fontSize: 11,
                        fontWeight: FontWeight.w700)),
                    ]),
                  ]),
                ),
              )),
          ],
        );
      }),
    ),
  );
}

class _QrFrame extends StatelessWidget {
  const _QrFrame({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: RvDigitalMenuCard.gold, width: 2),
    ),
    child: Image.asset(RvDigitalMenuCard.qrAsset,
      fit: BoxFit.contain, filterQuality: FilterQuality.none,
      semanticLabel: 'QR منوی دیجیتال رویال ویلاژ'),
  );
}

/// Full-screen scannable poster based on the owner's emerald/gold design.
class RvMenuQrPage extends StatelessWidget {
  const RvMenuQrPage({super.key, this.launcher});
  final RvMenuLauncher? launcher;

  static const _gold = RvDigitalMenuCard.gold;
  static const _dark = RvDigitalMenuCard.dark;

  @override
  Widget build(BuildContext context) => RcScaffold(
    appBar: AppBar(title: const Text('LA CARTE ROYALE')),
    body: SafeArea(child: LayoutBuilder(builder: (context, box) {
      final qrSize = math.min(320.0, math.max(140.0, box.maxWidth - 68));
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 470),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(17, 12, 17, 22),
            child: CustomPaint(
              foregroundPainter: const RcJewelledFrame(),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(15, 20, 15, 18),
                decoration: BoxDecoration(
                  color: _dark,
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF103A2B), Color(0xFF061B13), Color(0xFF0B2C20)]),
                  border: Border.all(color: _gold.withOpacity(.8)),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('RV', style: TextStyle(
                    color: _gold, fontFamily: 'serif', fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w700, fontSize: 58, height: 1.05)),
                  const SizedBox(height: 7),
                  const FittedBox(fit: BoxFit.scaleDown,
                    child: Text('LE ROYAL VILLAGE CAFÉ',
                      style: TextStyle(color: Color(0xFFFFF0D8), fontFamily: 'serif',
                        fontSize: 15, letterSpacing: 1))),
                  const SizedBox(height: 10),
                  const Text('La Carte Royale', style: TextStyle(color: _gold,
                    fontStyle: FontStyle.italic, fontFamily: 'serif', fontSize: 27,
                    fontWeight: FontWeight.w700)),
                  const SizedBox(height: 9),
                  const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Expanded(child: Divider(color: _gold, indent: 24, endIndent: 9)),
                    Icon(Icons.diamond_outlined, color: _gold, size: 15),
                    Expanded(child: Divider(color: _gold, indent: 9, endIndent: 24)),
                  ]),
                  const SizedBox(height: 7),
                  const Text('منوی دیجیتال رویال ویلاژ',
                    textAlign: TextAlign.center, textDirection: TextDirection.rtl,
                    style: TextStyle(color: Color(0xFFFFF0D8), fontSize: 17,
                      fontWeight: FontWeight.w600)),
                  const SizedBox(height: 15),
                  _QrFrame(key: const ValueKey('rv:menu-full-qr'), size: qrSize),
                  const SizedBox(height: 13),
                  const Text('برای مشاهده منو اسکن کنید',
                    textDirection: TextDirection.rtl, textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFFFF0D8), fontSize: 14)),
                  const SizedBox(height: 14),
                  SizedBox(width: double.infinity, child: FilledButton.icon(
                    key: const ValueKey('rv:menu-full-link'),
                    style: FilledButton.styleFrom(backgroundColor: _gold,
                      foregroundColor: _dark, padding: const EdgeInsets.all(14)),
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: const Text('باز کردن منو', textDirection: TextDirection.rtl),
                    onPressed: () => _openMenu(context, launcher),
                  )),
                  TextButton.icon(
                    key: const ValueKey('rv:menu-copy-link'),
                    icon: const Icon(Icons.copy_rounded, size: 17),
                    label: const Text('کپی لینک منو'),
                    onPressed: () => _copyMenu(context),
                  ),
                  const SizedBox(height: 4),
                  const SelectableText(RvDigitalMenuCard.menuUrl,
                    textDirection: TextDirection.ltr, textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 11)),
                ]),
              ),
            ),
          ),
        ),
      );
    })),
  );
}

// Keep browser failure explicit: don't replace the owner's URL or silently
// open an unrelated menu. The link can always be copied.
Future<void> _openMenu(BuildContext context, RvMenuLauncher? launcher) async {
  final uri = Uri.parse(RvDigitalMenuCard.menuUrl);
  try {
    if (launcher != null) {
      if (await launcher(uri)) return;
    } else {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      if (await launchUrl(uri, mode: LaunchMode.platformDefault)) return;
    }
  } catch (_) {}
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: const Text('باز کردن منو ممکن نشد؛ لینک را کپی کنید.',
      textDirection: TextDirection.rtl),
    action: SnackBarAction(label: 'کپی لینک', onPressed: () => _copyMenu(context)),
  ));
}

Future<void> _copyMenu(BuildContext context) async {
  try {
    await Clipboard.setData(const ClipboardData(text: RvDigitalMenuCard.menuUrl));
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('لینک منو کپی شد', textDirection: TextDirection.rtl)));
  } catch (_) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('کپی لینک ممکن نشد', textDirection: TextDirection.rtl)));
  }
}
