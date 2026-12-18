# راهنمای جامع پیاده‌سازی بازی حدس تصویر

این راهنما تمام مراحل لازم برای راه‌اندازی بازی «حدس تصویر» را شامل می‌شود.

---

## فهرست مطالب

1. [پیش‌نیازها](#۱-پیشنیازها)
2. [راه‌اندازی محیط توسعه](#۲-راهاندازی-محیط-توسعه)
3. [پیکربندی Firebase](#۳-پیکربندی-firebase)
4. [پیکربندی Myket IAP](#۴-پیکربندی-myket-iap)
5. [تولید تصاویر بازی](#۵-تولید-تصاویر-بازی)
6. [راه‌اندازی بک‌اند](#۶-راهاندازی-بکاند)
7. [تست و اشکال‌زدایی](#۷-تست-و-اشکالزدایی)
8. [ساخت APK نهایی](#۸-ساخت-apk-نهایی)
9. [انتشار در Myket](#۹-انتشار-در-myket)
10. [نگهداری و به‌روزرسانی](#۱۰-نگهداری-و-بهروزرسانی)

---

## ۱. پیش‌نیازها

### نرم‌افزارها
- **Flutter SDK 3.27+** ([نصب](https://flutter.dev/docs/get-started/install))
- **Android Studio** یا **VS Code** با افزونه Flutter
- **Python 3.9+** (برای تولید تصاویر)
- **Git** (برای مدیریت نسخه)
- دسترسی به **OpenAI API** (برای تولید تصاویر)

### حساب‌های کاربری
- حساب [Firebase](https://firebase.google.com/)
- حساب توسعه‌دهنده [Myket](https://myket.ir/developer)
- حساب [OpenAI](https://platform.openai.com/) با اعتبار کافی
- سرور مجازی (VPS) برای بک‌اند

### دانش فنی
- آشنایی پایه با Flutter/Dart
- آشنایی با Python (برای اسکریپت‌های تولید تصویر)
- آشنایی با مدیریت سرور Linux

---

## ۲. راه‌اندازی محیط توسعه

### مرحله ۱: نصب Flutter
```bash
# دانلود و نصب Flutter
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"

# بررسی نصب
flutter doctor
```

### مرحله ۲: باز کردن پروژه
```bash
cd GAME_PACKAGE/hads_project
flutter pub get
```

### مرحله ۳: بررسی خطاها
```bash
flutter analyze
flutter test
```

اگر خطایی مربوط به `CardThemeData` یا `DialogThemeData` دیدید، نسخه Flutter را به ۳.۲۷+ ارتقا دهید:
```bash
flutter upgrade
```

---

## ۳. پیکربندی Firebase

### مرحله ۱: ساخت پروژه Firebase
1. به [Firebase Console](https://console.firebase.google.com/) بروید
2. پروژه جدید بسازید (مثلاً `hads-tasvir`)
3. اپلیکیشن Android اضافه کنید با package name: `com.yourcompany.hads_tasvir`

### مرحله ۲: دانلود فایل پیکربندی
1. فایل `google-services.json` را دانلود کنید
2. آن را در `android/app/` قرار دهید

### مرحله ۳: فعال‌سازی سرویس‌ها
در کنسول Firebase:
- **Authentication**: روش Anonymous را فعال کنید
- **Firestore Database**: دیتابیس بسازید (حالت تست یا production)
- **Storage**: فضای ذخیره‌سازی فعال کنید (برای تصاویر)
- **Crashlytics**: برای گزارش خطا (اختیاری)

### مرحله ۴: قوانین امنیتی Firestore
در بخش Firestore Rules این قوانین را بگذارید:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /leaderboard/{day} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

### مرحله ۵: قوانین Storage
برای تصاویر:
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /questions/{imageId} {
      allow read: if request.auth != null;
    }
  }
}
```

---

## ۴. پیکربندی Myket IAP

### مرحله ۱: ثبت اپلیکیشن در Myket
1. به [پنل توسعه‌دهنده Myket](https://myket.ir/developer) بروید
2. اپلیکیشن جدید ثبت کنید
3. Package name باید با Firebase یکسان باشد

### مرحله ۲: تعریف محصولات درون‌برنامه‌ای
بسته‌های سکه را تعریف کنید:
- **SKU**: `coins_50` - قیمت: ۲۲۵,۰۰۰ تومان
- **SKU**: `coins_100` - قیمت: ۴۰۰,۰۰۰ تومان
- **SKU**: `coins_200` - قیمت: ۶۰۰,۰۰۰ تومان

### مرحله ۳: دریافت کلید عمومی RSA
1. از پنل Myket کلید عمومی RSA را کپی کنید
2. در `lib/services/billing.dart` جایگزین کنید:
```dart
static const _myketKey = 'کلید_عمومی_شما_اینجا';
```

### مرحله ۴: نصب کتابخانه Myket
فایل `pubspec.yaml` قبلاً شامل وابستگی است، اما بررسی کنید:
```yaml
dependencies:
  myket_iap: ^2.0.0  # یا آخرین نسخه
```

---

## ۵. تولید تصاویر بازی

### مرحله ۱: آماده‌سازی محیط Python
```bash
cd GAME_PACKAGE/2_image_generation
python3 -m venv venv
source venv/bin/activate  # در Windows: venv\Scripts\activate
pip install openai pillow
```

### مرحله ۲: تنظیم API Key
```bash
export OPENAI_API_KEY='sk-...'  # کلید API خود را جایگزین کنید
```

### مرحله ۳: اجرای اسکریپت تولید تصویر
```bash
python build_v2.py
```

این اسکریپت:
- ۱۰۰۰ پرسش منحصربه‌فرد می‌سازد (۸۰۰ سخت، ۲۰۰ متوسط)
- تصاویر را blur می‌کند
- گزینه‌های اشتباه از همان دسته انتخاب می‌کند
- خروجی: `questions_final.json` و پوشه `images/`

**توجه**: این فرآیند چند ساعت و هزینه API ($50-100) دارد.

### مرحله ۴: کپی تصاویر به پروژه
```bash
# تصاویر blur شده
cp images/b_img_*.webp ../hads_project/assets/images/

# فایل سوالات
cp questions_final.json ../hads_project/assets/data/questions.json
```

### مرحله ۵: آپلود تصاویر واضح به Firebase Storage
تصاویر واضح (برای هینت «شفاف‌سازی») باید در Firebase Storage باشند:
```bash
# با Firebase CLI
firebase storage:upload images/c_img_*.webp questions/
```

یا از کنسول Firebase به صورت دستی آپلود کنید.

---

## ۶. راه‌اندازی بک‌اند

بازی به سرور backend برای مدیریت جدول رتبه‌بندی و توزیع جوایز نیاز دارد.

### مرحله ۱: انتخاب سرور
توصیه می‌شود:
- **Server.ir** پلن IRAT2022 (۱,۳۴۰,۰۰۰ تومان/ماه) - تایید شده
- **Pouyanit** پلن ۴۱۲,۰۰۰ تومان/ماه - مشخصات نیاز به تایید دارد

**مشخصات حداقل**:
- ۱ هسته CPU
- ۲ GB RAM + ۲ GB Swap
- ۱۰۰ GB ترافیک ماهانه
- Ubuntu 24.04 یا 22.04 LTS

### مرحله ۲: نصب نرم‌افزارهای سرور
```bash
# به‌روزرسانی سیستم
sudo apt update && sudo apt upgrade -y

# نصب Node.js (برای بک‌اند)
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs

# نصب Nginx (وب‌سرور)
sudo apt install -y nginx

# نصب Certbot (SSL رایگان)
sudo apt install -y certbot python3-certbot-nginx
```

### مرحله ۳: کد بک‌اند
فایل `docs/BACKEND.md` در پروژه شامل کد نمونه Node.js است:
```bash
cd /var/www
sudo mkdir hads-backend
cd hads-backend

# کپی کد بک‌اند (از BACKEND.md)
# نصب وابستگی‌ها
npm install express firebase-admin dotenv
```

### مرحله ۴: پیکربندی Firebase Admin
1. در Firebase Console → Project Settings → Service Accounts
2. دکمه "Generate new private key" را بزنید
3. فایل JSON را دانلود و در سرور قرار دهید: `/var/www/hads-backend/serviceAccountKey.json`

### مرحله ۵: راه‌اندازی سرویس
```bash
# ساخت فایل systemd
sudo nano /etc/systemd/system/hads-backend.service
```

محتوا:
```ini
[Unit]
Description=Hads Backend
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/var/www/hads-backend
ExecStart=/usr/bin/node server.js
Restart=always

[Install]
WantedBy=multi-user.target
```

```bash
# فعال‌سازی و شروع
sudo systemctl enable hads-backend
sudo systemctl start hads-backend
```

### مرحله ۶: پیکربندی Nginx
```bash
sudo nano /etc/nginx/sites-available/hads-api
```

محتوا:
```nginx
server {
    listen 80;
    server_name api.yourdomain.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
```

```bash
sudo ln -s /etc/nginx/sites-available/hads-api /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx

# دریافت SSL رایگان
sudo certbot --nginx -d api.yourdomain.com
```

### مرحله ۷: به‌روزرسانی کد Flutter
در `lib/services/app_state.dart` آدرس API را تغییر دهید:
```dart
static const _apiBase = 'https://api.yourdomain.com';
```

---

## ۷. تست و اشکال‌زدایی

### تست ۱: اجرای محلی
```bash
cd hads_project
flutter run
```

موارد بررسی:
- [ ] ثبت‌نام با نام و شماره شبا
- [ ] نمایش صفحه خانه با موجودی سکه
- [ ] شروع بازی (۳ مرحله اول رایگان)
- [ ] تایمر ۱۰ ثانیه کار می‌کند
- [ ] انتخاب پاسخ صحیح/غلط
- [ ] هینت‌ها (شفاف‌سازی، حذف دو گزینه)
- [ ] باخت و کسر ۵ سکه (بعد از مراحل رایگان)
- [ ] خرید سکه از فروشگاه
- [ ] جدول رتبه‌بندی
- [ ] ذخیره‌سازی پروفایل

### تست ۲: تست روی دستگاه واقعی
```bash
flutter run --release
```

بررسی موارد زیر:
- عملکرد روی گوشی‌های مختلف (حداقل Android 6.0)
- مصرف باتری و حافظه
- سرعت بارگذاری تصاویر
- کیفیت تصاویر blur شده
- ظاهر مدال‌های طلایی (لبه‌های شفاف)

### تست ۳: تست خرید
Myket یک محیط Sandbox برای تست IAP دارد. مستندات را در [اینجا](https://myket.ir/developer/docs/iap) بخوانید.

---

## ۸. ساخت APK نهایی

### مرحله ۱: تولید کلید امضا
```bash
keytool -genkey -v -keystore ~/hads-release-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias hads
```

### مرحله ۲: پیکربندی امضا
فایل `android/key.properties` بسازید:
```properties
storePassword=رمز_keystore
keyPassword=رمز_key
keyAlias=hads
storeFile=/home/user/hads-release-key.jks
```

در `android/app/build.gradle`:
```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    // ...
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

### مرحله ۳: ساخت APK
```bash
flutter build apk --release
```

فایل APK در: `build/app/outputs/flutter-apk/app-release.apk`

### مرحله ۴: ساخت AAB (برای Myket)
```bash
flutter build appbundle --release
```

فایل AAB در: `build/app/outputs/bundle/release/app-release.aab`

---

## ۹. انتشار در Myket

### مرحله ۱: آماده‌سازی مواد گرافیکی
- **آیکون**: 512×512 پیکسل PNG (در `android/app/src/main/res/mipmap-*/`)
- **اسکرین‌شات**: حداقل ۴ تا، 1080×1920 پیکسل
- **تصویر شاخص**: 1024×500 پیکسل
- **ویدیو پیشنمایش**: (اختیاری، پرامپت جداگانه ارائه می‌شود)

### مرحله ۲: آپلود در پنل Myket
1. به پنل توسعه‌دهنده Myket بروید
2. اپلیکیشن خود را انتخاب کنید
3. فایل AAB را آپلود کنید
4. اطلاعات اپ را پر کنید:
   - عنوان: «حدس تصویر - جوایز میلیونی»
   - توضیحات: (شامل قوانین، جوایز، نحوه بازی)
   - دسته‌بندی: «سرگرمی» یا «معمایی»
   - رده سنی: «۳+»
5. تصاویر و اسکرین‌شات‌ها را آپلود کنید
6. منتظر تایید تیم Myket بمانید (۲-۵ روز کاری)

### مرحله ۳: بررسی قانونی
⚠️ **هشدار**: بازی شما جوایز نقدی با ورودی پولی دارد که ممکن است طبق قوانون ایران به عنوان «قمار» تلقی شود. **حتماً** قبل از انتشار با یک وکیل متخصص مشورت کنید.

---

## ۱۰. نگهداری و به‌روزرسانی

### وظایف روزانه (خودکار)
- **۰۰:۰۰ تهران**: ریست جدول رتبه‌بندی روزانه
- **۰۰:۳۰**: محاسبه برندگان و ارسال اعلان
- **پشتیبان‌گیری**: روزانه از Firestore و Storage

### وظایف هفتگی
- بررسی گزارش‌های خطا در Firebase Crashlytics
- بررسی نظرات کاربران در Myket
- بررسی لاگ‌های سرور

### وظایف ماهانه
- به‌روزرسانی کتابخانه‌ها و وابستگی‌ها
- پرداخت جوایز به برندگان (انتقال به شبا)
- بررسی آمار فروش و درآمد
- تحلیل رفتار کاربران

### تخمین زمان نگهداری
- **روزانه**: ۱۵-۳۰ دقیقه (بررسی خودکار، پاسخ به مشکلات فوری)
- **هفتگی**: ۱-۲ ساعت (تحلیل، اصلاح باگ‌های جزئی)
- **ماهانه**: ۲-۴ ساعت (به‌روزرسانی، پرداخت‌ها، برنامه‌ریزی)

**مجموع**: ۲-۵ ساعت در ماه (بسته به تعداد کاربران)

---

## منابع مفید

### مستندات
- [Flutter Documentation](https://flutter.dev/docs)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Myket Developer Guide](https://myket.ir/developer/docs)
- [OpenAI API Reference](https://platform.openai.com/docs)

### پشتیبانی
- **Firebase Support**: از کنسول Firebase
- **Myket Support**: support@myket.ir
- **جامعه Flutter ایران**: [telegram.me/FlutterFarsi](https://telegram.me/FlutterFarsi)

### چک‌لیست نهایی
استفاده از `CHECKLIST.md` در پروژه که تمام موارد لازم قبل از انتشار را پوشش می‌دهد.

---

**نوشته شده برای بازی «حدس تصویر»**  
**تاریخ**: ۱۱ آذر ۱۴۰۵  
**نسخه**: 1.0
