import 'package:flutter/material.dart';

const ink = Color(0xFF202B49);
const violet = Color(0xFF6857D9);

/// قوانین بازی (همه‌جا از همین ثابت‌ها استفاده شود).
const int kQuestionSeconds = 10;
const int kFreeStages = 3; // سه مرحله رایگان اولین ورود
const int kLossPenalty = 5; // کسر سکه در هر باخت
const int kRevealCost = 3; // فقط تمرین
const int kRemoveTwoCost = 2; // فقط تمرین

/// بسته‌های سکه. sku باید با شناسه محصول در پنل مایکت یکی باشد.
class CoinPackage {
  const CoinPackage(this.sku, this.coins, this.priceToman);
  final String sku;
  final int coins, priceToman;
}

const coinPackages = <CoinPackage>[
  CoinPackage('coins_50', 50, 225000),
  CoinPackage('coins_100', 100, 400000),
  CoinPackage('coins_200', 200, 600000),
];

/// تاریخ روز تهران (UTC+03:30 ثابت).
String tehranDateKey(DateTime instant) {
  final l = instant.toUtc().add(const Duration(hours: 3, minutes: 30));
  return '${l.year.toString().padLeft(4, '0')}-${l.month.toString().padLeft(2, '0')}-${l.day.toString().padLeft(2, '0')}';
}

String normalizeDigits(String s) {
  final b = StringBuffer();
  for (final u in s.runes) {
    if (u >= 0x06F0 && u <= 0x06F9) {
      b.writeCharCode(u - 0x06F0 + 48);
    } else if (u >= 0x0660 && u <= 0x0669) {
      b.writeCharCode(u - 0x0660 + 48);
    } else {
      b.writeCharCode(u);
    }
  }
  return b.toString();
}

/// موبایل ایران؛ خروجی نرمال‌شده 09xxxxxxxxx یا null.
String? normalizeMobile(String input) {
  var s = normalizeDigits(input).replaceAll(RegExp(r'[\s-]'), '');
  if (s.startsWith('+98')) s = '0${s.substring(3)}';
  if (s.startsWith('0098')) s = '0${s.substring(4)}';
  if (s.startsWith('98') && s.length == 12) s = '0${s.substring(2)}';
  return RegExp(r'^09\d{9}$').hasMatch(s) ? s : null;
}

String normalizeSheba(String input) {
  final s = normalizeDigits(input).replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
  return s.startsWith('IR') ? s : 'IR$s';
}

/// اعتبارسنجی شبا (IR + ۲۴ رقم + چک‌سام mod 97).
bool isValidSheba(String input) {
  final full = normalizeSheba(input);
  if (!RegExp(r'^IR\d{24}$').hasMatch(full)) return false;
  final r = '${full.substring(4)}1827${full.substring(2, 4)}';
  var rem = 0;
  for (final c in r.codeUnits) {
    rem = (rem * 10 + (c - 48)) % 97;
  }
  return rem == 1;
}

String faNum(int n) {
  const d = '۰۱۲۳۴۵۶۷۸۹';
  final s = n.toString();
  final withSep = s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '٬');
  return withSep.split('').map((c) => RegExp(r'\d').hasMatch(c) ? d[int.parse(c)] : c).join();
}
