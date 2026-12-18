import 'package:flutter_test/flutter_test.dart';
import 'package:hads_tasvir/core.dart';

void main() {
  test('mobile', () {
    expect(normalizeMobile('۰۹۱۲۳۴۵۶۷۸۹'), '09123456789');
    expect(normalizeMobile('+989123456789'), '09123456789');
    expect(normalizeMobile('0812'), isNull);
  });
  test('sheba', () {
    expect(isValidSheba('IR690120000000123456789012'), isTrue);
    expect(isValidSheba('IR000120000000123456789012'), isFalse);
  });
  test('tehran day', () {
    expect(tehranDateKey(DateTime.utc(2026, 1, 1, 20, 30)), '2026-01-02');
  });
  test('coin rule', () {
    expect(kLossPenalty, 5);
    expect(coinPackages.map((p) => p.coins).toList(), [50, 100, 200]);
  });
}
