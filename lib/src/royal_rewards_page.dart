import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'royal_club_style.dart';

/// Royal Club reward catalogue.
///
/// Ticket thresholds are draft campaign targets. This screen does not claim
/// stock availability, award points, or allow redemption. High-value prizes
/// must be validated by the management and server before going live.
class RoyalRewardsPage extends StatelessWidget {
  const RoyalRewardsPage({super.key});

  static const Color gold = Color(0xFFE8C36A);
  static const Color dark = Color(0xFF020D08);
  static const Color burgundy = Color(0xFF20523D);

  // Catalogue items are separate from the monthly championship.
  static const List<_Reward> grand = [
    _Reward('iPhone 18 Pro Max', '۹۰٬۰۰۰', Icons.phone_iphone_rounded, 'APPLE', 'جایزه بزرگ'),
    _Reward('Galaxy Z Fold8 Ultra', '۸۰٬۰۰۰', Icons.tablet_android_rounded, 'SAMSUNG', 'جایزه بزرگ'),
    _Reward('Galaxy S26 Ultra', '۶۵٬۰۰۰', Icons.smartphone_rounded, 'SAMSUNG', 'جایزه ویژه'),
    _Reward('Galaxy Z Flip7', '۴۵٬۰۰۰', Icons.flip_to_front_rounded, 'SAMSUNG', 'جایزه ویژه'),
    _Reward('PlayStation 5', '۳۰٬۰۰۰', Icons.sports_esports_rounded, 'SONY', 'جایزه ویژه'),
  ];

  static const List<_Reward> more = [
    _Reward('آبمیوه مخصوص سالن', '۱۰۰', Icons.local_drink_outlined,
        'ROYAL VILLAGE', 'پذیرایی'),
    _Reward('دسر یا کیک کوچک', '۲۰۰', Icons.cake_outlined,
        'ROYAL VILLAGE', 'پذیرایی'),
    _Reward('سورپرایز میز', '۳۵۰', Icons.celebration_outlined,
        'ROYAL VILLAGE', 'تجربه'),
    _Reward('تردستی دونفره', '۵۰۰', Icons.auto_awesome_rounded,
        'ROYAL VILLAGE', 'تجربه'),
    _Reward('ارتقای VIP', '۷۵۰', Icons.star_border_rounded,
        'ROYAL CLUB', 'VIP'),
    _Reward('Royal Gift Box', '۱٬۰۰۰', Icons.card_giftcard_rounded,
        'ROYAL CLUB', 'هدیه'),
    _Reward('تجربه اختصاصی Royal Club', '۱٬۵۰۰',
        Icons.workspace_premium_outlined, 'ROYAL CLUB', 'VIP'),
    _Reward('دعوت اختصاصی', '۲٬۵۰۰', Icons.diamond_outlined,
        'ROYAL CLUB', 'VIP'),
  ];

  @override
  Widget build(BuildContext context) {
    return RcScaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: dark,
        foregroundColor: gold,
        centerTitle: true,
        title: const Text('ROYAL REWARDS',
            style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w700)),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x66103A2B), Color(0x33041B12), Colors.transparent],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(18, 25, 18, 22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF245343), Color(0xFF061F16)]),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: gold, width: 1),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.workspace_premium_rounded, color: gold, size: 58),
                    SizedBox(height: 10),
                    Text('ROYAL CLUB',
                        style: TextStyle(color: gold, letterSpacing: 4,
                            fontSize: 16)),
                    SizedBox(height: 6),
                    Text('جوایز رویال',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(color: Colors.white,
                            fontSize: 25, fontWeight: FontWeight.w800)),
                    SizedBox(height: 12),
                    Text('۱۲ ماه، ۱۲ قهرمان',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(color: Colors.white70, fontSize: 15)),
                    SizedBox(height: 10),
                    Text('هر ماه فقط نفر اول: ۲۰٬۰۰۰ تیکت، پس از فعال‌سازی مسابقه.',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(color: gold, fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const _MonthlyGiftPanel(),
              const SizedBox(height: 24),
              const _SectionTitle(
                english: 'GRAND REWARDS',
                persian: 'جوایز قابل انتخاب با تیکت',
                icon: Icons.diamond_outlined,
              ),
              const SizedBox(height: 8),
              const Text('آستانه‌های پیشنهادی کاتالوگ؛ دریافت واقعی پس از تأیید موجودی و فعال‌سازی سامانه.',
                textDirection: TextDirection.rtl, textAlign: TextAlign.right,
                style: TextStyle(color: Colors.white60, fontSize: 12)),
              const SizedBox(height: 12),
              for (final reward in grand)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    decoration: RcStyle.panel(radius: 18),
                    child: ListTile(
                      leading: Icon(reward.icon, color: RcStyle.gold),
                      title: Text(reward.name, style: const TextStyle(color: Colors.white)),
                      subtitle: Text('${reward.tickets} RC TICKETS',
                        style: const TextStyle(color: RcStyle.gold)),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              const _SectionTitle(
                english: 'MORE REWARDS',
                persian: 'جوایز و تجربه‌های رویال',
                icon: Icons.card_giftcard_outlined,
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: more.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  mainAxisSpacing: 11,
                  crossAxisSpacing: 11,
                  mainAxisExtent: 160,
                ),
                itemBuilder: (context, index) =>
                    _SmallPrizeCard(reward: more[index]),
              ),
              const SizedBox(height: 26),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: const Color(0xFF092B1F),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: gold.withOpacity(.45)),
                ),
                child: const Column(
                  children: [
                    Text('SILVER  •  GOLD  •  BLACK  •  DIAMOND',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: gold,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2, fontSize: 12)),
                    SizedBox(height: 9),
                    Text('سطح عضویت بر پایه مجموع تیکت‌های کسب‌شده است و با خرج کردن کاهش نمی‌یابد.',
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70,
                            fontSize: 13, height: 1.6)),
                    SizedBox(height: 12),
                    Text(
                      'این صفحه پیش‌نمایش کاتالوگ است. دریافت جایزه پس از فعال‌سازی کیف تیکت امن، اعلام شرایط و تأیید موجودی انجام می‌شود. تیکت ارزش نقدی ندارد.',
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54,
                          fontSize: 12, height: 1.6),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Reward {
  final String name;
  final String tickets;
  final IconData icon;
  final String brand;
  final String badge;
  const _Reward(this.name, this.tickets, this.icon,
      this.brand, this.badge);
}

class _SectionTitle extends StatelessWidget {
  final String english;
  final String persian;
  final IconData icon;
  const _SectionTitle({
    required this.english,
    required this.persian,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: TextDirection.rtl,
      children: [
        Icon(icon, color: RoyalRewardsPage.gold, size: 29),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(english,
                  textAlign: TextAlign.right,
                  style: const TextStyle(color: RoyalRewardsPage.gold,
                      fontWeight: FontWeight.w800, letterSpacing: 1.8,
                      fontSize: 15)),
              Text(persian,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: const TextStyle(color: Colors.white70,
                      fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }
}

class _MonthlyGiftPanel extends StatelessWidget {
  const _MonthlyGiftPanel();

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('rc:monthly-gift'),
    padding: const EdgeInsets.all(18),
    decoration: RcStyle.panel(radius: 26),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.card_giftcard_rounded, color: RcStyle.gold, size: 52),
        const SizedBox(height: 10),
        const Text('ROYAL MONTHLY CHAMPION', textAlign: TextAlign.center,
          style: TextStyle(color: RcStyle.gold, fontSize: 22, fontFamily: 'serif', letterSpacing: 1.4)),
        const SizedBox(height: 8),
        const Text('فقط نفر اول جدول آنلاین ماهانه',
          textAlign: TextAlign.center, textDirection: TextDirection.rtl,
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        const Text('20,000 ROYAL TICKETS', textAlign: TextAlign.center,
          style: TextStyle(color: RcStyle.gold, fontSize: 25, fontWeight: FontWeight.w900)),
        const Text('تنها جایزه قهرمان ماه', textAlign: TextAlign.center,
          textDirection: TextDirection.rtl, style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 16),
        const Divider(color: RcStyle.gold),
        const Text('شرایط پیشنهادی مسابقه ماهانه', textDirection: TextDirection.rtl,
          textAlign: TextAlign.right, style: TextStyle(color: RcStyle.gold, fontSize: 16)),
        const SizedBox(height: 8),
        const Text(
          'شرکت رایگان برای اعضا؛ برنده بر اساس عملکرد در مسابقه مهارتی مستقل و پس از بررسی نتایج تعیین می‌شود. خرید پک، تیکت پولی و امتیاز بازی‌های شانسی هیچ تأثیری بر نتیجه مسابقه ندارد. زمان آغاز و پایان، معیار رتبه‌بندی، حل تساوی و شرایط دریافت جایزه قبل از آغاز اعلام خواهد شد.',
          textDirection: TextDirection.rtl, textAlign: TextAlign.right,
          style: TextStyle(color: Colors.white70, height: 1.8)),
        const SizedBox(height: 12),
        const Text('فقط رتبه اول ۲۰٬۰۰۰ تیکت دریافت می‌کند؛ هدیه جداگانه ندارد. در تساوی، کسی که مجموع نهایی را زودتر ثبت کرده اول است؛ رتبه ماه جدید مستقل است و موجودی تیکت حفظ می‌شود.',
          textDirection: TextDirection.rtl, textAlign: TextAlign.right,
          style: TextStyle(color: Colors.white70, height: 1.7)),
        const SizedBox(height: 18),
        const _MonthlyOnlineStatus(),
      ],
    ),
  );
}

/// Reads only the server-verified monthly contest, never local game totals.
class _MonthlyOnlineStatus extends StatefulWidget {
  const _MonthlyOnlineStatus();
  @override
  State<_MonthlyOnlineStatus> createState() => _MonthlyOnlineStatusState();
}

class _MonthlyOnlineStatusState extends State<_MonthlyOnlineStatus> {
  late final Stream<Map<String, dynamic>> _updates;

  @override
  void initState() {
    super.initState();
    _updates = _poll();
  }

  Stream<Map<String, dynamic>> _poll() async* {
    while (mounted) {
      try {
        final db = Supabase.instance.client;
        if (db.auth.currentUser == null) {
          yield {'status': 'sign_in'};
        } else {
          final data = await db.rpc('rc_monthly_status');
          if (data is! Map) throw const FormatException('Invalid campaign response');
          final status = Map<String, dynamic>.from(data);
          try {
            final awards = await db.rpc('rc_my_monthly_awards');
            if (awards is Map) {
              status['my_awarded_tickets'] = awards['total_awarded'];
              status['my_championships'] = awards['championships'];
            }
          } catch (_) {
            // Do not display a fabricated zero if the award API is offline.
          }
          try {
            final wallet = await db.rpc('rc_wallet');
            if (wallet is Map && wallet['tickets'] is num) {
              status['server_tickets'] = wallet['tickets'];
            }
          } catch (_) {
            // No local substitute for the authoritative server balance.
          }
          yield status;
        }
      } catch (_) {
        yield {'status': 'offline'};
      }
      await Future<void>.delayed(const Duration(seconds: 10));
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<Map<String, dynamic>>(
    stream: _updates,
    builder: (context, snap) {
      final data = snap.data ?? <String, dynamic>{};
      final status = data['status'];
      final active = status == 'active';
      final rows = data['top10'] is List ? data['top10'] as List : const [];
      final champions = data['champions'] is List ? data['champions'] as List : const [];
      final message = switch (status) {
        'active' => 'جدول آنلاین • نتایج تأییدشده',
        'draft' => 'برنامه آماده‌سازی شده؛ مسابقه هنوز آغاز نشده است.',
        'sign_in' => 'برای مشاهده جدول آنلاین وارد حساب عضو شوید.',
        'offline' => 'ارتباط با جدول آنلاین برقرار نیست.',
        _ => 'در حال دریافت وضعیت مسابقه…',
      };
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: RcStyle.panel(radius: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('MONTHLY TOP 10', textAlign: TextAlign.center,
              style: TextStyle(color: RcStyle.gold, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 8),
            Text(message, textDirection: TextDirection.rtl, textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70)),
            if (data['server_tickets'] is num)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text('موجودی کیف تیکت سرور: ${data['server_tickets']}',
                  textDirection: TextDirection.rtl, textAlign: TextAlign.center,
                  style: const TextStyle(color: RcStyle.gold, fontSize: 18, fontWeight: FontWeight.w700)),
              )
            else if (status == 'active' || status == 'draft')
              const Text('موجودی کیف سرور هنوز در دسترس نیست.',
                textDirection: TextDirection.rtl, textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60, fontSize: 12)),
            if (data['my_awarded_tickets'] is num)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text('مجموع پاداش قهرمانی من: ${data['my_awarded_tickets']} تیکت',
                  textDirection: TextDirection.rtl, textAlign: TextAlign.center,
                  style: const TextStyle(color: RcStyle.gold, fontWeight: FontWeight.w700)),
              ),
            if (data['my_championships'] is num)
              Text('تعداد قهرمانی من: ${data['my_championships']}',
                textDirection: TextDirection.rtl, textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70)),
            if (active && data['ends_at'] is String)
              Text('پایان (UTC): ${data['ends_at']}', textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white60, fontSize: 11)),
            if (active && rows.isEmpty)
              const Padding(padding: EdgeInsets.all(10),
                child: Text('هنوز نتیجه تأییدشده‌ای ثبت نشده است.',
                  textDirection: TextDirection.rtl, textAlign: TextAlign.center)),
            for (final row in rows.whereType<Map>())
              ListTile(dense: true,
                leading: Text('#${row['rank']}', style: const TextStyle(color: RcStyle.gold)),
                title: Text('${row['display_name']}', maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: Text('${row['points']}', style: const TextStyle(color: RcStyle.gold))),
            const Divider(color: RcStyle.gold),
            const Text('HALL OF FAME', textAlign: TextAlign.center,
              style: TextStyle(color: RcStyle.gold, fontWeight: FontWeight.bold)),
            if (champions.isEmpty)
              const Padding(padding: EdgeInsets.all(8),
                child: Text('هنوز قهرمانی ثبت نشده است.', textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl, style: TextStyle(color: Colors.white60))),
            for (final row in champions.whereType<Map>())
              ListTile(dense: true,
                leading: const Icon(Icons.emoji_events, color: RcStyle.gold),
                title: Text('${row['display_name']}', maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${row['bonus_tickets']} TICKETS',
                  style: const TextStyle(color: Colors.white70))),
          ],
        ),
      );
    },
  );
}

class _SmallPrizeCard extends StatelessWidget {
  final _Reward reward;
  const _SmallPrizeCard({required this.reward});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF103325),
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: RoyalRewardsPage.gold.withOpacity(.45)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(reward.icon, size: 31, color: RoyalRewardsPage.gold),
          const SizedBox(height: 7),
          Text(reward.name,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white,
                  fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(reward.tickets + ' TICKETS',
              textAlign: TextAlign.center,
              style: const TextStyle(color: RoyalRewardsPage.gold,
                  fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
