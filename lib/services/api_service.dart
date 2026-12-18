import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// API Service برای ارتباط با Backend
/// 
/// مدیریت تمام درخواست‌های HTTP به سرور
class ApiService {
  // Base URL سرور (باید در production تغییر کند)
  static const String _baseUrl = 'https://api.hads-game.ir'; // یا IP سرور شما
  
  // Headers پیش‌فرض
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json; charset=UTF-8',
  };

  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // JWT Token (ذخیره local)
  String? _authToken;

  /// بارگذاری token از SharedPreferences
  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
  }

  /// ذخیره token در SharedPreferences
  Future<void> saveToken(String token) async {
    _authToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  /// حذف token (logout)
  Future<void> clearToken() async {
    _authToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  /// Headers با Authorization
  Map<String, String> get _authHeaders => {
        ..._headers,
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      };

  // ==================== AUTH ENDPOINTS ====================

  /// ثبت‌نام کاربر جدید
  Future<Map<String, dynamic>> register(String phoneNumber, String name) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/auth/register'),
      headers: _headers,
      body: jsonEncode({'phoneNumber': phoneNumber, 'name': name}),
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    
    if (response.statusCode == 201) {
      await saveToken(data['token']);
      return data;
    }
    
    throw ApiException(data['error'] ?? 'خطای ثبت‌نام', response.statusCode);
  }

  /// ورود کاربر
  Future<Map<String, dynamic>> login(String phoneNumber) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/auth/login'),
      headers: _headers,
      body: jsonEncode({'phoneNumber': phoneNumber}),
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    
    if (response.statusCode == 200) {
      await saveToken(data['token']);
      return data;
    }
    
    throw ApiException(data['error'] ?? 'خطای ورود', response.statusCode);
  }

  /// دریافت پروفایل کاربر
  Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/auth/profile'),
      headers: _authHeaders,
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    
    if (response.statusCode == 200) {
      return data;
    }
    
    throw ApiException(data['error'] ?? 'خطا در دریافت پروفایل', response.statusCode);
  }

  /// ذخیره شماره شبا
  Future<void> updateSheba(String sheba, String accountName) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/api/auth/sheba'),
      headers: _authHeaders,
      body: jsonEncode({'sheba': sheba, 'accountName': accountName}),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      throw ApiException(data['error'] ?? 'خطا در ذخیره شبا', response.statusCode);
    }
  }

  // ==================== GAME ENDPOINTS ====================

  /// ثبت نمره بازی
  Future<Map<String, dynamic>> submitScore({
    required int correctAnswers,
    required int totalQuestions,
    required int time,
    required List<Map<String, dynamic>> answers,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/game/submit-score'),
      headers: _authHeaders,
      body: jsonEncode({
        'correctAnswers': correctAnswers,
        'totalQuestions': totalQuestions,
        'time': time,
        'answers': answers,
      }),
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    
    if (response.statusCode == 200) {
      return data;
    }
    
    throw ApiException(data['error'] ?? 'خطا در ثبت نمره', response.statusCode);
  }

  /// دریافت leaderboard روزانه
  Future<List<dynamic>> getLeaderboard({int limit = 100}) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/game/leaderboard?limit=$limit'),
      headers: _authHeaders,
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    
    if (response.statusCode == 200) {
      return data['leaderboard'] as List;
    }
    
    throw ApiException(data['error'] ?? 'خطا در دریافت جدول', response.statusCode);
  }

  /// دریافت رتبه من
  Future<Map<String, dynamic>> getMyRank() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/game/my-rank'),
      headers: _authHeaders,
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    
    if (response.statusCode == 200) {
      return data;
    }
    
    throw ApiException(data['error'] ?? 'خطا در دریافت رتبه', response.statusCode);
  }

  /// دریافت آمار کاربر
  Future<Map<String, dynamic>> getStats() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/game/stats'),
      headers: _authHeaders,
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    
    if (response.statusCode == 200) {
      return data;
    }
    
    throw ApiException(data['error'] ?? 'خطا در دریافت آمار', response.statusCode);
  }

  // ==================== BILLING ENDPOINTS ====================

  /// تأیید خرید از Myket
  Future<Map<String, dynamic>> verifyPurchase({
    required String purchaseToken,
    required String productId,
    required String orderId,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/billing/verify-purchase'),
      headers: _authHeaders,
      body: jsonEncode({
        'purchaseToken': purchaseToken,
        'productId': productId,
        'orderId': orderId,
      }),
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    
    if (response.statusCode == 200) {
      return data;
    }
    
    throw ApiException(data['error'] ?? 'خطا در تأیید خرید', response.statusCode);
  }

  /// دریافت موجودی کوین
  Future<int> getBalance() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/billing/balance'),
      headers: _authHeaders,
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    
    if (response.statusCode == 200) {
      return data['coins'] as int;
    }
    
    throw ApiException(data['error'] ?? 'خطا در دریافت موجودی', response.statusCode);
  }

  /// تاریخچه خریدها
  Future<List<dynamic>> getPurchaseHistory() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/billing/history'),
      headers: _authHeaders,
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    
    if (response.statusCode == 200) {
      return data['purchases'] as List;
    }
    
    throw ApiException(data['error'] ?? 'خطا در دریافت تاریخچه', response.statusCode);
  }

  // ==================== PRIZES ENDPOINTS ====================

  /// دریافت 3 نفر برتر روز
  Future<List<dynamic>> getCurrentLeaders() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/prizes/current-leaders'),
      headers: _headers, // بدون auth
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    
    if (response.statusCode == 200) {
      return data['leaders'] as List;
    }
    
    throw ApiException(data['error'] ?? 'خطا در دریافت برترین‌ها', response.statusCode);
  }

  /// برندگان روز خاص
  Future<List<dynamic>> getDailyWinners(String date) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/prizes/daily-winners?date=$date'),
      headers: _headers,
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    
    if (response.statusCode == 200) {
      return data['winners'] as List;
    }
    
    throw ApiException(data['error'] ?? 'خطا در دریافت برندگان', response.statusCode);
  }

  /// درخواست دریافت جایزه
  Future<void> claimPrize(String winId) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/prizes/claim'),
      headers: _authHeaders,
      body: jsonEncode({'winId': winId}),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      throw ApiException(data['error'] ?? 'خطا در درخواست جایزه', response.statusCode);
    }
  }

  /// جوایز من
  Future<List<dynamic>> getMyWins() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/prizes/my-wins'),
      headers: _authHeaders,
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    
    if (response.statusCode == 200) {
      return data['wins'] as List;
    }
    
    throw ApiException(data['error'] ?? 'خطا در دریافت جوایز', response.statusCode);
  }
}

/// Custom Exception برای API errors
class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => 'ApiException($statusCode): $message';
}
