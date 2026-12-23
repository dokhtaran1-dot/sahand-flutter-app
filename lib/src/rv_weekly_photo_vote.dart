import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'royal_club_membership_page.dart';

/// The backend, not device preferences, controls votes and prize settlement.
class RvWeeklyPhotoApi {
  const RvWeeklyPhotoApi();
  SupabaseClient get _db => Supabase.instance.client;

  Future<Map<String, dynamic>> status() async =>
      Map<String, dynamic>.from(await _db.rpc('rv_weekly_photo_status') as Map);

  Future<Map<String, dynamic>> vote(String id) async =>
      Map<String, dynamic>.from(await _db.rpc('rv_weekly_photo_vote',
        params: {'p_photo_id': id}) as Map);

  String imageUrl(String path) =>
      _db.storage.from('royal-one-media').getPublicUrl(path);
}

class RvWeeklyPhotoVote extends StatefulWidget {
  const RvWeeklyPhotoVote({super.key, this.api = const RvWeeklyPhotoApi()});
  final RvWeeklyPhotoApi api;

  @override
  State<RvWeeklyPhotoVote> createState() => _RvWeeklyPhotoVoteState();
}

class _RvWeeklyPhotoVoteState extends State<RvWeeklyPhotoVote> {
  static const gold = Color(0xFFE7C77D);
  Map<String, dynamic>? data;
  bool loading = true;
  bool voting = false;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    if (voting) return;
    if (mounted) setState(() { loading = true; failed = false; });
    try {
      final result = await widget.api.status();
      if (mounted) setState(() => data = result);
    } catch (_) {
      if (mounted) setState(() { failed = true; data = null; });
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _join() async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => const RoyalClubMembershipPage()));
    if (mounted) await _refresh();
  }

  Future<void> _vote(Map photo) async {
    if (voting || data?['my_vote'] != null || data?['eligible'] != true) return;
    final id = photo['id'] as String;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0D3022),
        title: const Text('ثبت رأی نهایی', textDirection: TextDirection.rtl,
          style: TextStyle(color: gold)),
        content: Text('رأی شما برای «${photo['label']}» ثبت می‌شود. در هر هفته فقط یک رأی دارید.',
          textDirection: TextDirection.rtl),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('انصراف')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('ثبت رأی')),
        ],
      ),
    );
    if (ok != true || !mounted || voting) return;
    setState(() => voting = true);
    try {
      final result = await widget.api.vote(id);
      if (!mounted) return;
      setState(() => data = result);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
        result['my_vote'] == id ? 'رأی شما ثبت شد.' : 'پیش‌تر رأی این هفته را ثبت کرده‌اید.',
        textDirection: TextDirection.rtl)));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('ثبت رأی انجام نشد. اتصال و عضویت خود را بررسی کنید.',
            textDirection: TextDirection.rtl)));
      }
    } finally {
      if (mounted) { setState(() => voting = false); await _refresh(); }
    }
  }

  Widget _photo(Map photo) {
    final path = photo['path']?.toString() ?? '';
    return ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Image.network(widget.api.imageUrl(path), fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const ColoredBox(
            color: Color(0xFF061710),
            child: Center(child: Icon(Icons.image_not_supported_outlined, color: gold)))),
      ),
    );
  }

  Widget _candidate(Map photo) {
    final selected = data?['my_vote'] == photo['id'];
    final voted = data?['my_vote'] != null;
    final eligible = data?['eligible'] == true;
    final count = photo['votes'] ?? 0;
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: const Color(0xFF071C14),
        border: Border.all(color: selected ? gold : gold.withOpacity(.4))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _photo(photo),
        const SizedBox(height: 10),
        Text(photo['label']?.toString() ?? '', textDirection: TextDirection.rtl,
          textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
        Text('$count رأی', textDirection: TextDirection.rtl, textAlign: TextAlign.center,
          style: const TextStyle(color: gold, fontSize: 13)),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: ValueKey('rv:vote:${photo['id']}'),
          onPressed: !eligible || voted || voting ? null : () => _vote(photo),
          style: OutlinedButton.styleFrom(foregroundColor: gold, side: const BorderSide(color: gold)),
          icon: Icon(selected ? Icons.check_circle : Icons.how_to_vote_outlined),
          label: Text(selected ? 'رأی شما' : voted ? 'رأی‌گیری شما تکمیل شد' : 'انتخاب این عکس'),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photos = (data?['photos'] as List? ?? const []).whereType<Map>().toList();
    final winner = data?['previous_winner'];
    final eligible = data?['eligible'] == true;
    final ends = DateTime.tryParse(data?['ends_at']?.toString() ?? '');
    final remaining = ends?.difference(DateTime.now());
    final hours = remaining == null ? 0 : (remaining.inMinutes / 60).ceil().clamp(0, 168);
    return Container(
      key: const Key('rv:weekly-photo-vote'),
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 28),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: gold, width: 1.5),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF174A34), Color(0xFF02100B), Color(0xFF102E23)]),
        boxShadow: [BoxShadow(color: gold.withOpacity(.12), blurRadius: 22)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Icon(Icons.auto_awesome, color: gold),
          IconButton(tooltip: 'به‌روزرسانی رأی‌ها', onPressed: loading || voting ? null : _refresh,
            icon: const Icon(Icons.refresh, color: gold)),
        ]),
        const Icon(Icons.emoji_events_outlined, color: gold, size: 52),
        const SizedBox(height: 8),
        const Text('PHOTO OF THE WEEK', textAlign: TextAlign.center,
          style: TextStyle(color: gold, fontFamily: 'serif', fontSize: 22, letterSpacing: 1.1)),
        const Text('عکس برتر هفته', textAlign: TextAlign.center, textDirection: TextDirection.rtl,
          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        const Text('۵٬۰۰۰', textAlign: TextAlign.center,
          style: TextStyle(color: gold, fontSize: 42, fontWeight: FontWeight.w800)),
        const Text('RC TICKETS • جایزه برنده', textAlign: TextAlign.center,
          style: TextStyle(color: gold)),
        const SizedBox(height: 14),
        const Divider(color: Color(0xFF927542)),
        const Text('هر عضو، یک رأی در هفته؛ پایان جمعه ساعت ۲۴:۰۰ به وقت ایران.',
          textDirection: TextDirection.rtl, textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, height: 1.6)),
        if (ends != null) Text('حدود $hours ساعت تا پایان', textDirection: TextDirection.rtl,
          textAlign: TextAlign.center, style: const TextStyle(color: gold)),
        if (loading) const Padding(padding: EdgeInsets.all(18),
          child: Center(child: CircularProgressIndicator(color: gold)))
        else if (failed) const Padding(padding: EdgeInsets.symmetric(vertical: 14),
          child: Text('اتصال به رأی‌گیری برقرار نیست. دوباره تلاش کنید.',
            textDirection: TextDirection.rtl, textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70)))
        else ...[
          if (!eligible) TextButton.icon(onPressed: _join,
            style: TextButton.styleFrom(foregroundColor: gold),
            icon: const Icon(Icons.person_outline), label: const Text('عضویت تأییدشده برای رأی دادن')),
          if (photos.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 18),
            child: Text('هنوز عکس تأییدشده‌ای برای رأی‌گیری این هفته ثبت نشده است.',
              key: Key('rv:weekly-empty'), textDirection: TextDirection.rtl, textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, height: 1.6))),
          for (final photo in photos) _candidate(photo),
          if (eligible) ...[
            const SizedBox(height: 16),
            Text('موجودی کیف پول آنلاین: ${data?['wallet_tickets'] ?? 0} تیکت',
              textDirection: TextDirection.rtl, textAlign: TextAlign.center,
              style: const TextStyle(color: gold)),
            Text('جوایز دریافتی عکس هفته: ${data?['my_awards'] ?? 0} تیکت',
              textDirection: TextDirection.rtl, textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
          if (winner is Map) ...[
            const SizedBox(height: 20), const Divider(color: Color(0xFF927542)),
            const Text('برنده هفته گذشته', textDirection: TextDirection.rtl,
              textAlign: TextAlign.center, style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _photo(winner),
            const SizedBox(height: 10),
            Text('${winner['label']} • ${winner['votes']} رأی • ۵٬۰۰۰ تیکت',
              textDirection: TextDirection.rtl, textAlign: TextAlign.center, style: const TextStyle(color: gold)),
          ],
        ],
        const SizedBox(height: 8),
        const Text('انتشار عکس فقط با رضایت مهمان و تأیید مدیریت رویال ویلاژ.',
          textDirection: TextDirection.rtl, textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.6)),
      ]),
    );
  }
}
