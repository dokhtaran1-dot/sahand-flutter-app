import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'reservation_store.dart';
import 'imperial_black_diamond_page.dart';
import 'rv_salon_cards.dart';
import 'rv_reservation_tariffs.dart';

class ReservationPage extends StatefulWidget {
  final String salonName;
  final DateTime? initialDate;
  final TimeOfDay? initialTime;
  final String? initialDesign;
  final String? initialCake;
  final String? initialMusic;
  final String? initialExtras;

  const ReservationPage({
    super.key,
    required this.salonName,
    this.initialDate,
    this.initialTime,
    this.initialDesign,
    this.initialCake,
    this.initialMusic,
    this.initialExtras,
  });

  @override
  State<ReservationPage> createState() => _ReservationPageState();
}

class _ReservationPageState extends State<ReservationPage> {
  static const bg = Color(0xFF020706);
  static const emerald = Color(0xFF063D30);
  static const gold = Color(0xFFD5AD57);
  static const goldLight = Color(0xFFF0D58C);

  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  int guests = 2;
  int durationMinutes = 45;
  int? get reservationQuote => rvReservationQuote(selectedSalon, durationMinutes);
  static const _menuUrl = 'https://sahand-consortium.com/rv/menu.html';
  static const _whatsapp = '989145353530';
  static const _salons = ['Grand Salon', 'Salon Noir', 'Salon Jardin', 'Salon Lumière', 'Salon Doré', 'Salon Royal', 'Salon Âme du Poète', 'Salon Privé'];
  late String selectedSalon;
  bool submitting = false;
  final foodController = TextEditingController();
  final shishaController = TextEditingController();

  String get orderSummary => [
    if (foodController.text.trim().isNotEmpty) 'غذا: ${foodController.text.trim()}',
    if (shishaController.text.trim().isNotEmpty) 'قلیان: ${shishaController.text.trim()}',
    if (noteController.text.trim().isNotEmpty) 'توضیحات: ${noteController.text.trim()}',
  ].join('\n');

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate;
    selectedTime = widget.initialTime;
    selectedSalon = _salons.contains(widget.salonName) ? widget.salonName : 'Grand Salon';
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    noteController.dispose();
    foodController.dispose();
    shishaController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final result = await showDatePicker(
      context: context,
      initialDate: selectedDate != null && !selectedDate!.isBefore(today) ? selectedDate : today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      builder: (context, child) => Theme(data: _pickerTheme(context), child: child!),
    );

    if (result != null && mounted) {
      setState(() => selectedDate = result);
    }
  }

  Future<void> _pickTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? const TimeOfDay(hour: 20, minute: 0),
      builder: (context, child) => Theme(data: _pickerTheme(context), child: child!),
    );

    if (result != null && mounted) {
      setState(() => selectedTime = result);
    }
  }

  ThemeData _pickerTheme(BuildContext context) => ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(primary: goldLight, onPrimary: bg,
      surface: Color(0xFF102B22), onSurface: Colors.white),
  );

  void _browseMenu(String category) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => _RvLiveMenuPage(category: category),
    ));
  }

  Future<void> _submit() async {
    if (submitting) return;
    if (selectedDate == null || selectedTime == null ||
        nameController.text.trim().isEmpty || phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('لطفاً نام، شماره تماس، تاریخ و ساعت را کامل کنید')));
      return;
    }
    final date = DateTime(selectedDate!.year, selectedDate!.month,
        selectedDate!.day, selectedTime!.hour, selectedTime!.minute);
    if (date.isBefore(DateTime.now()) || selectedTime!.hour < 7) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('ساعت آینده بین ۷ صبح تا پایان روز انتخاب کنید')));
      return;
    }
    final quote = reservationQuote;
    if (quote != null && selectedTime!.hour * 60 + selectedTime!.minute + durationMinutes > 1440) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('مدت رزرو باید تا پایان همان روز باشد.')));
      return;
    }
    final quoteSummary = quote == null ? '' :
      'مدت رزرو: ${rvReservationDuration(durationMinutes)}\nهزینه رزرو سالن: ${rvPersianNumber(quote)} تومان';
    final reservationNote = [if (quoteSummary.isNotEmpty) quoteSummary,
      if (orderSummary.isNotEmpty) orderSummary].join('\n');
    final dateLabel = '${selectedDate!.year}/${selectedDate!.month}/${selectedDate!.day}';
    final timeLabel = selectedTime!.format(context);
    final message = [
      'درخواست رزرو رویال ویلاژ',
      'سالن: $selectedSalon',
      'نام: ${nameController.text.trim()}',
      'تماس: ${phoneController.text.trim()}',
      'تاریخ: $dateLabel  ساعت: $timeLabel',
      'تعداد مهمان: $guests',
      if (reservationNote.isNotEmpty) reservationNote,
    ].join('\n');
    setState(() => submitting = true);
    try {
      await ReservationStore.instance.add(ReservationRecord(
        salonName: selectedSalon, customerName: nameController.text.trim(),
        phone: phoneController.text.trim(), date: dateLabel, time: timeLabel,
        guests: guests, design: '', cake: '', music: '', note: reservationNote));
      if (!mounted) return;
      final uri = Uri.https('wa.me', '/$_whatsapp', {'text': message});
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(opened
        ? 'درخواست ذخیره شد؛ برای ارسال نهایی، پیام واتساپ را ارسال کنید.'
        : 'درخواست روی گوشی ذخیره شد. باز کردن واتساپ ممکن نشد.')));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ذخیره یا باز کردن واتساپ ناموفق بود.')));
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.salonName == imperialSalonName) return const ImperialBlackDiamondPage();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          elevation: 0,
          foregroundColor: goldLight,
          centerTitle: true,
          title: Text(
            widget.salonName,
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              color: goldLight,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'PRIVATE RESERVATION',
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: gold,
                  letterSpacing: 3,
                  fontSize: 11,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'رزرو اختصاصی رویال ویلاژ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 24),
              if (!_salons.contains(widget.salonName)) ...[
                Container(
                  decoration: _box(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: DropdownButtonHideUnderline(child: DropdownButton<String>(
                    value: selectedSalon, isExpanded: true,
                    dropdownColor: const Color(0xFF102B22),
                    style: const TextStyle(color: goldLight, fontSize: 16),
                    items: _salons.map((salon) => DropdownMenuItem(
                      value: salon, child: Text(salon))).toList(),
                    onChanged: (value) { if (value != null) setState(() => selectedSalon = value); },
                  )),
                ),
                const SizedBox(height: 16),
              ],
              RvSalonCards(
                selected: selectedSalon,
                onSelected: _salons.contains(widget.salonName)
                    ? null
                    : (salon) => setState(() => selectedSalon = salon),
              ),
              _field(
                controller: nameController,
                label: 'نام و نام خانوادگی',
                icon: Icons.person_outline,
              ),

              const SizedBox(height: 12),

              _field(
                controller: phoneController,
                label: 'شماره تماس',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: _selector(
                      icon: Icons.calendar_month_outlined,
                      title: selectedDate == null
                          ? 'انتخاب تاریخ'
                          : '${selectedDate!.year}/${selectedDate!.month}/${selectedDate!.day}',
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _selector(
                      icon: Icons.schedule_outlined,
                      title: selectedTime == null
                          ? 'انتخاب ساعت'
                          : selectedTime!.format(context),
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),

              if (reservationQuote != null) ...[
                const SizedBox(height: 16),
                _durationPicker(reservationQuote!),
              ],
              const SizedBox(height: 24),

              const Text(
                'تعداد مهمان',
                style: TextStyle(
                  color: goldLight,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Container(
                height: 70,
                decoration: _box(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () {
                        if (guests > 1) {
                          setState(() => guests--);
                        }
                      },
                      icon: const Icon(
                        Icons.remove_circle_outline,
                        color: goldLight,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Text(
                      '$guests نفر',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      onPressed: () {
                        setState(() => guests++);
                      },
                      icon: const Icon(
                        Icons.add_circle_outline,
                        color: goldLight,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text('سفارش از منوی رسمی',
                style: TextStyle(color: goldLight, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _orderCard('غذا', 'آشپزخانه', Icons.restaurant_menu, foodController),
              const SizedBox(height: 14),
              _orderCard('قلیان', 'قلیان', Icons.local_fire_department_outlined, shishaController),
              const SizedBox(height: 24),
              _field(
                controller: noteController,
                label: 'توضیحات یا درخواست ویژه',
                icon: Icons.edit_note_outlined,
                maxLines: 4,
              ),

              const SizedBox(height: 30),

              SizedBox(
                height: 60,
                child: ElevatedButton(
                  onPressed: submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: emerald,
                    foregroundColor: goldLight,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: gold),
                    ),
                  ),
                  child: const Text(
                    'ارسال درخواست رزرو در واتساپ',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _durationPicker(int quote) => Container(
    decoration: _box(),
    padding: const EdgeInsets.all(16),
    child: Column(children: [
      const Text('مدت رزرو', style: TextStyle(color: goldLight, fontSize: 16)),
      const SizedBox(height: 6),
      Text(rvReservationDuration(durationMinutes),
        key: const ValueKey('rv:duration-label'),
        style: const TextStyle(color: goldLight, fontSize: 28, fontWeight: FontWeight.bold)),
      Directionality(textDirection: TextDirection.ltr, child: Slider(
        key: const ValueKey('rv:duration-slider'),
        min: rvMinReservationMinutes.toDouble(),
        max: rvMaxReservationMinutes.toDouble(),
        divisions: rvMaxReservationMinutes - rvMinReservationMinutes,
        value: durationMinutes.toDouble(),
        activeColor: goldLight, inactiveColor: const Color(0xFF354D40),
        label: rvReservationDuration(durationMinutes),
        onChanged: (value) => setState(() => durationMinutes = value.round()),
      )),
      const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
        textDirection: TextDirection.ltr, children: [
          Text('۱ دقیقه', style: TextStyle(color: Colors.white70)),
          Text('۲ ساعت', style: TextStyle(color: Colors.white70)),
          Text('۴ ساعت', style: TextStyle(color: Colors.white70)),
        ]),
      const Divider(color: gold),
      const Text('هزینه رزرو سالن', style: TextStyle(color: goldLight, fontSize: 15)),
      FittedBox(fit: BoxFit.scaleDown, child: Text(
        '${rvPersianNumber(quote)} تومان',
        key: const ValueKey('rv:reservation-quote'),
        style: const TextStyle(color: goldLight, fontSize: 30, fontWeight: FontWeight.bold))),
      const SizedBox(height: 4),
      const Text('محاسبه براساس مدت انتخابی', style: TextStyle(color: Colors.white60, fontSize: 12)),
    ]),
  );

  Widget _orderCard(String title, String category, IconData icon,
      TextEditingController controller) => Container(
    padding: const EdgeInsets.all(14), decoration: _box(),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Icon(icon, color: goldLight), const SizedBox(width: 10),
        Expanded(child: Text(title, style: const TextStyle(
          color: goldLight, fontSize: 17, fontWeight: FontWeight.bold))),
        TextButton.icon(onPressed: () => _browseMenu(category),
          icon: const Icon(Icons.menu_book_outlined, color: goldLight),
          label: const Text('مشاهده منو', style: TextStyle(color: goldLight))),
      ]),
      const SizedBox(height: 8),
      _field(controller: controller, label: 'نام و تعداد سفارش $title (اختیاری)',
        icon: Icons.edit_note_outlined, maxLines: 2),
    ]),
  );

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: gold),
        filled: true,
        fillColor: const Color(0xFF07100D),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: gold.withOpacity(.5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: gold,
            width: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _selector({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 82,
        decoration: _box(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: goldLight),
            const SizedBox(height: 7),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _box() {
    return BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF12392C), Color(0xFF07100D)],
        begin: Alignment.topRight, end: Alignment.bottomLeft),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: gold.withOpacity(.6),
      ),
    );
  }
}

class _RvLiveMenuPage extends StatefulWidget {
  const _RvLiveMenuPage({required this.category});
  final String category;
  @override
  State<_RvLiveMenuPage> createState() => _RvLiveMenuPageState();
}

class _RvLiveMenuPageState extends State<_RvLiveMenuPage> {
  late final WebViewController controller;
  bool loading = true;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF071D15))
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (request) {
          final uri = Uri.tryParse(request.url);
          return uri?.scheme == 'https' && uri?.host == 'sahand-consortium.com'
              ? NavigationDecision.navigate : NavigationDecision.prevent;
        },
        onPageStarted: (_) { if (mounted) setState(() { loading = true; failed = false; }); },
        onPageFinished: (_) async {
          if (!mounted) return;
          try {
            await controller.runJavaScript(
              "Array.from(document.querySelectorAll('button')).find(b => b.textContent.trim() === '${widget.category}')?.click();");
          } catch (_) { /* Menu tabs remain available for manual selection. */ }
          if (mounted) setState(() => loading = false);
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && mounted) {
            setState(() { failed = true; loading = false; });
          }
        },
      ))
      ..loadRequest(Uri.parse(_ReservationPageState._menuUrl));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF071D15),
    appBar: AppBar(
      backgroundColor: const Color(0xFF071D15),
      foregroundColor: _ReservationPageState.goldLight,
      title: Text('منوی ${widget.category}'),
      actions: [IconButton(onPressed: () => controller.reload(),
        icon: const Icon(Icons.refresh), tooltip: 'بارگذاری مجدد')],
    ),
    body: failed ? Center(child: TextButton(
      onPressed: () => controller.reload(), child: const Text('منو باز نشد؛ تلاش مجدد')))
      : Stack(children: [WebViewWidget(controller: controller),
        if (loading) const LinearProgressIndicator()]),
    bottomNavigationBar: SafeArea(child: Padding(
      padding: const EdgeInsets.all(12),
      child: FilledButton(onPressed: () => Navigator.pop(context),
        style: FilledButton.styleFrom(backgroundColor: _ReservationPageState.goldLight,
          foregroundColor: _ReservationPageState.bg),
        child: const Text('بازگشت به ثبت سفارش')),
    )),
  );
}
