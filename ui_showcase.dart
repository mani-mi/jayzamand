import 'package:flutter/material.dart';
import 'dart:io';

/// UI Showcase - تمام صفحات بازی با تصاویر واقعی
class UIShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        children: [
          _buildHomeScreenPreview(),
          Divider(height: 40),
          _buildGameScreenPreview(),
          Divider(height: 40),
          _buildResultScreenPreview(),
          Divider(height: 40),
          _buildLeaderboardPreview(),
          Divider(height: 40),
          _buildAccountScreenPreview(),
        ],
      ),
    );
  }

  // ========== HOME SCREEN ==========
  Widget _buildHomeScreenPreview() {
    return Container(
      height: 800,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1a1a2e), // Dark blue
            Color(0xFF16213e), // Darker blue
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Header
          Container(
            padding: EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            child: Column(
              children: [
                Text(
                  '🎯 جوایز میلیونی',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFD700), // Gold
                  ),
                  textDirection: TextDirection.rtl,
                ),
                SizedBox(height: 10),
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

          // Main Stats
          Container(
            margin: EdgeInsets.symmetric(horizontal: 20),
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Color(0xFF0f3460),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Color(0xFFFFD700), width: 2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatBox('رتبه', '🏆', '127', Color(0xFFFFD700)),
                _buildStatBox('امتیاز', '⭐', '5,420', Color(0xFF00D4FF)),
                _buildStatBox('سطح', '🎪', '12', Color(0xFF00FF88)),
              ],
            ),
          ),

          // Action Buttons
          Container(
            margin: EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // Play Button
                Container(
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                    ),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFFFD700).withOpacity(0.5),
                        blurRadius: 15,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '▶ شروع بازی',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1a1a2e),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                // Leaderboard Button
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Color(0xFF0f3460),
                    border: Border.all(color: Color(0xFF00D4FF), width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '📊 جدول رتبه‌بندی',
                      style: TextStyle(
                        fontSize: 18,
                        color: Color(0xFF00D4FF),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Footer
          Container(
            padding: EdgeInsets.all(20),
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
    );
  }

  Widget _buildStatBox(String label, String icon, String value, Color color) {
    return Column(
      children: [
        Text(
          icon,
          style: TextStyle(fontSize: 32),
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
          style: TextStyle(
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
          style: TextStyle(fontSize: 28),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  // ========== GAME SCREEN ==========
  Widget _buildGameScreenPreview() {
    return Container(
      height: 900,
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
          // Top Bar
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: BoxDecoration(
              color: Color(0xFF0f3460),
              border: Border(
                bottom: BorderSide(color: Color(0xFFFFD700), width: 2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '⏱️ 7 ثانیه',
                  style: TextStyle(
                    fontSize: 18,
                    color: Color(0xFFFF4444),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'سطح 3',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF00D4FF),
                  ),
                ),
                Text(
                  '⭐ 1,240',
                  style: TextStyle(
                    fontSize: 18,
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20),

          // Question Number
          Text(
            'سؤال 7 از 10',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white60,
            ),
          ),

          SizedBox(height: 15),

          // Large Image Container
          Container(
            margin: EdgeInsets.symmetric(horizontal: 20),
            height: 350,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Color(0xFFFFD700), width: 3),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFFFFD700).withOpacity(0.3),
                  blurRadius: 20,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFF0f3460),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.image_outlined,
                      size: 80,
                      color: Color(0xFFFFD700),
                    ),
                    SizedBox(height: 10),
                    Text(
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

          SizedBox(height: 25),

          // Question Text
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'این تصویر نشان‌دهنده‌ی چه چیزی است؟',
              style: TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
          ),

          SizedBox(height: 20),

          // Answer Options
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildAnswerButton('🍎', 'سیب', isCorrect: true),
                SizedBox(height: 12),
                _buildAnswerButton('🍊', 'نارنجی', isCorrect: false),
                SizedBox(height: 12),
                _buildAnswerButton('🍌', 'موز', isCorrect: false),
                SizedBox(height: 12),
                _buildAnswerButton('🍇', 'انگور', isCorrect: false),
              ],
            ),
          ),

          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildAnswerButton(String emoji, String text, {bool isCorrect = false}) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Color(0xFF0f3460),
        border: Border.all(
          color: isCorrect ? Color(0xFF00FF88) : Color(0xFF00D4FF),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (isCorrect ? Color(0xFF00FF88) : Color(0xFF00D4FF)).withOpacity(0.2),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Text(
              emoji,
              style: TextStyle(fontSize: 24),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              textDirection: TextDirection.rtl,
            ),
          ),
          if (isCorrect)
            Padding(
              padding: EdgeInsets.only(left: 20),
              child: Icon(Icons.check_circle, color: Color(0xFF00FF88), size: 24),
            ),
        ],
      ),
    );
  }

  // ========== RESULT SCREEN ==========
  Widget _buildResultScreenPreview() {
    return Container(
      height: 700,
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Result Icon - Correct
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Color(0xFF00FF88).withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: Color(0xFF00FF88), width: 3),
            ),
            child: Center(
              child: Icon(
                Icons.check_circle,
                size: 80,
                color: Color(0xFF00FF88),
              ),
            ),
          ),

          SizedBox(height: 30),

          // Result Text
          Text(
            '✨ درست است!',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00FF88),
            ),
          ),

          SizedBox(height: 20),

          // Points Earned
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Color(0xFF0f3460),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Color(0xFFFFD700), width: 2),
            ),
            child: Column(
              children: [
                Text(
                  'امتیازات به‌دست‌آمده',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white60,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  '+450',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFD700),
                  ),
                ),
                SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildBonusBox('پایه', '+100', Color(0xFF00D4FF)),
                    _buildBonusBox('سرعت', '+150', Color(0xFFFF6B6B)),
                    _buildBonusBox('سری', '+200', Color(0xFF00FF88)),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 30),

          // Streak Info
          Container(
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Color(0xFF0f3460).withOpacity(0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '🔥 سری: 7 صحیح متوالی',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFFFF6B6B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          SizedBox(height: 30),

          // Next Button
          Container(
            width: 200,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'سؤال بعدی →',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1a1a2e),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBonusBox(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.white60),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  // ========== LEADERBOARD SCREEN ==========
  Widget _buildLeaderboardPreview() {
    return Container(
      height: 700,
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
            padding: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            decoration: BoxDecoration(
              color: Color(0xFF0f3460),
              border: Border(
                bottom: BorderSide(color: Color(0xFFFFD700), width: 2),
              ),
            ),
            child: Center(
              child: Text(
                '📊 جدول رتبه‌بندی امروز',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFFD700),
                ),
              ),
            ),
          ),

          // Leaderboard Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(15),
              children: [
                _buildLeaderboardItem(1, '👤', 'علی ح.', 12540, isMe: false, place: 1),
                SizedBox(height: 10),
                _buildLeaderboardItem(2, '👤', 'فاطمه م.', 11320, isMe: false, place: 2),
                SizedBox(height: 10),
                _buildLeaderboardItem(3, '👤', 'محمد ع.', 10850, isMe: false, place: 3),
                SizedBox(height: 10),
                _buildLeaderboardItem(4, '😊', 'شما', 8420, isMe: true, place: 0),
                SizedBox(height: 10),
                _buildLeaderboardItem(5, '👤', 'نسترن س.', 7640, isMe: false, place: 0),
              ],
            ),
          ),

          // Prize Info
          Container(
            margin: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Color(0xFF0f3460),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Color(0xFFFFD700), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🏆 سه برنده امروز:',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.bold,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                SizedBox(height: 8),
                Text(
                  '1️⃣ 500,000 تومان  •  2️⃣ 300,000 تومان  •  3️⃣ 100,000 تومان',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardItem(int rank, String emoji, String name, int score,
      {bool isMe = false, int place = 0}) {
    final bgColor = rank <= 3
        ? (rank == 1 ? Color(0xFFFFD700) : (rank == 2 ? Color(0xFFC0C0C0) : Color(0xFFCD7F32)))
        : Color(0xFF0f3460);

    final textColor = rank <= 3 ? Color(0xFF1a1a2e) : Colors.white;

    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isMe ? Color(0xFF00D4FF).withOpacity(0.1) : bgColor,
        border: Border.all(
          color: isMe ? Color(0xFF00D4FF) : (rank <= 3 ? bgColor : Color(0xFF00D4FF).withOpacity(0.3)),
          width: isMe ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            emoji,
            style: TextStyle(fontSize: 24),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 16,
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Text(
            '$score ⭐',
            style: TextStyle(
              fontSize: 16,
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ========== ACCOUNT SCREEN ==========
  Widget _buildAccountScreenPreview() {
    return Container(
      height: 800,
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
          // Profile Header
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
                // Avatar
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Color(0xFFFFD700), width: 3),
                    color: Color(0xFF16213e),
                  ),
                  child: Center(
                    child: Text(
                      '👤',
                      style: TextStyle(fontSize: 50),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  'محمد احمدی',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  '+98912345678',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white60,
                  ),
                ),
              ],
            ),
          ),

          // Stats Row
          Container(
            margin: EdgeInsets.all(20),
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Color(0xFF0f3460),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildAccountStat('سطح', '12', Color(0xFF00FF88)),
                Container(height: 50, width: 1, color: Colors.white20),
                _buildAccountStat('تمام امتیاز', '45,230', Color(0xFFFFD700)),
                Container(height: 50, width: 1, color: Colors.white20),
                _buildAccountStat('جوایز', '1,250K', Color(0xFF00D4FF)),
              ],
            ),
          ),

          // Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildMenuItemWithIcon('💰', 'کیف پول و برداشت', Color(0xFFFFD700)),
                SizedBox(height: 10),
                _buildMenuItemWithIcon('🎯', 'تاریخچه‌ی بازی', Color(0xFF00D4FF)),
                SizedBox(height: 10),
                _buildMenuItemWithIcon('🛡️', 'امنیت حساب', Color(0xFF00FF88)),
                SizedBox(height: 10),
                _buildMenuItemWithIcon('📞', 'پشتیبانی', Color(0xFFFF6B6B)),
                SizedBox(height: 10),
                _buildMenuItemWithIcon('⚙️', 'تنظیمات', Color(0xFFA0A0FF)),
              ],
            ),
          ),

          // Logout Button
          Container(
            margin: EdgeInsets.all(20),
            width: double.infinity,
            height: 50,
            decoration: BoxDecoration(
              color: Color(0xFFFF4444).withOpacity(0.2),
              border: Border.all(color: Color(0xFFFF4444), width: 2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '🚪 خروج از حساب',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFFFF4444),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white60,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItemWithIcon(String icon, String label, Color color) {
    return Container(
      height: 55,
      padding: EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Color(0xFF0f3460),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            icon,
            style: TextStyle(fontSize: 24),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: 15),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Icon(Icons.arrow_forward_ios, color: color, size: 16),
        ],
      ),
    );
  }
}
