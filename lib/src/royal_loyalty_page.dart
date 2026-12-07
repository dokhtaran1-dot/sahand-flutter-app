import 'package:flutter/material.dart';
import 'royal_club_style.dart';
import 'royal_club_membership_page.dart';

/// Draft catalog only: live offers must be enabled and validated by the server.
class RoyalLoyaltyPage extends StatelessWidget {
  const RoyalLoyaltyPage({super.key});
  static const int discountPercent = 10;
  static const packs = <(String, int, String)>[
    ('SILVER', 59000, 'مراحل اضافه بازی'),
    ('GOLD', 119000, 'مراحل و امکانات ویژه'),
    ('BLACK VIP', 229000, 'اشتراک ماهانه و امکانات اختصاصی'),
  ];
  static int memberPrice(int amount) => amount * (100 - discountPercent) ~/ 100;
  static String money(int amount) {
    final digits = amount.toString();
    final formatted = digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '٬');
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    return formatted.replaceAllMapped(RegExp(r'[0-9]'), (m) => fa[int.parse(m[0]!)]);
  }
  @override
  Widget build(BuildContext context) => RcScaffold(
    appBar: AppBar(title: const Text('ROYAL ONE • CLUB')),
    body: SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('باشگاه مشتریان یکپارچه', textAlign: TextAlign.center, style: TextStyle(color: RcStyle.gold, fontSize: 24)),
      const SizedBox(height: 8),
      const Text('پیش‌نمایش طرح تخفیف ثابت ۱۰٪ اعضا؛ هنوز فعال نشده است.', textAlign: TextAlign.center, textDirection: TextDirection.rtl),
      const SizedBox(height: 12),
      for (final item in const [
        ('RM • ROYAL MALL', 'خرید از فروشگاه‌های طرف قرارداد'),
        ('RV • ROYAL VILLAGE', 'خرید و خدمات مشمول در کافه'),
        ('RC • ROYAL CLUB', 'پک‌های دیجیتال و خدمات مشمول'),
        ('RE / RS / RH / SC', 'پیشنهادهای مشمول سایر بخش‌های رویال وان'),
      ])
        Card(color: RcStyle.green, child: ListTile(title: Text(item.$1, style: const TextStyle(color: RcStyle.gold)), subtitle: Text(item.$2, textDirection: TextDirection.rtl), trailing: const Icon(Icons.local_offer_outlined, color: RcStyle.gold))),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RoyalClubMembershipPage())), icon: const Icon(Icons.workspace_premium_outlined), label: const Text('عضویت در باشگاه مشتریان')),
      const SizedBox(height: 24),
      const Text('ROYAL GAME STORE', textAlign: TextAlign.center, style: TextStyle(color: RcStyle.gold, fontSize: 20)),
      const SizedBox(height: 8),
      for (final pack in packs)
        Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16), decoration: RcStyle.panel(), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(pack.$1, style: const TextStyle(color: RcStyle.gold, fontSize: 20)),
          Text(pack.$3, textDirection: TextDirection.rtl),
          const SizedBox(height: 8),
          Text('قیمت عادی: ${money(pack.$2)} تومان', textDirection: TextDirection.rtl),
          Text('قیمت اعضا: ${money(memberPrice(pack.$2))} تومان', textDirection: TextDirection.rtl, style: const TextStyle(color: RcStyle.gold, fontSize: 18)),
        ])),
      const Text('قیمت‌ها پیشنهادی هستند. پرداخت و تخفیف تا اتصال سامانه فروش فعال نیست. خرید پک به شانس برنده شدن جایزه واقعی ارتباط ندارد.', textDirection: TextDirection.rtl, textAlign: TextAlign.center),
    ])),
  );
}

class RoyalLoyaltyLink extends StatelessWidget {
  const RoyalLoyaltyLink({super.key});
  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.local_offer_outlined, color: RcStyle.gold),
    title: const Text('باشگاه مشتریان و تخفیف‌ها', textDirection: TextDirection.rtl),
    subtitle: const Text('ROYAL ONE • CLUB'),
    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RoyalLoyaltyPage())),
  );
}
