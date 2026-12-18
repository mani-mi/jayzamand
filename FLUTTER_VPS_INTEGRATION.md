# 📱 تغییرات Flutter برای اتصال به VPS

## تغییر 1: Backend URL

### فایل: `hads_project/lib/services/api_service.dart`

```dart
// خط 14 - تغییر baseUrl:

❌ قبلی (Firebase):
static const String baseUrl = 'https://api.hads-game.ir';

✅ جدید (VPS):
static const String baseUrl = 'https://api.yourdomain.com';
```

---

## تغییر 2: Database Calls

### فایل: `hads_project/lib/models.dart`

```dart
// لازم نیست تغییر دهی - API calls از api_service رو استفاده می‌کنند
// که خودش baseUrl رو استفاده می‌کنه
```

---

## تغییر 3: Image Loading

```dart
// Image URLs اکنون از VPS میان:

// قبلی (Firebase Storage):
Image.network('https://storage.googleapis.com/hads-quiz.appspot.com/images/apple.webp')

// جدید (VPS Nginx):
Image.network('https://api.yourdomain.com/images/apple.webp')
```

---

## مراحل Build APK

### مرحله 1: نصب Dependencies
```bash
cd hads_project
flutter pub get
```

### مرحله 2: Build APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-app.release.apk
```

### مرحله 3: Optimize (اختیاری، اگر >100MB)
```bash
flutter build apk --release --split-per-abi
# Output:
# - build/app/outputs/app-armeabi-v7a-release.apk (~30MB)
# - build/app/outputs/app-arm64-v8a-release.apk (~35MB)
# - build/app/outputs/app-x86-release.apk (~32MB)
```

### مرحله 4: نصب روی گوشی (تست)
```bash
flutter install
# یا manual:
adb install build/app/outputs/flutter-app.release.apk
```

---

## تست E2E

### تست 1: Signup
1. اپ رو باز کن
2. شماره موبایل وارد کن: 09123456789
3. نام وارد کن: علی
4. IBAN: IR9100000000000000000000
5. نام حساب: علی احمدی
6. ✅ باید token برگردد

### تست 2: Login
1. شماره موبایل وارد کن
2. ✅ باید dashboard دیده شود

### تست 3: بازی
1. روی "شروع بازی" کلیک کن
2. تصویر داده می‌شود
3. جواب انتخاب کن
4. ✅ Score باید زیر تصویر دیده شود

### تست 4: Leaderboard
1. روی "جدول امتیازات" کلیک کن
2. ✅ باید نام‌ها و امتیازات دیده شوند

---

## Debug Tips

### اگر network error گرفتی:

```dart
// lib/services/api_service.dart میں
print('API URL: $baseUrl');
print('Request: $endpoint');
print('Status: $response.statusCode');
```

### اگر JWT token reject شد:
```bash
# روی VPS:
docker-compose logs backend | grep "token"
```

### اگر Image نلود نشد:
```bash
# روی VPS:
curl https://api.yourdomain.com/images/apple.webp
# باید image binary ببینی
```

---

## نکات مهم ⚠️

1. **HTTPS فقط**: HTTP کار نمی‌کند (Myket IAP نیاز دارد)
2. **Certificate Valid**: SSL certificate باید معتبر باشد
3. **CORS Enabled**: Backend باید CORS داشته باشد (تنظیم شده)
4. **Rate Limiting**: هر 15 دقیقه 100 request (Nginx rate_limit)
5. **Token Expiry**: JWT token 24 ساعت valid است

---

## APK کجا می‌رفت؟

```
hads_project/
└── build/
    └── app/
        └── outputs/
            └── flutter-app.release.apk ← اینجا!
            
# یا split ABIs:
├── app-armeabi-v7a-release.apk (قدیمی‌ترین گوشی‌ها)
├── app-arm64-v8a-release.apk (نسخه‌های جدید)
└── app-x86-release.apk (emulator/شماری گوشی‌ها)
```

---

## مرحله بعدی

```
✅ APK build
✅ VPS running
✅ Flutter connected
↓
📤 Upload to Myket
↓
🧪 Beta testing (100-500 نفر)
↓
🎉 Public launch!
```
