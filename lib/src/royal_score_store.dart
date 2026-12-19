import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../rc/rc_rules.dart' as rc;

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Local prototype score store. NOT a cross-device leaderboard or a basis
/// for awarding real prizes; production requires authenticated server writes
/// and server-side game result validation.
enum RoyalScoreGame { deal, crown, difference }

/// The preview uses device-local entertainment tickets only.
class RoyalEntryQuote {
  const RoyalEntryQuote({required this.cost, required this.balance});
  final int cost;
  final int balance;
}

class RoyalPlayerScore {
  const RoyalPlayerScore({
    required this.name,
    this.deal = 0,
    this.crown = 0,
    this.difference = 0,
    required this.firstPlayed,
  });

  final String name;
  final int deal;
  final int crown;
  final int difference;
  final int firstPlayed;

  int get total => deal + crown + difference;

  int pointsFor(RoyalScoreGame? game) {
    switch (game) {
      case RoyalScoreGame.deal:
        return deal;
      case RoyalScoreGame.crown:
        return crown;
      case RoyalScoreGame.difference:
        return difference;
      case null:
        return total;
    }
  }

  RoyalPlayerScore add(RoyalScoreGame game, int points) {
    switch (game) {
      case RoyalScoreGame.deal:
        return RoyalPlayerScore(name: name, deal: deal + points,
            crown: crown, difference: difference, firstPlayed: firstPlayed);
      case RoyalScoreGame.crown:
        return RoyalPlayerScore(name: name, deal: deal,
            crown: crown + points, difference: difference,
            firstPlayed: firstPlayed);
      case RoyalScoreGame.difference:
        return RoyalPlayerScore(name: name, deal: deal, crown: crown,
            difference: difference + points, firstPlayed: firstPlayed);
    }
  }

  factory RoyalPlayerScore.fromJson(Map<String, dynamic> value) =>
      RoyalPlayerScore(
        name: value['name'] is String ? value['name'] as String : '',
        deal: _nonnegative(value['deal']),
        crown: _nonnegative(value['crown']),
        difference: _nonnegative(value['difference']),
        firstPlayed: _nonnegative(value['firstPlayed']),
      );

  static int _nonnegative(dynamic number) {
    return number is int && number >= 0 ? number : 0;
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'deal': deal,
    'crown': crown,
    'difference': difference,
    'firstPlayed': firstPlayed,
  };
}

class RoyalScoreStore {
  RoyalScoreStore._();

  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static const _nameKey = 'rc_display_name_v1';
  static const _scoresKey = 'rc_local_scores_v1';
  static const _pendingKey = 'rc_pending_scores_v1';
  static const _ticketKey = 'rc_local_ticket_balance_v1';
  static const _earnedKey = 'rc_local_ticket_earned_v1';
  static const backendReady =
      bool.fromEnvironment('ROYAL_CLUB_BACKEND_READY', defaultValue: false);

  static SupabaseClient get _db => Supabase.instance.client;

  static RoyalPlayerScore _fromRemote(Map<String, dynamic> row) =>
      RoyalPlayerScore(
        name: (row['display_name'] ?? 'Royal Player').toString(),
        deal: RoyalPlayerScore._nonnegative(row['deal']),
        crown: RoyalPlayerScore._nonnegative(row['crown']),
        difference: RoyalPlayerScore._nonnegative(row['difference']),
        firstPlayed: DateTime.tryParse(
                    (row['first_played'] ?? '').toString())
                ?.millisecondsSinceEpoch ??
            0,
      );

  static Stream<List<RoyalPlayerScore>> liveTopTen(
      {RoyalScoreGame? game}) {
    if (!backendReady) {
      return Stream.fromFuture(topTen(game: game));
    }
    return _db
        .from('royal_club_scores')
        .stream(primaryKey: ['user_id'])
        .map((rows) {
          final scores = rows
              .map((row) => _fromRemote(Map<String, dynamic>.from(row)))
              .where((score) => score.pointsFor(game) > 0)
              .toList()
            ..sort((a, b) {
              final order =
                  b.pointsFor(game).compareTo(a.pointsFor(game));
              return order != 0
                  ? order
                  : a.firstPlayed.compareTo(b.firstPlayed);
            });
          return scores.take(10).toList(growable: false);
        });
  }

  // All local ticket credits and debits pass through one serialized queue.
  // This is NOT a server-side wallet and is not suitable for real prizes.
  static Future<void> _walletTail = Future<void>.value();

  static Future<T> _withWallet<T>(Future<T> Function() operation) {
    final result = _walletTail.then((_) => operation());
    _walletTail = result.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return result;
  }

  static String _entryKey(RoyalScoreGame game) => 'rc_first_play_used_v1_${game.name}';

  static int _repeatCost(RoyalScoreGame game) => rc.ticketCost(switch (game) {
    RoyalScoreGame.deal => rc.RcGame.deal,
    RoyalScoreGame.crown => rc.RcGame.crown,
    RoyalScoreGame.difference => rc.RcGame.difference,
  });

  static int _entryCost(SharedPreferences prefs, RoyalScoreGame game) =>
      (prefs.getBool(_entryKey(game)) ?? false) ? _repeatCost(game) : 0;

  static Future<RoyalEntryQuote> gameEntryQuote(RoyalScoreGame game) =>
      _withWallet(() async {
        final prefs = await SharedPreferences.getInstance();
        return RoyalEntryQuote(cost: _entryCost(prefs, game),
            balance: prefs.getInt(_ticketKey) ?? 0);
      });

  /// Called at the actual start of a new game, not when opening its lobby.
  /// A stale quote or insufficient balance is rejected with no debit.
  static Future<bool> claimGameEntry(RoyalScoreGame game,
      {required int quotedCost}) => _withWallet(() async {
    final prefs = await SharedPreferences.getInstance();
    final cost = _entryCost(prefs, game);
    if (quotedCost != cost) return false;
    if (cost == 0) {
      if (!await prefs.setBool(_entryKey(game), true)) return false;
    } else {
      final balance = prefs.getInt(_ticketKey) ?? 0;
      if (balance < cost) return false;
      if (!await prefs.setInt(_ticketKey, balance - cost)) return false;
    }
    revision.value += 1;
    return true;
  });

  // Prototype results stay on-device. Never overwrite them with a stale
  // server value, or promote unverified client points into the real wallet.
  static Future<int> ticketBalance() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_ticketKey) ?? 0;
  }
  static Future<int> lifetimeTickets() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_earnedKey) ?? 0;
  }

  static Stream<Map<String, int>> liveTicketStats() async* {
    while (true) {
      final balance = await ticketBalance();
      final lifetime = await lifetimeTickets();
      yield {'balance': balance, 'lifetime': lifetime};
      await Future<void>.delayed(const Duration(seconds: 2));
    }
  }

  static Future<void> _creditTickets(SharedPreferences prefs, int tickets) =>
    _withWallet(() async {
      if (tickets <= 0) return;
      await prefs.setInt(_ticketKey,
        (prefs.getInt(_ticketKey) ?? 0) + tickets);
      await prefs.setInt(_earnedKey,
        (prefs.getInt(_earnedKey) ?? 0) + tickets);
    });

  static Future<String?> displayName() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_nameKey)?.trim();
    return name == null || name.isEmpty ? null : name;
  }

  /// Display names are intentionally separate from phone numbers / real names.
  static Future<void> saveDisplayName(String proposedName) async {
    final name = proposedName.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.length < 2 || name.length > 30) {
      throw const FormatException('نام نمایشی باید بین ۲ تا ۳۰ کاراکتر باشد.');
    }
    final prefs = await SharedPreferences.getInstance();
    final previousName = prefs.getString(_nameKey)?.trim() ?? '';
    final players = _readPlayers(prefs);
    final previousKey = previousName.toLowerCase();
    final nextKey = name.toLowerCase();

    // Renaming updates the same player's entry, rather than creating a
    // second leaderboard identity when the display name changes.
    if (previousKey.isNotEmpty && previousKey != nextKey &&
        players.containsKey(previousKey)) {
      if (players.containsKey(nextKey)) {
        throw const FormatException('این نام در همین دستگاه ثبت شده است.');
      }
      final old = players.remove(previousKey)!;
      players[nextKey] = RoyalPlayerScore(
        name: name, deal: old.deal, crown: old.crown,
        difference: old.difference, firstPlayed: old.firstPlayed,
      );
    } else if (players.containsKey(nextKey)) {
      final old = players[nextKey]!;
      players[nextKey] = RoyalPlayerScore(
        name: name, deal: old.deal, crown: old.crown,
        difference: old.difference, firstPlayed: old.firstPlayed,
      );
    }
    final pending = _readPending(prefs);
    var entry = players[nextKey] ??
        RoyalPlayerScore(name: name,
            firstPlayed: DateTime.now().millisecondsSinceEpoch);
    for (final game in RoyalScoreGame.values) {
      final amount = pending[game.name] ?? 0;
      if (amount > 0) entry = entry.add(game, amount);
    }
    players[nextKey] = entry;
    await prefs.setString(_nameKey, name);
    await prefs.setString(_scoresKey,
        jsonEncode(players.values.map((p) => p.toJson()).toList()));
    await prefs.remove(_pendingKey);
    revision.value += 1;
  }

  /// Records only scores from completed rounds. The current app has no
  /// verified accounts or protected scoring endpoint.
  static Future<void> recordScore(RoyalScoreGame game, int points,
      {int tickets = 0}) async {
    if (points <= 0 || points > 1000000) return;
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_nameKey)?.trim() ?? '';
    if (name.isEmpty) {
      final pending = _readPending(prefs);
      pending[game.name] = (pending[game.name] ?? 0) + points;
      await prefs.setString(_pendingKey, jsonEncode(pending));
      await _creditTickets(prefs, tickets);
      revision.value += 1;
      return;
    }
    final players = _readPlayers(prefs);
    final key = name.toLowerCase();
    final previous = players[key] ??
        RoyalPlayerScore(name: name,
            firstPlayed: DateTime.now().millisecondsSinceEpoch);
    players[key] = previous.add(game, points);
    await prefs.setString(_scoresKey,
        jsonEncode(players.values.map((p) => p.toJson()).toList()));
    await _creditTickets(prefs, tickets);
    revision.value += 1;
  }

  static Future<List<RoyalPlayerScore>> topTen(
      {RoyalScoreGame? game}) async {
    final prefs = await SharedPreferences.getInstance();
    final records = _readPlayers(prefs).values
        .where((score) => score.pointsFor(game) > 0).toList()
      ..sort((a, b) {
        final order = b.pointsFor(game).compareTo(a.pointsFor(game));
        return order != 0
            ? order
            : a.firstPlayed.compareTo(b.firstPlayed);
      });
    return records.take(10).toList(growable: false);
  }

  static Map<String, RoyalPlayerScore> _readPlayers(
      SharedPreferences prefs) {
    final data = prefs.getString(_scoresKey);
    if (data == null) return {};
    try {
      final items = jsonDecode(data);
      if (items is! List) return {};
      final results = <String, RoyalPlayerScore>{};
      for (final item in items) {
        if (item is! Map<String, dynamic>) continue;
        final score = RoyalPlayerScore.fromJson(item);
        if (score.name.isNotEmpty) {
          results[score.name.toLowerCase()] = score;
        }
      }
      return results;
    } catch (_) {
      return {};
    }
  }

  static Map<String, int> _readPending(SharedPreferences prefs) {
    final data = prefs.getString(_pendingKey);
    if (data == null) return {};
    try {
      final value = jsonDecode(data);
      if (value is! Map<String, dynamic>) return {};
      return {
        for (final game in RoyalScoreGame.values)
          game.name: value[game.name] is int && value[game.name] >= 0
              ? value[game.name] as int : 0,
      };
    } catch (_) {
      return {};
    }
  }
}
