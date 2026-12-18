import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core.dart';
import '../models.dart';

/// وضعیت کاربر: پروفایل، سکه، مراحل رایگان، شبا و نتایج.
/// همه‌چیز محلی است؛ برای رتبه‌بندی مشترک و پرداخت جایزه باید به سرور وصل شود (docs/BACKEND.md).
class AppState extends ChangeNotifier {
  AppState._(this._p);
  final SharedPreferences _p;

  static const _kProfile = 'profile_v1', _kCoins = 'coins_v1', _kFree = 'free_left_v1';
  static const _kEntries = 'entries_v2', _kIban = 'iban_v1', _kHolder = 'iban_holder_v1';

  Profile? profile;
  int coins = 0, freeStagesLeft = 0;
  String ibanNumber = '', ibanHolder = '';
  final List<DailyEntry> entries = [];

  static Future<AppState> load([SharedPreferences? prefs]) async {
    final s = AppState._(prefs ?? await SharedPreferences.getInstance());
    final p = s._p;
    try {
      final raw = p.getString(_kProfile);
      if (raw != null) s.profile = Profile.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
      final e = p.getString(_kEntries);
      if (e != null) {
        for (final i in jsonDecode(e) as List) {
          s.entries.add(DailyEntry.fromJson(Map<String, dynamic>.from(i as Map)));
        }
      }
    } catch (_) {/* داده خراب نادیده گرفته می‌شود */}
    s.coins = p.getInt(_kCoins) ?? 0;
    s.freeStagesLeft = p.getInt(_kFree) ?? 0;
    s.ibanNumber = p.getString(_kIban) ?? '';
    s.ibanHolder = p.getString(_kHolder) ?? '';
    return s;
  }

  /// ثبت‌نام فقط یک بار؛ اگر قبلاً ثبت شده باشد false برمی‌گردد.
  Future<bool> register(String first, String last, String phone) async {
    if (profile != null) return false;
    final id = '${DateTime.now().microsecondsSinceEpoch}${Random().nextInt(99999)}';
    profile = Profile(id: id, firstName: first.trim(), lastName: last.trim(), phone: phone);
    freeStagesLeft = kFreeStages;
    await _p.setString(_kProfile, jsonEncode(profile!.toJson()));
    await _p.setInt(_kFree, freeStagesLeft);
    notifyListeners();
    return true;
  }

  /// قاعده (ب): شروع/ادامه رقابت فقط با مرحله رایگان باقی‌مانده یا حداقل سکهٔ یک باخت.
  bool get canStartCompetition => freeStagesLeft > 0 || coins >= kLossPenalty;

  Future<void> addCoins(int n) async {
    coins += n;
    await _p.setInt(_kCoins, coins);
    notifyListeners();
  }

  Future<bool> spendCoins(int n) async {
    if (coins < n) return false;
    coins -= n;
    await _p.setInt(_kCoins, coins);
    notifyListeners();
    return true;
  }

  Future<void> consumeFreeStage() async {
    if (freeStagesLeft <= 0) return;
    freeStagesLeft--;
    await _p.setInt(_kFree, freeStagesLeft);
    notifyListeners();
  }

  /// کسر ۵ سکه برای باخت (فقط در مرحله غیررایگان صدا زده شود).
  Future<void> applyLossPenalty() async {
    coins = max(0, coins - kLossPenalty);
    await _p.setInt(_kCoins, coins);
    notifyListeners();
  }

  Future<void> recordEntry(int score, int elapsedMs) async {
    entries.add(DailyEntry(
        day: tehranDateKey(DateTime.now()),
        name: profile?.fullName ?? '',
        score: score,
        elapsedMs: elapsedMs,
        at: DateTime.now().toUtc().toIso8601String()));
    if (entries.length > 1000) entries.removeRange(0, entries.length - 1000);
    await _p.setString(_kEntries, jsonEncode(entries.map((e) => e.toJson()).toList()));
    notifyListeners();
  }

  List<DailyEntry> forDay(String day) => entries.where((e) => e.day == day).toList()..sort(DailyEntry.compare);

  List<DailyEntry> get winners {
    final best = <String, DailyEntry>{};
    for (final e in entries) {
      final o = best[e.day];
      if (o == null || DailyEntry.compare(e, o) < 0) best[e.day] = e;
    }
    return best.values.toList()..sort((a, b) => b.day.compareTo(a.day));
  }

  /// null یعنی موفق، در غیر این صورت متن خطا.
  Future<String?> saveIban(String number, String holder) async {
    if (!isValidSheba(number)) return 'شماره شبا معتبر نیست (IR و ۲۴ رقم)';
    if (holder.trim().length < 3) return 'نام صاحب کارت را وارد کنید';
    ibanNumber = normalizeSheba(number);
    ibanHolder = holder.trim();
    await _p.setString(_kIban, ibanNumber);
    await _p.setString(_kHolder, ibanHolder);
    notifyListeners();
    return null;
  }
}
