import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hads_tasvir/core.dart';
import 'package:hads_tasvir/services/app_state.dart';

Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.load();
}

void main() {
  test('register gives free stages once', () async {
    final s = await fresh();
    expect(await s.register('علی', 'رضایی', '09123456789'), isTrue);
    expect(s.freeStagesLeft, kFreeStages);
    expect(await s.register('x', 'y', '09120000000'), isFalse);
  });

  test('rule B: cannot compete without free stage or 5 coins', () async {
    final s = await fresh();
    await s.register('علی', 'رضایی', '09123456789');
    for (var i = 0; i < kFreeStages; i++) {
      await s.consumeFreeStage();
    }
    expect(s.freeStagesLeft, 0);
    expect(s.canStartCompetition, isFalse);
    await s.addCoins(kLossPenalty);
    expect(s.canStartCompetition, isTrue);
    await s.applyLossPenalty();
    expect(s.coins, 0);
    expect(s.canStartCompetition, isFalse);
  });

  test('penalty never goes negative', () async {
    final s = await fresh();
    await s.addCoins(3);
    await s.applyLossPenalty();
    expect(s.coins, 0);
  });

  test('ranking: score desc then time asc', () async {
    final s = await fresh();
    await s.register('علی', 'رضایی', '09123456789');
    await s.recordEntry(5, 9000);
    await s.recordEntry(7, 20000);
    await s.recordEntry(7, 15000);
    final t = s.forDay(tehranDateKey(DateTime.now()));
    expect(t.map((e) => [e.score, e.elapsedMs]).toList(), [[7, 15000], [7, 20000], [5, 9000]]);
  });
}
