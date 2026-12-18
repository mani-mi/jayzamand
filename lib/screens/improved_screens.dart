import 'package:flutter/material.dart';

/// 🎨 بهبود شده‌ی صفحات بازی با رنگ‌های جدید و انیمیشن‌ها
/// Updated Game Screens with improved UI/UX

class ImprovedHomeScreen extends StatefulWidget {
  const ImprovedHomeScreen({super.key});

  @override
  State<ImprovedHomeScreen> createState() => _ImprovedHomeScreenState();
}

class _ImprovedHomeScreenState extends State<ImprovedHomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF1a1a2e),
              const Color(0xFF16213e),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Header with Title
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                child: Column(
                  children: [
                    Text(
                      '🎯 جوایز میلیونی',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFFFD700),
                        shadows: [
                          Shadow(
                            color: const Color(0xFFFFD700).withOpacity(0.5),
                            blurRadius: 20,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'بازی تخمین تصاویر و برنده شدن',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),

              // Stats Container
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF0f3460),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: const Color(0xFFFFD700), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFD700).withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatBox('رتبه', '🏆', '127', const Color(0xFFFFD700)),
                    Container(
                      width: 1,
                      height: 60,
                      color: Colors.white10,
                    ),
                    _buildStatBox('امتیاز', '⭐', '5,420', const Color(0xFF00D4FF)),
                    Container(
                      width: 1,
                      height: 60,
                      color: Colors.white10,
                    ),
                    _buildStatBox('سطح', '🎪', '12', const Color(0xFF00FF88)),
                  ],
                ),
              ),

              // Action Buttons
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    // Play Button with Pulse Animation
                    ScaleTransition(
                      scale: _pulseAnimation,
                      child: Container(
                        width: double.infinity,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                          ),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFFD700).withOpacity(0.5),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {},
                            borderRadius: BorderRadius.circular(15),
                            child: Center(
                              child: Text(
                                '▶ شروع بازی',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1a1a2e),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    // Leaderboard Button
                    Container(
                      width: double.infinity,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0f3460),
                        border: Border.all(color: const Color(0xFF00D4FF), width: 2),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00D4FF).withOpacity(0.2),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {},
                          borderRadius: BorderRadius.circular(12),
                          child: Center(
                            child: Text(
                              '📊 جدول رتبه‌بندی',
                              style: TextStyle(
                                fontSize: 18,
                                color: const Color(0xFF00D4FF),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Footer Navigation
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Colors.white10,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildFooterIcon('👤', 'پروفایل'),
                    _buildFooterIcon('💰', 'جوایز'),
                    _buildFooterIcon('⚙️', 'تنظیمات'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatBox(String label, String icon, String value, Color color) {
    return Column(
      children: [
        Text(
          icon,
          style: const TextStyle(fontSize: 32),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
          textDirection: TextDirection.rtl,
        ),
      ],
    );
  }

  Widget _buildFooterIcon(String icon, String label) {
    return Column(
      children: [
        Text(
          icon,
          style: const TextStyle(fontSize: 28),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}

// ============= IMPROVED GAME SCREEN =============

class ImprovedGameScreen extends StatefulWidget {
  const ImprovedGameScreen({super.key});

  @override
  State<ImprovedGameScreen> createState() => _ImprovedGameScreenState();
}

class _ImprovedGameScreenState extends State<ImprovedGameScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _timerController;
  int _secondsLeft = 7;
  int _currentQuestion = 7;
  int _totalQuestions = 10;
  int _currentScore = 1240;

  @override
  void initState() {
    super.initState();
    _timerController = AnimationController(
      duration: const Duration(seconds: 7),
      vsync: this,
    );

    // Simulate timer
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        _timerController.forward();
      }
    });

    _timerController.addListener(() {
      if (mounted) {
        setState(() {
          _secondsLeft = (7 - (_timerController.value * 7)).ceil();
        });
      }
    });
  }

  @override
  void dispose() {
    _timerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF1a1a2e),
              const Color(0xFF16213e),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                decoration: BoxDecoration(
                  color: const Color(0xFF0f3460),
                  border: Border(
                    bottom: BorderSide(
                      color: const Color(0xFFFFD700),
                      width: 2,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Timer
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _secondsLeft <= 3
                            ? const Color(0xFFFF4444).withOpacity(0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _secondsLeft <= 3
                              ? const Color(0xFFFF4444)
                              : Colors.transparent,
                        ),
                      ),
                      child: Text(
                        '⏱️ $_secondsLeft ثانیه',
                        style: TextStyle(
                          fontSize: 18,
                          color: _secondsLeft <= 3
                              ? const Color(0xFFFF4444)
                              : const Color(0xFFFFD700),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    // Level
                    Text(
                      'سطح 3',
                      style: TextStyle(
                        fontSize: 16,
                        color: const Color(0xFF00D4FF),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    // Score
                    Text(
                      '⭐ $_currentScore',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Color(0xFFFFD700),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Question Number
                    Text(
                      'سؤال $_currentQuestion از $_totalQuestions',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white60,
                      ),
                      textDirection: TextDirection.rtl,
                    ),

                    const SizedBox(height: 15),

                    // Image Container
                    Container(
                      height: 350,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFFFD700),
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFD700).withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF0f3460),
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_outlined,
                                size: 80,
                                color: const Color(0xFFFFD700),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'تصویر بازی',
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Question Text
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'این تصویر نشان‌دهنده‌ی چه چیزی است؟',
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Answer Options
                    _buildAnswerButton('🍎', 'سیب', isCorrect: true),
                    const SizedBox(height: 12),
                    _buildAnswerButton('🍊', 'نارنجی', isCorrect: false),
                    const SizedBox(height: 12),
                    _buildAnswerButton('🍌', 'موز', isCorrect: false),
                    const SizedBox(height: 12),
                    _buildAnswerButton('🍇', 'انگور', isCorrect: false),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerButton(String emoji, String text,
      {bool isCorrect = false}) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: const Color(0xFF0f3460),
        border: Border.all(
          color: isCorrect ? const Color(0xFF00FF88) : const Color(0xFF00D4FF),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (isCorrect ? const Color(0xFF00FF88) : const Color(0xFF00D4FF))
                .withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 20),
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ),
              if (isCorrect)
                const Padding(
                  padding: EdgeInsets.only(left: 20),
                  child: Icon(
                    Icons.check_circle,
                    color: Color(0xFF00FF88),
                    size: 24,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
