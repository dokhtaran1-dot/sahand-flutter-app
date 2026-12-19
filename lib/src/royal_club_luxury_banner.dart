import 'package:flutter/material.dart';
import 'royal_club_style.dart';

/// Real photographic Royal Club header; tier titles remain live to reflect
/// the actual member state instead of being baked into the artwork.
class RoyalClubLuxuryBanner extends StatelessWidget {
  const RoyalClubLuxuryBanner({super.key, this.height = 140, this.title});
  static const asset = 'assets/image/royal_club_membership_luxury.webp';
  final double height;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: const RcJewelledFrame(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: Stack(fit: StackFit.expand, children: [
            Image.asset(asset, fit: BoxFit.cover, alignment: Alignment.center,
              filterQuality: FilterQuality.high, excludeFromSemantics: true),
            if (title != null) ...[
              const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.transparent, Color(0xE6020A05)],
                stops: [0, .50, 1],
              ))),
              Positioned(left: 14, right: 14, bottom: 8,
                child: FittedBox(fit: BoxFit.scaleDown,
                  child: Text(title!, maxLines: 1,
                    style: const TextStyle(color: Color(0xFFFFDF91), fontSize: 24,
                      fontFamily: 'serif', letterSpacing: 4, fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: Colors.black, blurRadius: 12)])))),
            ],
            const IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(20)),
              border: Border.fromBorderSide(BorderSide(color: Color(0xFFEAC875), width: 1.4)),
            ))),
          ]),
        ),
      ),
    );
  }
}
