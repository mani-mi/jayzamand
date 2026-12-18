import 'dart:math';
import 'package:flutter/material.dart';

import '../widgets/animations.dart';
import '../core.dart';
import '../models.dart';
import '../services/app_state.dart';
import '../services/billing.dart';

void toast(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

/// ثبت‌نام بدون کد تأیید؛ شماره فقط قالب‌بندی می‌شود و مالکیت آن تأیید نمی‌شود.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key, required this.state});
  final AppState state;
  @override
  State<SignupScreen> createState() => _SignupState();
}

class _SignupState extends State<SignupScreen> {
  final f = TextEditingController(), l = TextEditingController(), p = TextEditingController();
  String? err;
  Future<void> _go() async {
    final m = normalizeMobile(p.text);
    if (f.text.trim().length < 2 || l.text.trim().length < 2) return setState(() => err = 'نام و نام خانوادگی را وارد کنید');
    if (m == null) return setState(() => err = 'شماره موبایل معتبر نیست');
    await widget.state.register(f.text, l.text, m);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const SizedBox(height: 40),
            Text('ثبت‌نام', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFFFFE9A8))),
            const SizedBox(height: 20),
            TextField(controller: f, decoration: const InputDecoration(labelText: 'نام', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: l, decoration: const InputDecoration(labelText: 'نام خانوادگی', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(
                controller: p,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'شماره موبایل', border: OutlineInputBorder())),
            if (err != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err!, style: const TextStyle(color: Colors.red))),
            const SizedBox(height: 20),
            FilledButton(onPressed: _go, child: const Padding(padding: EdgeInsets.all(12), child: Text('ورود'))),
            const SizedBox(height: 12),
            Text('با ورود، ${faNum(kFreeStages)} مرحله اول رایگان است.', textAlign: TextAlign.center),
          ]),
        ),
      );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state, required this.bank, required this.billing});
  final AppState state;
  final QuestionBank bank;
  final BillingService billing;

  void _open(BuildContext c, Widget w) => Navigator.push(c, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final today = tehranDateKey(DateTime.now());
    final top = state.forDay(today);
    return Scaffold(
      appBar: AppBar(title: Text('سلام ${state.profile!.firstName}'), actions: [
        Center(child: Text('🪙 ${faNum(state.coins)}  ')),
        IconButton(icon: const Icon(Icons.settings), onPressed: () => _open(context, SettingsScreen(state: state))),
      ]),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Card(
            child: ListTile(
                title: const Text('برترین امروز'),
                subtitle: Text(top.isEmpty ? 'هنوز نتیجه‌ای ثبت نشده' : '${top.first.name} — ${faNum(top.first.score)} امتیاز'))),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () {
            if (!state.canStartCompetition) {
              toast(context, 'برای ورود به رقابت حداقل ${faNum(kLossPenalty)} سکه لازم است');
              _open(context, ShopScreen(state: state, billing: billing));
              return;
            }
            _open(context, GameScreen(state: state, bank: bank, billing: billing, competition: true));
          },
          child: const Padding(padding: EdgeInsets.all(14), child: Text('رقابت روزانه')),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
            onPressed: () => _open(context, GameScreen(state: state, bank: bank, billing: billing, competition: false)),
            child: const Padding(padding: EdgeInsets.all(14), child: Text('تمرین (با ابزار کمکی)'))),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () => _open(context, ShopScreen(state: state, billing: billing)), child: const Padding(padding: EdgeInsets.all(14), child: Text('خرید سکه'))),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () => _open(context, BoardScreen(state: state)), child: const Padding(padding: EdgeInsets.all(14), child: Text('رتبه‌بندی و برندگان'))),
      ]),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.state, required this.bank, required this.billing, required this.competition});
  final AppState state;
  final QuestionBank bank;
  final BillingService billing;
  final bool competition;
  @override
  State<GameScreen> createState() => _GameState();
}

class _GameState extends State<GameScreen> {
  final rnd = Random();
  late List<Question> order;
  int idx = 0, score = 0, totalMs = 0, left = kQuestionSeconds;
  late List<Question> options;
  final Set<String> removed = {};
  bool clear = false, over = false;
  bool busy = false; // جلوگیری از پاسخ دوباره هنگام نمایش بازخورد
  bool? fb; // بازخورد پاسخ: true درست، false غلط
  int tick = 0; // شمارنده‌ی هر سوال؛ تایمر با تغییر آن از نو شروع می‌شود
  final sw = Stopwatch();

  bool get comp => widget.competition;
  bool get isFree => comp && widget.state.freeStagesLeft > 0;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    order = [...widget.bank.all]..shuffle(rnd);
    idx = 0;
    score = 0;
    totalMs = 0;
    over = false;
    busy = false;
    _next(first: true);
  }

  void _next({bool first = false}) {
    if (!first) idx++;
    if (idx >= order.length) return _end('همه مراحل را تمام کردید!', lost: false);
    // قاعده (ب): بعد از تمام شدن مراحل رایگان، ادامه فقط با حداقل یک باخت سکه ممکن است.
    if (!first && comp && widget.state.freeStagesLeft == 0 && widget.state.coins < kLossPenalty) {
      return _end('برای ادامه حداقل ${faNum(kLossPenalty)} سکه لازم است', lost: false, trophy: false, needCoins: true);
    }
    options = widget.bank.optionsFor(order[idx], rnd);
    removed.clear();
    clear = false;
    left = kQuestionSeconds;
    sw..reset()..start();
    tick++;
    if (mounted) setState(() {});
  }

  Future<void> _answer(Question? a) async {
    if (over || busy) return;
    busy = true;
    sw.stop();
    totalMs += sw.elapsedMilliseconds;
    final ok = a?.id == order[idx].id;
    final wasFree = comp && widget.state.freeStagesLeft > 0; // قبل از مصرف، تا باخت مرحله رایگان جریمه نشود
    if (wasFree) await widget.state.consumeFreeStage();
    if (a != null && mounted) {
      setState(() => fb = ok);
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      fb = null;
    }
    busy = false;
    if (ok) {
      score++;
      _next();
    } else {
      await _end(a == null ? 'زمان تمام شد' : 'پاسخ اشتباه بود', lost: true, wasFree: wasFree);
    }
  }

  Future<void> _end(String why, {required bool lost, bool wasFree = false, bool trophy = true, bool needCoins = false}) async {
    over = true;
    var note = '';
    var penalized = false;
    if (comp) {
      await widget.state.recordEntry(score, totalMs);
      // کسر سکه فقط برای باخت در مرحله غیررایگان (ورود به این مرحله فقط با ≥۵ سکه ممکن است)
      if (lost && !wasFree) {
        await widget.state.applyLossPenalty();
        note = '\n${faNum(kLossPenalty)} سکه کسر شد.';
        penalized = true;
      }
    }
    if (!mounted) return;
    final again = !comp || widget.state.canStartCompetition;
    await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (c) => AlertDialog(
              title: Text(why),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                if (!lost && trophy) const TrophyReveal(child: Icon(Icons.emoji_events, size: 64, color: Color(0xFFE6B43C))),
                Text('امتیاز: ${faNum(score)}\n${needCoins ? 'برای ادامه سکه بخرید.' : 'دوباره از مرحله ۱ شروع می‌شود.'}$note', textAlign: TextAlign.center),
                if (penalized) FloatingDelta(text: '−${faNum(kLossPenalty)} سکه'),
              ]),
              actions: [
                TextButton(onPressed: () { Navigator.pop(c); Navigator.pop(context); }, child: const Text('خروج')),
                if (comp && !again)
                  FilledButton(
                      onPressed: () {
                        Navigator.pop(c);
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ShopScreen(state: widget.state, billing: widget.billing)));
                      },
                      child: const Text('خرید سکه')),
                if (again) FilledButton(onPressed: () { Navigator.pop(c); _restart(); }, child: const Text('دوباره')),
              ],
            ));
  }

  @override
  Widget build(BuildContext context) {
    final q = order[idx];
    final img = clear && q.clearImage != null ? q.clearImage! : q.image;
    return Scaffold(
      backgroundColor: const Color(0xFF0B1638),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1638),
        title: Text('مرحله ${faNum(idx + 1)}${isFree ? ' (رایگان)' : ''}'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            // قاب طلایی عکس
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF050C1E),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE6B43C), width: 4),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: AnswerFeedback(
                    state: fb,
                    child: BlurReveal(key: ValueKey('$idx-$clear'), child: Image.asset(img, fit: BoxFit.cover, width: double.infinity)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TimerRing(running: !over, resetKey: tick, onTimeout: () => _answer(null)),
            const SizedBox(height: 8),
            // ۴ مدال طلایی: ۲×۲
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 16,
              childAspectRatio: 0.9,
              children: [
                for (var i = 0; i < options.length; i++)
                  _Medallion(
                    index: i,
                    label: options[i].title,
                    enabled: !removed.contains(options[i].id) && !over && !busy,
                    onTap: () => _answer(options[i]),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (!comp)
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: () async {
                  if (q.clearImage != null && await widget.state.spendCoins(kRevealCost)) setState(() => clear = true); else if (mounted) toast(context, 'سکه کافی نیست');
                }, child: Text('شفاف (${faNum(kRevealCost)} سکه)'))),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton(onPressed: () async {
                  if (await widget.state.spendCoins(kRemoveTwoCost)) {
                    setState(() => removed.addAll((options.where((o) => o.id != q.id).toList()..shuffle(rnd)).take(2).map((e) => e.id)));
                  } else if (mounted) toast(context, 'سکه کافی نیست');
                }, child: Text('حذف دو گزینه (${faNum(kRemoveTwoCost)})'))),
              ]),
          ]),
        ),
      ),
    );
  }
}

/// مدال طلایی یک گزینه. تصویر فقط قاب است؛ متن را Flutter می‌کشد.
class _Medallion extends StatelessWidget {
  const _Medallion({required this.index, required this.label, required this.enabled, required this.onTap});
  final int index;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final asset = 'assets/ui/options/opt_${String.fromCharCode(97 + index)}.webp';
    return Opacity(
      opacity: enabled ? 1 : 0.25,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled ? onTap : null,
        child: Stack(alignment: Alignment.center, children: [
          Image.asset(asset, fit: BoxFit.contain),
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 30, 30, 30),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFFFE9A8), fontWeight: FontWeight.bold, fontSize: 20)),
            ),
          ),
        ]),
      ),
    );
  }
}

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key, required this.state, required this.billing});
  final AppState state;
  final BillingService billing;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('خرید سکه')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          for (final p in coinPackages)
            Card(
              child: ListTile(
                title: Text('${faNum(p.coins)} سکه'),
                subtitle: Text('${faNum(p.priceToman)} تومان'),
                trailing: FilledButton(
                  child: const Text('خرید'),
                  onPressed: () async {
                    final r = await billing.purchase(p.sku);
                    if (r.status == PurchaseStatus.success) {
                      await state.addCoins(p.coins);
                      if (context.mounted) toast(context, '${faNum(p.coins)} سکه اضافه شد');
                    } else if (context.mounted) {
                      toast(context, r.message ?? 'خرید انجام نشد');
                    }
                  },
                ),
              ),
            ),
          const Text('خرید سکه روی رتبه‌بندی تأثیری ندارد.', textAlign: TextAlign.center),
        ]),
      );
}

class BoardScreen extends StatelessWidget {
  const BoardScreen({super.key, required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) {
    final today = state.forDay(tehranDateKey(DateTime.now()));
    final w = state.winners;
    return Scaffold(
      appBar: AppBar(title: const Text('رتبه‌بندی')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('امروز (جایزه ۳ / ۲ / ۱ میلیون تومان)', style: TextStyle(fontWeight: FontWeight.bold)),
        for (var i = 0; i < today.length && i < 10; i++)
          ListTile(leading: Text(faNum(i + 1)), title: Text(today[i].name), subtitle: Text('${faNum(today[i].score)} امتیاز • ${(today[i].elapsedMs / 1000).toStringAsFixed(1)} ثانیه')),
        const Divider(),
        const Text('برندگان روزهای قبل', style: TextStyle(fontWeight: FontWeight.bold)),
        for (final e in w) ListTile(title: Text(e.name), subtitle: Text(e.day), trailing: Text(faNum(e.score))),
      ]),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.state});
  final AppState state;
  @override
  State<SettingsScreen> createState() => _SettingsState();
}

class _SettingsState extends State<SettingsScreen> {
  late final iban = TextEditingController(text: widget.state.ibanNumber);
  late final holder = TextEditingController(text: widget.state.ibanHolder);
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('تنظیمات')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text('${widget.state.profile!.fullName} • ${widget.state.profile!.phone}'),
          const SizedBox(height: 16),
          TextField(controller: iban, textDirection: TextDirection.ltr, decoration: const InputDecoration(labelText: 'شماره شبا (IR…)', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: holder, decoration: const InputDecoration(labelText: 'نام صاحب کارت', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          FilledButton(
              onPressed: () async {
                final e = await widget.state.saveIban(iban.text, holder.text);
                if (context.mounted) toast(context, e ?? 'ذخیره شد');
              },
              child: const Text('ذخیره')),
        ]),
      );
}
