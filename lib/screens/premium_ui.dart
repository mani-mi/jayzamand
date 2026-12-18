import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:ui' as ui;

// ============================================================================
// 🎨 سیستم رنگ‌های پریمیوم (Premium Color System)
// ============================================================================

class PremiumColors {
  // Primary Colors (آبی تیره + طلایی)
  static const Color darkBlue = Color(0xFF0A1E3A);
  static const Color darkBlueLite = Color(0xFF1A3A5A);
  static const Color gold = Color(0xFFFFD700);
  static const Color goldLight = Color(0xFFFFE55C);

  // Accent Colors (تاکید‌ها)
  static const Color accentCyan = Color(0xFF00D4FF);
  static const Color accentGreen = Color(0xFF00FF88);
  static const Color accentRed = Color(0xFFFF6B6B);
  static const Color accentOrange = Color(0xFFFFB800);

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGray = Color(0xFFE8E8E8);
  static const Color mediumGray = Color(0xFFB0B0B0);
  static const Color darkGray = Color(0xFF5A5A5A);
  static const Color charcoal = Color(0xFF2A2A2A);

  // Status Colors
  static const Color success = accentGreen;
  static const Color warning = accentOrange;
  static const Color danger = accentRed;
  static const Color info = accentCyan;
}

// ============================================================================
// 🎯 Typography (تایپوگرافی)
// ============================================================================

class PremiumTextStyles {
  // عنوان‌های بزرگ
  static const TextStyle titleLarge = TextStyle(
    fontFamily: 'Vazir',
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: PremiumColors.gold,
    letterSpacing: 0.5,
  );

  // عنوان‌های متوسط
  static const TextStyle titleMedium = TextStyle(
    fontFamily: 'Vazir',
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: PremiumColors.white,
    letterSpacing: 0.3,
  );

  // متن بزرگ
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'Vazir',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: PremiumColors.white,
  );

  // متن عادی
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Vazir',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: PremiumColors.lightGray,
  );

  // متن کوچک
  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Vazir',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: PremiumColors.mediumGray,
  );

  // لیبل‌ها
  static const TextStyle label = TextStyle(
    fontFamily: 'Vazir',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: PremiumColors.mediumGray,
    letterSpacing: 0.5,
  );

  // امتیاز (Monospace)
  static const TextStyle score = TextStyle(
    fontFamily: 'RobotoMono',
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: PremiumColors.gold,
    letterSpacing: 1,
  );

  // English Text
  static const TextStyle englishTitle = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: PremiumColors.white,
    letterSpacing: 0.3,
  );
}

// ============================================================================
// 🎨 Components
// ============================================================================

/// کارت شیشه‌ای (Glassmorphic Card)
class GlassmorphicCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsets padding;
  final BoxBorder? border;
  final List<BoxShadow>? shadows;
  final GestureTapCallback? onTap;
  final bool hasShadow;

  const GlassmorphicCard({
    Key? key,
    required this.child,
    this.borderRadius = 20,
    this.padding = const EdgeInsets.all(20),
    this.border,
    this.shadows,
    this.onTap,
    this.hasShadow = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              border: border ??
                  Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1.5,
                  ),
              borderRadius: BorderRadius.circular(borderRadius),
              boxShadow: shadows ??
                  (hasShadow
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 0,
                            offset: const Offset(0, 8),
                          ),
                        ]
                      : []),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// دکمه پریمیوم (Premium Button)
class PremiumButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final double width;
  final double height;
  final double borderRadius;
  final bool isLoading;
  final IconData? icon;
  final bool isOutlined;
  final Color? backgroundColor;
  final Color? textColor;

  const PremiumButton({
    Key? key,
    required this.label,
    required this.onPressed,
    this.width = double.infinity,
    this.height = 56,
    this.borderRadius = 16,
    this.isLoading = false,
    this.icon,
    this.isOutlined = false,
    this.backgroundColor,
    this.textColor,
  }) : super(key: key);

  @override
  State<PremiumButton> createState() => _PremiumButtonState();
}

class _PremiumButtonState extends State<PremiumButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.isLoading ? null : widget.onPressed,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            gradient: !widget.isOutlined
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      widget.backgroundColor ?? PremiumColors.gold,
                      widget.backgroundColor ?? PremiumColors.goldLight,
                    ],
                  )
                : null,
            color: widget.isOutlined
                ? Colors.transparent
                : widget.backgroundColor,
            border: widget.isOutlined
                ? Border.all(
                    color: PremiumColors.gold,
                    width: 2,
                  )
                : null,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: !widget.isOutlined
                ? [
                    BoxShadow(
                      color: PremiumColors.gold.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
          ),
          child: widget.isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(PremiumColors.white),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(
                        widget.icon,
                        color: widget.textColor ?? PremiumColors.darkBlue,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontFamily: 'Vazir',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: widget.textColor ?? PremiumColors.darkBlue,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// تایمر شمارشی (Countdown Timer)
class CountdownTimer extends StatefulWidget {
  final int seconds;
  final VoidCallback onExpired;
  final double size;

  const CountdownTimer({
    Key? key,
    required this.seconds,
    required this.onExpired,
    this.size = 100,
  }) : super(key: key);

  @override
  State<CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late int _remainingSeconds;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.seconds;

    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    _startCountdown();
  }

  void _startCountdown() {
    _controller.forward().then((_) {
      if (_remainingSeconds > 1) {
        setState(() {
          _remainingSeconds--;
        });
        _controller.reset();
        _startCountdown();
      } else {
        widget.onExpired();
      }
    });
  }

  Color _getTimerColor() {
    if (_remainingSeconds > 5) return PremiumColors.accentGreen;
    if (_remainingSeconds > 2) return PremiumColors.accentOrange;
    return PremiumColors.accentRed;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // دایره پس‌زمینه
        Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _getTimerColor().withOpacity(0.2),
                _getTimerColor().withOpacity(0.1),
              ],
            ),
            border: Border.all(
              color: _getTimerColor().withOpacity(0.5),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: _getTimerColor().withOpacity(0.4),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
        // متن تایمر
        ScaleTransition(
          scale: Tween<double>(begin: 0.8, end: 1.0).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeOut),
          ),
          child: Text(
            '$_remainingSeconds',
            style: TextStyle(
              fontFamily: 'RobotoMono',
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: _getTimerColor(),
              shadows: [
                Shadow(
                  color: _getTimerColor().withOpacity(0.5),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// کارت نتیجه (Result Card)
class ResultCard extends StatefulWidget {
  final bool isCorrect;
  final String message;
  final String? correctAnswer;
  final String points;
  final VoidCallback onNext;

  const ResultCard({
    Key? key,
    required this.isCorrect,
    required this.message,
    this.correctAnswer,
    required this.points,
    required this.onNext,
  }) : super(key: key);

  @override
  State<ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<ResultCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: GlassmorphicCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // آیکون
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      (widget.isCorrect
                              ? PremiumColors.accentGreen
                              : PremiumColors.accentRed)
                          .withOpacity(0.2),
                      (widget.isCorrect
                              ? PremiumColors.accentGreen
                              : PremiumColors.accentRed)
                          .withOpacity(0.1),
                    ],
                  ),
                  border: Border.all(
                    color: widget.isCorrect
                        ? PremiumColors.accentGreen
                        : PremiumColors.accentRed,
                    width: 2,
                  ),
                ),
                child: Icon(
                  widget.isCorrect ? Icons.check : Icons.close,
                  size: 40,
                  color: widget.isCorrect
                      ? PremiumColors.accentGreen
                      : PremiumColors.accentRed,
                ),
              ),
              const SizedBox(height: 20),

              // پیام
              Text(
                widget.message,
                style: PremiumTextStyles.titleMedium.copyWith(
                  color: widget.isCorrect
                      ? PremiumColors.accentGreen
                      : PremiumColors.accentRed,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              // امتیاز
              Text(
                '${widget.points} امتیاز',
                style: PremiumTextStyles.score,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // جواب صحیح (اگر غلط بود)
              if (!widget.isCorrect && widget.correctAnswer != null) ...[
                Text(
                  'جواب صحیح:',
                  style: PremiumTextStyles.label,
                ),
                const SizedBox(height: 8),
                Text(
                  widget.correctAnswer!,
                  style: PremiumTextStyles.bodyLarge.copyWith(
                    color: PremiumColors.accentCyan,
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // دکمه‌های عمل
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: PremiumButton(
                      label: 'بعدی',
                      onPressed: widget.onNext,
                      backgroundColor: PremiumColors.gold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// کارت رتبه‌بندی (Leaderboard Card)
class LeaderboardCard extends StatelessWidget {
  final int rank;
  final String name;
  final String score;
  final bool isCurrentUser;

  const LeaderboardCard({
    Key? key,
    required this.rank,
    required this.name,
    required this.score,
    this.isCurrentUser = false,
  }) : super(key: key);

  String _getMedal() {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '#$rank';
    }
  }

  Color _getRankColor() {
    switch (rank) {
      case 1:
        return PremiumColors.gold;
      case 2:
        return PremiumColors.accentCyan;
      case 3:
        return Color(0xFFCD7F32); // برنز
      default:
        return PremiumColors.mediumGray;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassmorphicCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      hasShadow: false,
      child: Row(
        children: [
          // رتبه
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _getRankColor().withOpacity(0.2),
                  _getRankColor().withOpacity(0.1),
                ],
              ),
              border: Border.all(
                color: _getRankColor(),
                width: 1.5,
              ),
            ),
            child: Center(
              child: Text(
                _getMedal(),
                style: const TextStyle(fontSize: 24),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // نام و مشخصات
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: PremiumTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isCurrentUser
                        ? PremiumColors.gold
                        : PremiumColors.lightGray,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'رتبه #$rank',
                  style: PremiumTextStyles.label,
                ),
              ],
            ),
          ),

          // امتیاز
          Text(
            score,
            style: PremiumTextStyles.score.copyWith(
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }
}

/// صفحه اصلی پریمیوم (Premium Home Screen)
class PremiumHomeScreen extends StatefulWidget {
  final String userName;
  final String balance;
  final VoidCallback onPlayPressed;
  final VoidCallback onLeaderboardPressed;

  const PremiumHomeScreen({
    Key? key,
    required this.userName,
    required this.balance,
    required this.onPlayPressed,
    required this.onLeaderboardPressed,
  }) : super(key: key);

  @override
  State<PremiumHomeScreen> createState() => _PremiumHomeScreenState();
}

class _PremiumHomeScreenState extends State<PremiumHomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PremiumColors.darkBlue,
            PremiumColors.darkBlueLite,
          ],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // سلام
              Text(
                'سلام، ${widget.userName}',
                style: PremiumTextStyles.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // کارت موجودی
              GlassmorphicCard(
                padding: const EdgeInsets.all(24),
                shadows: [
                  BoxShadow(
                    color: PremiumColors.gold.withOpacity(0.3),
                    blurRadius: 25,
                    spreadRadius: 2,
                  ),
                ],
                child: Column(
                  children: [
                    Text(
                      'موجودی شما',
                      style: PremiumTextStyles.label,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          '💰 ',
                          style: TextStyle(fontSize: 28),
                        ),
                        Text(
                          widget.balance,
                          style: PremiumTextStyles.titleLarge.copyWith(
                            fontSize: 36,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'تومان',
                      style: PremiumTextStyles.label,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              // دکمه بازی
              ScaleTransition(
                scale: Tween<double>(begin: 1.0, end: 1.1).animate(
                  CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
                ),
                child: PremiumButton(
                  label: '🎮 شروع بازی',
                  onPressed: widget.onPlayPressed,
                  height: 70,
                  borderRadius: 20,
                  backgroundColor: PremiumColors.gold,
                ),
              ),
              const SizedBox(height: 20),

              // دکمه درجه‌بندی
              PremiumButton(
                label: '🏆 درجه‌بندی',
                onPressed: widget.onLeaderboardPressed,
                height: 56,
                isOutlined: true,
                textColor: PremiumColors.gold,
              ),
              const SizedBox(height: 20),

              // دکمه تنظیمات
              PremiumButton(
                label: '⚙️ تنظیمات',
                onPressed: () {},
                height: 56,
                isOutlined: true,
                textColor: PremiumColors.accentCyan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// صفحه بازی پریمیوم (Premium Game Screen)
class PremiumGameScreen extends StatefulWidget {
  final String question;
  final String imageUrl;
  final int timeRemaining;
  final int questionNumber;
  final int totalQuestions;
  final Function(String) onAnswerSubmitted;
  final VoidCallback onTimeExpired;

  const PremiumGameScreen({
    Key? key,
    required this.question,
    required this.imageUrl,
    required this.timeRemaining,
    required this.questionNumber,
    required this.totalQuestions,
    required this.onAnswerSubmitted,
    required this.onTimeExpired,
  }) : super(key: key);

  @override
  State<PremiumGameScreen> createState() => _PremiumGameScreenState();
}

class _PremiumGameScreenState extends State<PremiumGameScreen> {
  late TextEditingController _answerController;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _answerController = TextEditingController();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _answerController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PremiumColors.darkBlue,
            PremiumColors.darkBlueLite,
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // بالای صفحه - پیشرفت و تایمر
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // پیشرفت
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'سوال ${widget.questionNumber}/${widget.totalQuestions}',
                        style: PremiumTextStyles.label,
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          minHeight: 6,
                          value: widget.questionNumber / widget.totalQuestions,
                          backgroundColor: Colors.white.withOpacity(0.1),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            PremiumColors.gold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 20),
                  // تایمر
                  CountdownTimer(
                    seconds: widget.timeRemaining,
                    onExpired: widget.onTimeExpired,
                    size: 80,
                  ),
                ],
              ),
            ),
            // محتوای اصلی
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // تصویر
                    GlassmorphicCard(
                      borderRadius: 25,
                      padding: EdgeInsets.zero,
                      shadows: [
                        BoxShadow(
                          color: PremiumColors.accentCyan.withOpacity(0.3),
                          blurRadius: 30,
                          spreadRadius: 2,
                        ),
                      ],
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(25),
                        child: AspectRatio(
                          aspectRatio: 9 / 12,
                          child: Image.network(
                            widget.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: PremiumColors.charcoal,
                                child: const Icon(
                                  Icons.image_not_supported,
                                  size: 48,
                                  color: PremiumColors.mediumGray,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    // سوال
                    Text(
                      widget.question,
                      style: PremiumTextStyles.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    // ورودی جواب
                    TextField(
                      controller: _answerController,
                      focusNode: _focusNode,
                      textAlign: TextAlign.center,
                      style: PremiumTextStyles.bodyLarge,
                      decoration: InputDecoration(
                        hintText: 'جواب را وارد کنید',
                        hintStyle: PremiumTextStyles.label,
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.1),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Colors.white.withOpacity(0.2),
                            width: 1.5,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Colors.white.withOpacity(0.2),
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: PremiumColors.gold,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // دکمه ثبت جواب
                    PremiumButton(
                      label: 'ثبت جواب',
                      onPressed: () {
                        widget.onAnswerSubmitted(_answerController.text);
                      },
                      height: 56,
                      backgroundColor: PremiumColors.gold,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// شاخص‌های آمار (Statistics Indicators)
class StatisticsIndicator extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const StatisticsIndicator({
    Key? key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GlassmorphicCard(
      padding: const EdgeInsets.all(16),
      hasShadow: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withOpacity(0.2),
                  color.withOpacity(0.1),
                ],
              ),
              border: Border.all(
                color: color,
                width: 1.5,
              ),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: PremiumTextStyles.score.copyWith(
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: PremiumTextStyles.label,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// صفحه درجه‌بندی (Leaderboard Screen)
class PremiumLeaderboardScreen extends StatelessWidget {
  final List<Map<String, dynamic>> leaderboard;
  final VoidCallback onBackPressed;

  const PremiumLeaderboardScreen({
    Key? key,
    required this.leaderboard,
    required this.onBackPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PremiumColors.darkBlue,
            PremiumColors.darkBlueLite,
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // بالای صفحه
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: PremiumColors.gold,
                    ),
                    onPressed: onBackPressed,
                  ),
                  Text(
                    '🏆 درجه‌بندی روز',
                    style: PremiumTextStyles.titleMedium,
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            // لیست درجه‌بندی
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: leaderboard.length,
                itemBuilder: (context, index) {
                  final entry = leaderboard[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LeaderboardCard(
                      rank: index + 1,
                      name: entry['name'] ?? 'بازیکن ${index + 1}',
                      score: entry['score']?.toString() ?? '0',
                      isCurrentUser: entry['isCurrentUser'] ?? false,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// نمایش پیش‌نمایش (Preview Showcase)
class PremiumUIShowcase extends StatefulWidget {
  const PremiumUIShowcase({Key? key}) : super(key: key);

  @override
  State<PremiumUIShowcase> createState() => _PremiumUIShowcaseState();
}

class _PremiumUIShowcaseState extends State<PremiumUIShowcase> {
  int _currentScreen = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentScreen,
        children: [
          // صفحه اصلی
          PremiumHomeScreen(
            userName: 'علی کاظمی',
            balance: '250,000',
            onPlayPressed: () {
              setState(() => _currentScreen = 1);
            },
            onLeaderboardPressed: () {
              setState(() => _currentScreen = 2);
            },
          ),
          // صفحه بازی
          PremiumGameScreen(
            question: 'این پنجره‌ای از کدام ساختمان شهر تهران است؟',
            imageUrl: 'https://via.placeholder.com/300x400',
            timeRemaining: 8,
            questionNumber: 1,
            totalQuestions: 10,
            onAnswerSubmitted: (answer) {
              setState(() => _currentScreen = 3);
            },
            onTimeExpired: () {
              setState(() => _currentScreen = 3);
            },
          ),
          // صفحه درجه‌بندی
          PremiumLeaderboardScreen(
            leaderboard: [
              {'name': 'علی کاظمی', 'score': 2500, 'isCurrentUser': true},
              {'name': 'فاطمه احمدی', 'score': 2300},
              {'name': 'محمد رضایی', 'score': 2100},
              {'name': 'سارا حسینی', 'score': 1900},
              {'name': 'حسن علی‌پور', 'score': 1700},
            ],
            onBackPressed: () {
              setState(() => _currentScreen = 0);
            },
          ),
          // صفحه نتیجه
          Scaffold(
            body: Center(
              child: ResultCard(
                isCorrect: true,
                message: 'خیلی خوب!',
                correctAnswer: 'برج آزادی',
                points: '+500',
                onNext: () {
                  setState(() => _currentScreen = 1);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
