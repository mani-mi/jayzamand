import 'dart:math';
import 'package:flutter/material.dart';

import '../widgets/animations.dart';
import '../core.dart';
import '../models.dart';
import '../services/app_state.dart';
import '../services/billing.dart';

void toast(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

/// نسخه بهبود یافته با پس‌زمینه‌های UI واقعی
class EnhancedSignupScreen extends StatefulWidget {
  const EnhancedSignupScreen({super.key, required this.state});
  final AppState state;
  @override
  State<EnhancedSignupScreen> createState() => _EnhancedSignupState();
}

class _EnhancedSignupState extends State<EnhancedSignupScreen> {
  final f = TextEditingController(), l = TextEditingController(), p = TextEditingController();
  String? err;
  
  Future<void> _go() async {
    final m = normalizeMobile(p.text);
    if (f.text.trim().length < 2 || l.text.trim().length < 2) {
      return setState(() => err = 'نام و نام خانوادگی را وارد کنید');
    }
    if (m == null) return setState(() => err = 'شماره موبایل معتبر نیست');
    await widget.state.register(f.text, l.text, m);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/ui/signup_background.webp'),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.3),
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
              child: ListView(padding: const EdgeInsets.all(24), children: [
                const SizedBox(height: 40),
                Text('ثبت‌نام',
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFFD700),
                        shadows: [
                          Shadow(
                            blurRadius: 10.0,
                            color: Colors.black.withOpacity(0.5),
                            offset: Offset(2, 2),
                          ),
                        ])),
                const SizedBox(height: 20),
                _buildTextField(f, 'نام', Icons.person),
                const SizedBox(height: 12),
                _buildTextField(l, 'نام خانوادگی', Icons.person_outline),
                const SizedBox(height: 12),
                _buildTextField(p, 'شماره موبایل', Icons.phone, TextInputType.phone),
                if (err != null)
                  Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(err!,
                          style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 14))),
                const SizedBox(height: 20),
                FilledButton(
                    onPressed: _go,
                    style: FilledButton.styleFrom(
                      backgroundColor: Color(0xFFFFD700),
                      foregroundColor: Color(0xFF0A1E3A),
                      padding: EdgeInsets.all(16),
                    ),
                    child: const Text('ورود', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                const SizedBox(height: 12),
                Text('با ورود، ${faNum(kFreeStages)} مرحله اول رایگان است.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
              ]),
            ),
          ),
        ),
      );

  Widget _buildTextField(TextEditingController controller, String label, IconData icon,
      [TextInputType? keyboardType]) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: Color(0xFFFFD700)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFFFFD700), width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFFFFD700).withOpacity(0.5), width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFFFFD700), width: 2),
        ),
      ),
    );
  }
}

class EnhancedHomeScreen extends StatelessWidget {
  const EnhancedHomeScreen(
      {super.key, required this.state, required this.bank, required this.billing});
  final AppState state;
  final QuestionBank bank;
  final BillingService billing;

  void _open(BuildContext c, Widget w) =>
      Navigator.push(c, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final today = tehranDateKey(DateTime.now());
    final top = state.forDay(today);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/ui/home_background.webp'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // AppBar سفارشی
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('سلام ${state.profile!.firstName}',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFFD700))),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Color(0xFFFFD700).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Color(0xFFFFD700), width: 2),
                      ),
                      child: Text('🪙 ${faNum(state.coins)}',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFFD700))),
                    ),
                    SizedBox(width: 8),
                    IconButton(
                        icon: Icon(Icons.settings, color: Color(0xFFFFD700)),
                        onPressed: () => _open(context,
                            EnhancedSettingsScreen(state: state))),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.6),
                      ],
                    ),
                  ),
                  child: ListView(padding: const EdgeInsets.all(20), children: [
                    _buildTopPlayerCard(top),
                    const SizedBox(height: 20),
                    _buildMainButton(
                      context,
                      icon: Icons.emoji_events,
                      label: 'رقابت روزانه',
                      color: Color(0xFFFFD700),
                      onPressed: () {
                        if (!state.canStartCompetition) {
                          toast(context,
                              'برای ورود به رقابت حداقل ${faNum(kLossPenalty)} سکه لازم است');
                          _open(context,
                              EnhancedShopScreen(state: state, billing: billing));
                          return;
                        }
                        _open(
                            context,
                            EnhancedGameScreen(
                                state: state,
                                bank: bank,
                                billing: billing,
                                competition: true));
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildMainButton(
                      context,
                      icon: Icons.psychology,
                      label: 'تمرین (با ابزار کمکی)',
                      color: Color(0xFF4A90E2),
                      outlined: true,
                      onPressed: () => _open(
                          context,
                          EnhancedGameScreen(
                              state: state,
                              bank: bank,
                              billing: billing,
                              competition: false)),
                    ),
                    const SizedBox(height: 12),
                    _buildMainButton(
                      context,
                      icon: Icons.shopping_cart,
                      label: 'خرید سکه',
                      color: Color(0xFF27AE60),
                      outlined: true,
                      onPressed: () =>
                          _open(context, EnhancedShopScreen(state: state, billing: billing)),
                    ),
                    const SizedBox(height: 12),
                    _buildMainButton(
                      context,
                      icon: Icons.leaderboard,
                      label: 'رتبه‌بندی و برندگان',
                      color: Color(0xFFE67E22),
                      outlined: true,
                      onPressed: () =>
                          _open(context, EnhancedBoardScreen(state: state)),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopPlayerCard(List<DayEntry> top) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xFFFFD700).withOpacity(0.5), width: 2),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.emoji_events, color: Color(0xFFFFD700), size: 28),
              SizedBox(width: 8),
              Text('برترین امروز',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFD700))),
            ],
          ),
          SizedBox(height: 8),
          Text(
              top.isEmpty
                  ? 'هنوز نتیجه‌ای ثبت نشده'
                  : '${top.first.name} — ${faNum(top.first.score)} امتیاز',
              style: TextStyle(fontSize: 16, color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildMainButton(BuildContext context,
      {required IconData icon,
      required String label,
      required Color color,
      bool outlined = false,
      required VoidCallback onPressed}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: outlined
          ? OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, color: color),
              label: Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color, width: 2),
                padding: EdgeInsets.all(16),
                backgroundColor: Colors.black.withOpacity(0.3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            )
          : FilledButton.icon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              style: FilledButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: EdgeInsets.all(16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
    );
  }
}

// صفحات دیگر به همین شکل...
class EnhancedGameScreen extends StatefulWidget {
  const EnhancedGameScreen(
      {super.key,
      required this.state,
      required this.bank,
      required this.billing,
      required this.competition});
  final AppState state;
  final QuestionBank bank;
  final BillingService billing;
  final bool competition;
  @override
  State<EnhancedGameScreen> createState() => _EnhancedGameState();
}

class _EnhancedGameState extends State<EnhancedGameScreen> {
  final rnd = Random();
  late List<Question> order;
  int idx = 0, score = 0, totalMs = 0, left = kQuestionSeconds;
  late List<Question> options;
  final Set<String> removed = {};
  bool clear = false, over = false;
  bool busy = false;
  bool? fb;
  int tick = 0;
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
    if (idx >= order.length) {
      return _end('همه مراحل را تمام کردید!', lost: false);
    }
    if (!first &&
        comp &&
        widget.state.freeStagesLeft == 0 &&
        widget.state.coins < kLossPenalty) {
      return _end('برای ادامه حداقل ${faNum(kLossPenalty)} سکه لازم است',
          lost: false, trophy: false, needCoins: true);
    }
    options = widget.bank.optionsFor(order[idx], rnd);
    removed.clear();
    clear = false;
    left = kQuestionSeconds;
    sw
      ..reset()
      ..start();
    tick++;
    if (mounted) setState(() {});
  }

  Future<void> _answer(Question? a) async {
    if (over || busy) return;
    busy = true;
    sw.stop();
    totalMs += sw.elapsedMilliseconds;
    final ok = a?.id == order[idx].id;
    final wasFree = comp && widget.state.freeStagesLeft > 0;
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
      await _end(a == null ? 'زمان تمام شد' : 'پاسخ اشتباه بود',
          lost: true, wasFree: wasFree);
    }
  }

  Future<void> _end(String why,
      {required bool lost,
      bool wasFree = false,
      bool trophy = true,
      bool needCoins = false}) async {
    over = true;
    var note = '';
    var penalized = false;
    if (comp) {
      await widget.state.recordEntry(score, totalMs);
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
                if (!lost && trophy)
                  const TrophyReveal(
                      child: Icon(Icons.emoji_events,
                          size: 64, color: Color(0xFFE6B43C))),
                Text(
                    'امتیاز: ${faNum(score)}\n${needCoins ? 'برای ادامه سکه بخرید.' : 'دوباره از مرحله ۱ شروع می‌شود.'}$note',
                    textAlign: TextAlign.center),
                if (penalized) FloatingDelta(text: '−${faNum(kLossPenalty)} سکه'),
              ]),
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.pop(c);
                      Navigator.pop(context);
                    },
                    child: const Text('خروج')),
                if (comp && !again)
                  FilledButton(
                      onPressed: () {
                        Navigator.pop(c);
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => EnhancedShopScreen(
                                    state: widget.state, billing: widget.billing)));
                      },
                      child: const Text('خرید سکه')),
                if (again)
                  FilledButton(
                      onPressed: () {
                        Navigator.pop(c);
                        _restart();
                      },
                      child: const Text('دوباره')),
              ],
            ));
  }

  @override
  Widget build(BuildContext context) {
    final q = order[idx];
    final img = clear && q.clearImage != null ? q.clearImage! : q.image;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/ui/game_background.webp'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.5),
                  Colors.black.withOpacity(0.7),
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                // Header
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Color(0xFFFFD700)),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        'مرحله ${faNum(idx + 1)}${isFree ? ' (رایگان)' : ''}',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFFD700)),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 8),
                // قاب طلایی عکس
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF050C1E),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE6B43C), width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFFE6B43C).withOpacity(0.5),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: AnswerFeedback(
                        state: fb,
                        child: BlurReveal(
                            key: ValueKey('$idx-$clear'),
                            child: Image.asset(img,
                                fit: BoxFit.cover, width: double.infinity)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TimerRing(
                    running: !over, resetKey: tick, onTimeout: () => _answer(null)),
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
                    Expanded(
                        child: OutlinedButton(
                            onPressed: () async {
                              if (q.clearImage != null &&
                                  await widget.state.spendCoins(kRevealCost)) {
                                setState(() => clear = true);
                              } else if (mounted) {
                                toast(context, 'سکه کافی نیست');
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Color(0xFFFFD700),
                              side: BorderSide(color: Color(0xFFFFD700)),
                            ),
                            child: Text('شفاف (${faNum(kRevealCost)} سکه)'))),
                    const SizedBox(width: 8),
                    Expanded(
                        child: OutlinedButton(
                            onPressed: () async {
                              if (await widget.state.spendCoins(kRemoveTwoCost)) {
                                final wrong = options
                                    .where((o) => o.id != order[idx].id)
                                    .toList()
                                  ..shuffle(rnd);
                                setState(() {
                                  for (var i = 0; i < 2 && i < wrong.length; i++) {
                                    removed.add(wrong[i].id);
                                  }
                                });
                              } else if (mounted) {
                                toast(context, 'سکه کافی نیست');
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Color(0xFFFFD700),
                              side: BorderSide(color: Color(0xFFFFD700)),
                            ),
                            child: Text('حذف ۲ گزینه (${faNum(kRemoveTwoCost)} سکه)'))),
                  ]),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Medallion extends StatelessWidget {
  const _Medallion(
      {required this.index,
      required this.label,
      required this.enabled,
      required this.onTap});
  final int index;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: enabled ? 1.0 : 0.3,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFD700),
                  Color(0xFFE6B43C),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Color(0xFFFFF4D1), width: 3),
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: Color(0xFFFFD700).withOpacity(0.5),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: Color(0xFF0A1E3A),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
}

// صفحات باقی‌مانده با UI جدید
class EnhancedBoardScreen extends StatelessWidget {
  const EnhancedBoardScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final today = tehranDateKey(DateTime.now());
    final entries = state.forDay(today);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/ui/leaderboard_background.webp'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Color(0xFFFFD700)),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        'رتبه‌بندی روزانه',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFFD700)),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.8),
                      ],
                    ),
                  ),
                  child: entries.isEmpty
                      ? Center(
                          child: Text('هنوز نتیجه‌ای ثبت نشده',
                              style: TextStyle(color: Colors.white70, fontSize: 16)))
                      : ListView.builder(
                          padding: EdgeInsets.all(16),
                          itemCount: entries.length,
                          itemBuilder: (context, i) => _buildLeaderboardItem(entries[i], i),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderboardItem(DayEntry entry, int index) {
    final isTop3 = index < 3;
    final medal = index == 0
        ? '🥇'
        : index == 1
            ? '🥈'
            : index == 2
                ? '🥉'
                : '';

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isTop3
            ? Color(0xFFFFD700).withOpacity(0.2)
            : Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isTop3 ? Color(0xFFFFD700) : Colors.white.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Color(0xFFFFD700).withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                medal.isEmpty ? faNum(index + 1) : medal,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFD700)),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.name,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                Text('امتیاز: ${faNum(entry.score)}',
                    style: TextStyle(fontSize: 14, color: Colors.white70)),
              ],
            ),
          ),
          if (isTop3)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Color(0xFFFFD700),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('برنده',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0A1E3A))),
            ),
        ],
      ),
    );
  }
}

class EnhancedShopScreen extends StatelessWidget {
  const EnhancedShopScreen({super.key, required this.state, required this.billing});
  final AppState state;
  final BillingService billing;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/ui/shop_background.webp'),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: Color(0xFFFFD700)),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          'فروشگاه سکه',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFFD700)),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text('فروشگاه در حال توسعه',
                        style: TextStyle(color: Colors.white70, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class EnhancedSettingsScreen extends StatelessWidget {
  const EnhancedSettingsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF0A1E3A),
                Color(0xFF050C1E),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: Color(0xFFFFD700)),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          'تنظیمات',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFFD700)),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.all(16),
                    children: [
                      _buildSettingItem(
                        icon: Icons.person,
                        title: 'نام',
                        value: state.profile?.firstName ?? '',
                      ),
                      _buildSettingItem(
                        icon: Icons.phone,
                        title: 'موبایل',
                        value: state.profile?.mobile ?? '',
                      ),
                      _buildSettingItem(
                        icon: Icons.monetization_on,
                        title: 'سکه‌ها',
                        value: faNum(state.coins),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _buildSettingItem(
      {required IconData icon, required String title, required String value}) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFFFFD700).withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: Color(0xFFFFD700)),
          SizedBox(width: 12),
          Expanded(
            child: Text(title,
                style: TextStyle(fontSize: 16, color: Colors.white70)),
          ),
          Text(value,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFFD700))),
        ],
      ),
    );
  }
}
