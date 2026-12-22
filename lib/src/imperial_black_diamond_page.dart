import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'imperial_cinema_gallery.dart';
import 'rv_reservation_tariffs.dart';

const imperialSalonName = 'RV Lounge Impérial Classique';

class ImperialBlackDiamondPage extends StatelessWidget {
  const ImperialBlackDiamondPage({super.key});
  static const gold = Color(0xFFE7C77D);
  static const bg = Color(0xFF031C15);
  static const ownerNumber = String.fromEnvironment('RV_IMPERIAL_WHATSAPP');

  Future<void> _request(BuildContext context) async {
    var number = ownerNumber.trim();
    if (!RegExp(r'^[1-9][0-9]{7,14}$').hasMatch(number)) {
      try {
        final value = await Supabase.instance.client.rpc('rv_imperial_booking_contact').timeout(const Duration(seconds: 12));
        if (value is String) number = value.trim();
      } catch (_) { /* No wrong-number fallback. */ }
    }
    if (!context.mounted) return;
    if (!RegExp(r'^[1-9][0-9]{7,14}$').hasMatch(number)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('مسیر اختصاصی رزرو هنوز فعال نشده است.'),
      ));
      return;
    }
    final uri = Uri.https('wa.me', '/$number', {
      'text': 'سلام، برای رزرو اختصاصی RV Imperial Classique — BLACK DIAMOND درخواست دارم. تعرفه هر ساعت ۲۰٬۰۰۰٬۰۰۰ تومان است؛ لطفاً برای هماهنگی و تأیید شخصی راهنمایی بفرمایید.',
    });
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      if (await launchUrl(uri, mode: LaunchMode.platformDefault)) return;
    } catch (_) {}
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('باز کردن واتس‌اپ ممکن نشد. دوباره تلاش کنید.'),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: bg,
    appBar: AppBar(backgroundColor: bg, foregroundColor: gold,
      title: const Text('BLACK DIAMOND', style: TextStyle(letterSpacing: 2))),
    body: ListView(padding: const EdgeInsets.fromLTRB(18, 10, 18, 28), children: [
      const Icon(Icons.diamond_outlined, color: gold, size: 54),
      const SizedBox(height: 10),
      const Text('RV IMPERIAL\nCLASSIQUE', textAlign: TextAlign.center,
        style: TextStyle(fontFamily: 'serif', color: gold, fontSize: 25, height: 1.25)),
      const SizedBox(height: 12),
      ClipRRect(borderRadius: BorderRadius.circular(18), child: AspectRatio(
        aspectRatio: 1.5, child: Image.asset('assets/image/rv_real_imperial.jpg',
          fit: BoxFit.cover, filterQuality: FilterQuality.high,
          errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.photo_outlined, color: gold))))),
      const SizedBox(height: 14),
      OutlinedButton.icon(
        key: const ValueKey('rv:imperial:cinema'),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const ImperialCinemaGalleryPage(),
        )),
        style: OutlinedButton.styleFrom(
          foregroundColor: gold, backgroundColor: const Color(0xFF12392C),
          side: const BorderSide(color: gold),
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        icon: const Icon(Icons.play_circle_outline, size: 28),
        label: const Text('گالری سینمایی اختصاصی • ۹ ویدیو',
          textDirection: TextDirection.rtl, textAlign: TextAlign.center),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFF102B22),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: gold)),
        child: Text('هر ساعت • ${rvPersianNumber(rvImperialHourlyTariff)} تومان',
          textDirection: TextDirection.rtl, textAlign: TextAlign.center,
          style: const TextStyle(color: gold, fontSize: 21, fontWeight: FontWeight.bold)),
      ),
      const SizedBox(height: 18),
      const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.lock_outline, color: gold, size: 20),
        SizedBox(width: 8), Text('BY INVITATION ONLY', style: TextStyle(color: gold, letterSpacing: 1.6)),
      ]),
      const SizedBox(height: 16),
      const Text('تمام دنیا در یک اتاق', textAlign: TextAlign.center,
        textDirection: TextDirection.rtl, style: TextStyle(color: gold, fontSize: 25, fontWeight: FontWeight.bold)),
      const SizedBox(height: 14),
      const Text(
        'اینجا تنها یک سالن اختصاصی نیست؛ جهانی مستقل در قلب رویال ویلیج کافه است.\n\n'
        'در مرکز این جهان، صخره‌ای عظیم و معلق قرار دارد که طراحی آن از طبیعت و معماری منطقه‌ای در اسلواکی الهام گرفته شده است.\n\n'
        'از هنر و معماری بارسلونا تا اصالت مراکش، از شکوه موزه لوور فرانسه تا رازهای تمدن مصر، هر گوشه از این سالن روایتی از فرهنگ و تاریخ جهان است.\n\n'
        'میز شطرنج آنتیک، نمادهای تاریخی اسلواکی، تابلوی اروپا، مبلمان منحصربه‌فرد، تخت استراحت، پروژکتور اختصاصی، پذیرایی ویژه، قلیان‌های خاص ایتالیایی و امکانات سلف‌سرویس خصوصی، همگی برای خلق تجربه‌ای متفاوت در کنار یکدیگر قرار گرفته‌اند.\n\n'
        'در اینجا حتی کوچک‌ترین جزئیات، از هدایا تا ظروف پذیرایی، دارای هویت و داستانی اختصاصی هستند.\n\n'
        'با عبور از دروازه ایمپریال، از دنیای روزمره فاصله می‌گیرید و وارد جهانی می‌شوید که برای عموم طراحی نشده است.\n\n'
        'اینجا، جهان به دیدار شما می‌آید.',
        textDirection: TextDirection.rtl, textAlign: TextAlign.start,
        style: TextStyle(color: Color(0xFFF5EEDB), fontSize: 16, height: 1.85)),
      const SizedBox(height: 18),
      const Text('Le monde entier dans un seul salon.\nThe whole world in one room.',
        textAlign: TextAlign.center, style: TextStyle(color: gold, fontFamily: 'serif', fontSize: 16, height: 1.6)),
      const Divider(color: Color(0xFF806B40), height: 40),
      const Text('IMPERIAL COLLECTION', textAlign: TextAlign.center,
        style: TextStyle(color: gold, fontFamily: 'serif', fontSize: 22, letterSpacing: 2)),
      const SizedBox(height: 16),
      for (final item in const <List<String>>[
        ['Royal Fruit Platter', 'سینی میوه‌آرایی VIP', 'imperial_fruit.webp'],
        ['Blue Diamond', 'نوشیدنی آبی اختصاصی', 'imperial_blue.webp'],
        ['Imperial Emerald', 'نوشیدنی سبز و طلایی اختصاصی', 'imperial_emerald.webp'],
        ['VIP Hookah', 'منوی چهار طعم', 'imperial_hookah.webp'],
      ]) Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(children: [
          ClipRRect(borderRadius: BorderRadius.circular(16),
            child: Image.asset('assets/image/${item[2]}', width: double.infinity,
              fit: BoxFit.contain, filterQuality: FilterQuality.high)),
          const SizedBox(height: 9),
          Text(item[0], style: const TextStyle(color: gold, fontFamily: 'serif', fontSize: 20)),
          Text(item[1], textDirection: TextDirection.rtl,
            style: const TextStyle(color: Color(0xFFF5EEDB), fontSize: 15)),
        ]),
      ),
      const Divider(color: Color(0xFF806B40), height: 40),
      const Text('ورود صرفاً با دعوت اختصاصی. ارسال پیام به معنی تأیید رزرو نیست؛ رزرو فقط پس از تأیید شخص مالک نهایی خواهد شد.',
        textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(color: gold, height: 1.7)),
    ]),
    bottomNavigationBar: SafeArea(child: Padding(padding: const EdgeInsets.all(16),
      child: FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: bg,
          minimumSize: const Size.fromHeight(54)),
        onPressed: () => _request(context),
        icon: const Icon(Icons.chat_outlined),
        label: const Text('رزرو اختصاصی از طریق واتس‌اپ'),
      ))),
  );
}
