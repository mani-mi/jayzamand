import 'package:flutter/material.dart';
import 'dart:io';
import 'package:path/path.dart' as path;

/// UI Showcase with Real Generated Images
/// واسطه‌ی تمام صفحات با تصاویر واقعی تولید شده
class UIWithRealImages extends StatefulWidget {
  @override
  State<UIWithRealImages> createState() => _UIWithRealImagesState();
}

class _UIWithRealImagesState extends State<UIWithRealImages>
    with TickerProviderStateMixin {
  late List<String> imageFiles;
  late AnimationController _pulseController;
  late AnimationController _timerController;
  int _currentImageIndex = 0;
  int _timerSeconds = 10;
  bool _showResult = false;
  String _selectedAnswer = '';

  @override
  void initState() {
    super.initState();
    _loadImageFiles();
    _setupAnimations();
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _timerController = AnimationController(
      duration: Duration(seconds: 10),
      vsync: this,
    );
  }

  void _loadImageFiles() {
    // بارگذاری تمام عکس‌های تولید شده
    final imageDir = Directory('/mnt/data');
    imageFiles = imageDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.contains('image_gen_') && f.path.endsWith('.webp'))
        .map((f) => f.path)
        .toList();
    imageFiles.sort();
    print('✅ ${imageFiles.length} عکس بارگذاری شد');
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _timerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text('🎨 UI with Real Images'),
          bottom: TabBar(
            tabs: [
              Tab(text: '🏠 صفحه‌خانه'),
              Tab(text: '🎮 بازی'),
              Tab(text: '✅ نتیجه'),
              Tab(text: '📊 رتبه'),
              Tab(text: '👤 حساب'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildHomeScreen(),
            _buildGameScreen(),
            _buildResultScreen(),
            _buildLeaderboardScreen(),
            _buildAccountScreen(),
          ],
        ),
      ),
    );
  }

  // ========== HOME SCREEN ==========
  Widget _buildHomeScreen() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1a1a2e),
            Color(0xFF16213e),
          ],
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Header with branding
            Padding(
              padding: EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              child: Column(
                children: [
                  Text(
                    '🎯 جوایز میلیونی',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFD700),
                      shadows: [
                        Shadow(
                          blurRadius: 10,
                          color: Color(0xFFFFD700).withOpacity(0.5),
                          offset: Offset(0, 0),
                        ),
                      ],
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                  SizedBox(height: 10),
                  Text(
                    '1000 تصویر جذاب • تخمین بزن و برنده شو',
                    style: TextStyle(
                      fontSize: 18,
                      color: Color(0xFF00D4FF),
                      fontWeight: FontWeight.w500,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ),
            ),

            // Stats boxes
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _buildStatBox('🏆', 'رتبه', '127', Color(0xFFFFD700)),
                  SizedBox(width: 15),
                  _buildStatBox('⭐', 'امتیاز', '5,420', Color(0xFF00D4FF)),
                  SizedBox(width: 15),
                  _buildStatBox('🎪', 'سطح', '12', Color(0xFF00FF88)),
                ],
              ),
            ),

            SizedBox(height: 40),

            // Play button with pulse animation
            ScaleTransition(
              scale: Tween(begin: 0.95, end: 1.05).animate(
                CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
              ),
              child: GestureDetector(
                onTap: () => print('شروع بازی'),
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 40),
                  padding: EdgeInsets.symmetric(vertical: 20, horizontal: 40),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFFFD700).withOpacity(0.5),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '▶ شروع بازی',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1a1a2e),
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 30),

            // Secondary button
            GestureDetector(
              onTap: () => print('جدول رتبه‌بندی'),
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 40),
                padding: EdgeInsets.symmetric(vertical: 16, horizontal: 30),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Color(0xFF00D4FF), width: 2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '📊 جدول رتبه‌بندی',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF00D4FF),
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 50),

            // Footer navigation
            Container(
              padding: EdgeInsets.symmetric(vertical: 30),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFFFFD700).withOpacity(0.3)),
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
    );
  }

  // ========== GAME SCREEN ==========
  Widget _buildGameScreen() {
    final imageFile = imageFiles.isNotEmpty
        ? imageFiles[_currentImageIndex % imageFiles.length]
        : null;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1a1a2e),
            Color(0xFF16213e),
          ],
        ),
      ),
      child: Column(
        children: [
          // Top bar with timer and score
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Color(0xFF0f3460),
              border: Border(
                bottom: BorderSide(color: Color(0xFFFFD700), width: 2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Timer
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _timerSeconds <= 3
                          ? Color(0xFFFF4444)
                          : Color(0xFFFFD700),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '⏱️ ${_timerSeconds}ث',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _timerSeconds <= 3
                          ? Color(0xFFFF4444)
                          : Color(0xFFFFD700),
                    ),
                  ),
                ),

                // Score
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    border: Border.all(color: Color(0xFF00D4FF), width: 2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '⭐ 1,240',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00D4FF),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20),

          // Question counter
          Text(
            'سؤال 7 از 10',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white70,
            ),
            textDirection: TextDirection.rtl,
          ),

          SizedBox(height: 20),

          // Image container
          Container(
            margin: EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              border: Border.all(color: Color(0xFFFFD700), width: 3),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFFFFD700).withOpacity(0.3),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: imageFile != null
                  ? Image.file(
                      File(imageFile),
                      width: double.infinity,
                      height: 350,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 350,
                        color: Color(0xFF0f3460),
                        child: Icon(Icons.image_not_supported,
                            size: 80, color: Colors.white30),
                      ),
                    )
                  : Container(
                      height: 350,
                      color: Color(0xFF0f3460),
                      child: Icon(Icons.image, size: 80, color: Colors.white30),
                    ),
            ),
          ),

          SizedBox(height: 20),

          // Question text
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'این تصویر نشان‌دهنده‌ی چه است؟',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
            ),
          ),

          SizedBox(height: 20),

          // Answer buttons
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              children: [
                _buildAnswerButton('🍎 سیب', true),
                SizedBox(height: 12),
                _buildAnswerButton('🍊 نارنجی', false),
                SizedBox(height: 12),
                _buildAnswerButton('🍌 موز', false),
                SizedBox(height: 12),
                _buildAnswerButton('🍇 انگور', false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========== RESULT SCREEN ==========
  Widget _buildResultScreen() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1a1a2e),
            Color(0xFF16213e),
          ],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Result container
                Container(
                  padding: EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: Color(0xFF0f3460),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Color(0xFF00FF88), width: 2),
                  ),
                  child: Column(
                    children: [
                      // Result title
                      Text(
                        '✅ درست است!',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00FF88),
                        ),
                      ),

                      SizedBox(height: 30),

                      // Points
                      Text(
                        '+450 امتیاز',
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFFD700),
                          shadows: [
                            Shadow(
                              blurRadius: 10,
                              color: Color(0xFFFFD700).withOpacity(0.5),
                              offset: Offset(0, 0),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 25),

                      // Score breakdown
                      Text(
                        'تفکیک امتیازات:',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white70,
                        ),
                        textDirection: TextDirection.rtl,
                      ),

                      SizedBox(height: 15),

                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 15,
                        runSpacing: 10,
                        children: [
                          Text('✓ پایه: +100',
                              style: TextStyle(
                                  fontSize: 16, color: Color(0xFF00D4FF))),
                          Text('✓ سرعت: +150',
                              style: TextStyle(
                                  fontSize: 16, color: Color(0xFF00D4FF))),
                          Text('✓ سری: +200',
                              style: TextStyle(
                                  fontSize: 16, color: Color(0xFF00D4FF))),
                        ],
                      ),

                      SizedBox(height: 25),

                      // Streak
                      Container(
                        padding: EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Color(0xFF1a1a2e),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Color(0xFFFF4444), width: 1),
                        ),
                        child: Text(
                          '🔥 سری: 7 صحیح متوالی!',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFFF4444),
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ),

                      SizedBox(height: 30),

                      // Next button
                      GestureDetector(
                        onTap: () => print('سؤال بعدی'),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 16, horizontal: 40),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFFFFD700),
                                Color(0xFFFFA500),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            '▶ سؤال بعدی',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1a1a2e),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ========== LEADERBOARD SCREEN ==========
  Widget _buildLeaderboardScreen() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1a1a2e),
            Color(0xFF16213e),
          ],
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Color(0xFF0f3460),
              border: Border(
                bottom: BorderSide(color: Color(0xFFFFD700), width: 2),
              ),
            ),
            child: Text(
              '📊 جدول رتبه‌بندی امروز',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFFD700),
              ),
              textDirection: TextDirection.rtl,
            ),
          ),

          SizedBox(height: 20),

          // Leaderboard items
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildLeaderboardItem(1, '🥇 علی ح.', '12,540', Color(0xFFFFD700)),
                _buildLeaderboardItem(
                    2, '🥈 فاطمه م.', '11,320', Colors.grey),
                _buildLeaderboardItem(
                    3, '🥉 محمد ع.', '10,850', Color(0xFFFFA500)),
                _buildLeaderboardItem(
                    4, '😊 شما', '8,420', Color(0xFF00D4FF)),
                _buildLeaderboardItem(
                    5, '👤 نسترن س.', '7,640', Colors.grey),
              ],
            ),
          ),

          SizedBox(height: 20),

          // Prizes info
          Container(
            margin: EdgeInsets.symmetric(horizontal: 20),
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Color(0xFF0f3460),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Color(0xFF00FF88), width: 2),
            ),
            child: Column(
              children: [
                Text(
                  '🎁 جوایز امروز',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00FF88),
                  ),
                  textDirection: TextDirection.rtl,
                ),
                SizedBox(height: 15),
                Text(
                  '1️⃣ 500,000 تومان  •  2️⃣ 300,000 تومان  •  3️⃣ 100,000 تومان',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.w600,
                  ),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          SizedBox(height: 30),
        ],
      ),
    );
  }

  // ========== ACCOUNT SCREEN ==========
  Widget _buildAccountScreen() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1a1a2e),
            Color(0xFF16213e),
          ],
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Profile header
            Container(
              padding: EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Color(0xFF0f3460),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFFFD700), width: 2),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Color(0xFFFFD700),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFFFFD700).withOpacity(0.5),
                          blurRadius: 15,
                        ),
                      ],
                    ),
                    child: Icon(Icons.person, size: 60, color: Color(0xFF1a1a2e)),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'علی حسینی',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Lv. 12 • سطح متوسط',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF00D4FF),
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ),
            ),

            SizedBox(height: 30),

            // Stats
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildAccountStat('📊 کل امتیاز', '125,420', Color(0xFF00D4FF)),
                  SizedBox(height: 15),
                  _buildAccountStat('🎮 بازی‌های انجام شده', '1,245', Color(0xFFFFD700)),
                  SizedBox(height: 15),
                  _buildAccountStat('✅ جواب‌های صحیح', '856', Color(0xFF00FF88)),
                  SizedBox(height: 15),
                  _buildAccountStat('🔥 بیشترین سری', '15', Color(0xFFFF4444)),
                ],
              ),
            ),

            SizedBox(height: 30),

            // Actions
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildMenuItemWithIcon('💳 روش پرداخت', '🔗'),
                  _buildMenuItemWithIcon('📋 تاریخچه', '📜'),
                  _buildMenuItemWithIcon('⚙️ تنظیمات', '🔧'),
                  _buildMenuItemWithIcon('📞 پشتیبانی', '☎️'),
                  _buildMenuItemWithIcon('🚪 خروج', '↩️'),
                ],
              ),
            ),

            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ========== Helper Widgets ==========

  Widget _buildStatBox(String icon, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        decoration: BoxDecoration(
          color: Color(0xFF0f3460),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          children: [
            Text(
              icon,
              style: TextStyle(fontSize: 28),
            ),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.white70),
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterIcon(String icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Color(0xFF0f3460),
            shape: BoxShape.circle,
            border: Border.all(color: Color(0xFFFFD700), width: 1),
          ),
          child: Text(icon, style: TextStyle(fontSize: 24)),
        ),
        SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Color(0xFFA0A0A0)),
          textDirection: TextDirection.rtl,
        ),
      ],
    );
  }

  Widget _buildAnswerButton(String text, bool isCorrect) {
    return GestureDetector(
      onTap: () => print('انتخاب: $text'),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCorrect ? Color(0xFF00FF88) : Color(0xFF00D4FF),
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              text,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isCorrect ? Color(0xFF00FF88) : Color(0xFF00D4FF),
              ),
              textDirection: TextDirection.rtl,
            ),
            if (isCorrect)
              Text('✓', style: TextStyle(fontSize: 24, color: Color(0xFF00FF88))),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardItem(
      int rank, String name, String score, Color color) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Color(0xFF0f3460),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: color),
            textDirection: TextDirection.rtl,
          ),
          Text(
            '⭐ $score',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountStat(String label, String value, Color color) {
    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Color(0xFF0f3460),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 16, color: Colors.white),
            textDirection: TextDirection.rtl,
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItemWithIcon(String label, String icon) {
    return GestureDetector(
      onTap: () => print(label),
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 10),
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Color(0xFF0f3460),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Color(0xFFFFD700).withOpacity(0.3), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 16, color: Colors.white),
              textDirection: TextDirection.rtl,
            ),
            Text(
              icon,
              style: TextStyle(fontSize: 20),
            ),
          ],
        ),
      ),
    );
  }
}
