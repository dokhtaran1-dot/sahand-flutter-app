import 'package:flutter/material.dart';
import 'royal_score_store.dart';

/// Confirms a repeat entry before debiting device-local entertainment tickets.
Future<bool> confirmRoyalGameEntry(BuildContext context, RoyalScoreGame game) async {
  try {
    final quote = await RoyalScoreStore.gameEntryQuote(game);
    if (!context.mounted) return false;
    if (quote.cost > 0) {
      final affordable = quote.balance >= quote.cost;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: const Color(0xFF08291D),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22),
              side: const BorderSide(color: Color(0xFFE6C482))),
            title: Text(affordable ? 'ورود به بازی' : 'موجودی تیکت کافی نیست',
              style: const TextStyle(color: Color(0xFFFFEBC4))),
            content: Text('هزینه ورود: ${quote.cost} تیکت RC\nموجودی: ${quote.balance} تیکت',
              style: const TextStyle(color: Colors.white, height: 1.8)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialog, false),
                child: Text(affordable ? 'انصراف' : 'بازگشت',
                  style: const TextStyle(color: Color(0xFFE6C482)))),
              if (affordable) FilledButton(
                onPressed: () => Navigator.pop(dialog, true),
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE6C482),
                  foregroundColor: const Color(0xFF08291D)),
                child: const Text('تأیید و شروع')),
            ],
          ),
        ),
      );
      if (!context.mounted || confirmed != true) return false;
    }
    final success = await RoyalScoreStore.claimGameEntry(game, quotedCost: quote.cost);
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('موجودی یا هزینه ورود تغییر کرده است. دوباره تلاش کنید.')));
    }
    return success;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('ثبت ورود انجام نشد. دوباره تلاش کنید.')));
    }
    return false;
  }
}
