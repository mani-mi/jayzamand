# 🤝 انتقال پروژه به توسعه‌دهنده (Developer Handoff)

این سند برای توسعه‌دهنده‌ای است که می‌خواهد پروژه را ادامه دهد یا در production مستقر کند.

---

## 📋 آنچه دریافت کرده‌اید

### پوشه‌ها
```
GAME_PACKAGE/
├── backend/              # Backend کامل (آماده deploy)
├── hads_project/         # Flutter app (آماده compile)
├── images/               # 1000+ تصویر بازی
├── prompts_v2_batches.zip
└── [Documentation files]
```

### فایل‌های مهم
- `FINAL_STATUS.md` - وضعیت کامل پروژه
- `PROJECT_SUMMARY.md` - خلاصه جامع
- `QUICK_START.md` - شروع سریع
- `PRODUCTION_READINESS.md` - چک‌لیست راه‌اندازی
- این فایل - راهنمای انتقال

---

## 🚀 اولین قدم‌ها (First 30 Minutes)

### 1. بررسی کلی
```bash
cd GAME_PACKAGE

# بررسی ساختار
ls -la

# خواندن مستندات
cat FINAL_STATUS.md
cat PROJECT_SUMMARY.md
cat backend/QUICK_START.md
```

### 2. Backend Setup
```bash
cd backend

# نصب dependencies
npm install

# بررسی فایل‌ها
ls -la

# خواندن README
cat README.md
```

### 3. اجرای تست‌ها
```bash
# در پوشه backend
npm test

# با coverage
npm run test:coverage

# اگر همه pass شدند، ادامه دهید ✅
```

### 4. Firebase Setup (ضروری)
این **مهم‌ترین قدم** است. بدون Firebase، backend کار نمی‌کند.

1. به https://console.firebase.google.com بروید
2. "Add project" کلیک کنید
3. نام: `hads-quiz-game` (یا هر نام دیگر)
4. Google Analytics: Optional
5. بعد از ساخت:
   - Firestore Database ایجاد کنید (Start in production mode)
   - به Settings > Service Accounts بروید
   - "Generate new private key" کلیک کنید
   - فایل JSON را دانلود کنید
   - نام را به `serviceAccountKey.json` تغییر دهید
   - در پوشه `backend/` کپی کنید

**مهم**: `serviceAccountKey.json` را **هرگز** commit نکنید!

### 5. Environment Variables
```bash
cd backend

# کپی کردن .env.example
cp .env.example .env

# ویرایش
nano .env
# یا
vim .env
# یا با editor دلخواه
```

**متغیرهای حیاتی که باید تغییر کنند:**

```bash
# 1. JWT Secret (32+ کاراکتر تصادفی)
JWT_SECRET=your-super-secret-jwt-key-change-this

# 2. Encryption Key (دقیقاً 32 بایت HEX)
ENCRYPTION_KEY=your-32-byte-hex-key-change-this

# 3. Admin Password (hash شده با bcrypt)
ADMIN_PASSWORD=$2b$10$...your-bcrypt-hash...

# 4. Firebase Path (اگر متفاوت است)
FIREBASE_SERVICE_ACCOUNT_PATH=./serviceAccountKey.json

# 5. Myket (بعداً - فعلاً mock mode فعال است)
MYKET_API_KEY=your-myket-api-key
MYKET_MOCK_MODE=true
```

**تولید کلیدها:**
```bash
# JWT Secret
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"

# Encryption Key  
node -e "console.log(require('crypto').randomBytes(16).toString('hex'))"

# Admin Password Hash
node -e "const bcrypt=require('bcrypt'); bcrypt.hash('your-password',10).then(h=>console.log(h))"
```

### 6. اجرای Local
```bash
# در پوشه backend
npm start

# در ترمینال دیگر، تست کنید:
npm run health

# یا با curl:
curl http://localhost:3000/health
```

اگر پاسخ `{"status":"ok","uptime":...}` دیدید، **موفق** بوده‌اید! ✅

---

## 🏗️ معماری سیستم

### High-Level Architecture
```
[Flutter App (Myket)] 
        ↓ HTTPS
[Nginx Reverse Proxy]
        ↓
[PM2 (Node.js Cluster)]
        ↓
[Express Backend]
        ↓
[Google Firestore]
```

### Data Flow
1. کاربر در app ثبت‌نام می‌کند → `POST /api/auth/register`
2. Backend کاربر را در Firestore ذخیره می‌کند
3. JWT token برمی‌گرداند
4. App token را ذخیره می‌کند (SharedPreferences)
5. برای هر request بعدی، token در header می‌فرستد
6. Middleware token را verify می‌کند
7. اگر معتبر باشد، request را اجرا می‌کند

### Anti-Cheat Flow
1. کاربر نمره submit می‌کند
2. `antiCheat.validateGameSubmission()` اجرا می‌شود
3. 7 لایه check می‌شود
4. Cheat score محاسبه می‌شود (0-100)
5. اگر < 50: قبول
6. اگر 50-80: warning (قبول اما log می‌شود)
7. اگر > 80: رد (ثبت نمی‌شود)

### Daily Reset Flow
1. Cron job هر روز 00:00 (Asia/Tehran) اجرا می‌شود
2. Top 3 از `daily_leaderboard` می‌خواند
3. به `winners` collection منتقل می‌کند
4. جوایز تعیین می‌شود (3M/2M/1M)
5. تمام `daily_leaderboard` را archive می‌کند (به `leaderboard_history`)
6. `daily_leaderboard` را خالی می‌کند
7. Audit log می‌نویسد

---

## 🔧 توسعه و Debug

### مهم‌ترین فایل‌ها که باید بشناسید

#### Backend
```
server.js                  # Entry point (Express app)
config/firebase.js         # Firebase Admin SDK setup
middleware/auth.js         # JWT authentication
middleware/rateLimiter.js  # Rate limiting configs
routes/auth.js            # Auth endpoints
routes/game.js            # Game endpoints
routes/billing.js         # IAP verification
routes/prizes.js          # Prize management
routes/admin.js           # Admin panel
services/leaderboard.js   # Ranking logic
services/antiCheat.js     # Cheat detection
services/myket.js         # IAP verification
jobs/dailyReset.js        # Daily cron job
tests/                    # Jest tests
```

#### Frontend
```
lib/services/api_service.dart  # Backend communication
lib/screens/               # UI screens
lib/widgets/               # Reusable components
```

### Debugging Tips

#### Backend
```bash
# Logs
npm start  # console.log output
pm2 logs hads-backend  # production logs

# تست یک endpoint
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber":"09123456789","name":"تست"}'

# Firebase connection test
node -e "require('./config/firebase'); console.log('Firebase OK')"

# Linting
npm run lint
npm run lint:fix
```

#### Frontend
```bash
# Flutter logs
flutter run

# Build
flutter build apk --release

# Check dependencies
flutter pub get
flutter doctor
```

### مشکلات متداول

#### ❌ Firebase connection error
**علت**: serviceAccountKey.json موجود نیست یا نامعتبر است
**راه حل**: 
1. دانلود مجدد از Firebase Console
2. بررسی مسیر در `.env`: `FIREBASE_SERVICE_ACCOUNT_PATH`
3. بررسی permissions: `chmod 600 serviceAccountKey.json`

#### ❌ JWT verification failed
**علت**: JWT_SECRET در `.env` با آنچه token generate شده متفاوت است
**راه حل**: 
1. مطمئن شوید `.env` load شده: `require('dotenv').config()`
2. بعد از تغییر JWT_SECRET، باید دوباره login کنید

#### ❌ Rate limit errors
**علت**: خیلی request سریع فرستاده‌اید
**راه حل**: 
1. افزایش limits در `.env`
2. یا صبر کنید تا window expire شود (15 دقیقه)

#### ❌ Tests failing
**علت**: dependencies نصب نشده یا Firebase mock setup نیست
**راه حل**:
```bash
rm -rf node_modules package-lock.json
npm install
npm test
```

---

## 🚀 Production Deployment

### پیش‌نیازها
- VPS Linux (Ubuntu 20.04+ توصیه می‌شود)
- 2GB+ RAM
- 20GB+ Storage
- Domain یا subdomain
- SSH access

### مراحل (Step-by-Step)

#### 1. سرور Setup
```bash
# SSH به سرور
ssh user@your-server-ip

# Update
sudo apt update && sudo apt upgrade -y

# نصب Node.js 18
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs

# نصب PM2
sudo npm install -g pm2

# نصب Nginx
sudo apt install -y nginx

# نصب Git
sudo apt install -y git
```

#### 2. Clone پروژه
```bash
# Clone از repository (یا upload با scp/rsync)
git clone YOUR_REPO_URL backend
cd backend

# یا با scp:
# در machine local:
scp -r GAME_PACKAGE/backend user@server:/home/user/
```

#### 3. تنظیم .env
```bash
cd backend
cp .env.example .env
nano .env

# تنظیم تمام متغیرها با مقادیر production
# NODE_ENV=production
# JWT_SECRET=... (مقدار جدید تولید کنید)
# و غیره
```

#### 4. Upload Firebase Key
```bash
# در machine local:
scp serviceAccountKey.json user@server:/home/user/backend/

# در سرور، permissions را تنظیم کنید:
chmod 600 serviceAccountKey.json
```

#### 5. نصب و Deploy
```bash
# در سرور
cd backend
npm install --production

# اجرای deploy script
chmod +x deploy.sh
sudo ./deploy.sh production
```

#### 6. تنظیم Nginx
```bash
# کپی کردن config
sudo cp nginx.conf.example /etc/nginx/sites-available/hads-backend
sudo ln -s /etc/nginx/sites-available/hads-backend /etc/nginx/sites-enabled/

# ویرایش و تنظیم domain
sudo nano /etc/nginx/sites-available/hads-backend

# تست config
sudo nginx -t

# Reload
sudo systemctl reload nginx
```

#### 7. SSL/TLS (Let's Encrypt)
```bash
sudo apt install -y certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com
# Follow prompts
# انتخاب option 2 (Redirect HTTP to HTTPS)
```

#### 8. Firewall
```bash
sudo ufw allow 22     # SSH
sudo ufw allow 80     # HTTP
sudo ufw allow 443    # HTTPS
sudo ufw enable
```

#### 9. تست
```bash
# Health check
curl https://your-domain.com/health

# Register test
curl -X POST https://your-domain.com/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber":"09123456789","name":"تست"}'
```

#### 10. Monitoring
```bash
# PM2
pm2 status
pm2 logs hads-backend
pm2 monit

# Nginx
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log
```

---

## 📱 Flutter App Setup

### 1. API Base URL
```dart
// lib/services/api_service.dart
// خط 14:
static const String _baseUrl = 'https://your-domain.com';
// تغییر دهید به domain واقعی backend
```

### 2. Myket Integration
```bash
# در build.gradle (app level)
dependencies {
    implementation 'ir.myket:iab:1.3.1'
}

# در AndroidManifest.xml
<uses-permission android:name="android.permission.INTERNET" />
```

### 3. Build Release APK
```bash
cd hads_project

# Key generation (اولین بار)
keytool -genkey -v -keystore ~/hads-release-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias hads

# ایجاد key.properties
cat > android/key.properties << EOF
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=hads
storeFile=/path/to/hads-release-key.jks
EOF

# Build
flutter build apk --release

# خروجی:
# build/app/outputs/flutter-apk/app-release.apk
```

### 4. Upload به Myket
1. به https://developervendor.myket.ir بروید
2. "افزودن برنامه" کلیک کنید
3. APK را آپلود کنید
4. اطلاعات را تکمیل کنید:
   - نام: حدس تصویر | جوایز میلیونی
   - Package: com.hads.quiz
   - دسته: سرگرمی یا معمایی
   - توضیحات (از `ADVERTISING_PROMPT.md` استفاده کنید)
   - اسکرین‌شات‌ها (حداقل 4 عدد)
   - آیکون
5. IAP Products تعریف کنید:
   - coins_50 → 225,000 تومان
   - coins_100 → 400,000 تومان
   - coins_200 → 600,000 تومان
6. Submit for Review

---

## 🔐 امنیت

### چک‌لیست امنیتی

#### Secrets Management
- ✅ تمام secrets در `.env` هستند (نه در کد)
- ✅ `.env` و `serviceAccountKey.json` در `.gitignore`
- ✅ JWT_SECRET قوی (32+ کاراکتر)
- ✅ ENCRYPTION_KEY دقیقاً 32 بایت
- ✅ Admin password با bcrypt hash شده

#### Network Security
- ✅ HTTPS فعال (Let's Encrypt)
- ✅ Security headers (Helmet.js)
- ✅ CORS محدود به domains مشخص
- ✅ Rate limiting فعال

#### Database Security
- ✅ Firestore Security Rules تنظیم شود
- ✅ Indexes برای performance
- ✅ Backup روزانه

#### Input Validation
- ✅ Joi schemas برای تمام inputs
- ✅ Phone number validation (فرمت ایران)
- ✅ Sheba validation (27 رقم، با IR)

#### Authentication
- ✅ JWT با expiration (7 days)
- ✅ Token در header (Bearer)
- ✅ Middleware برای protected routes

---

## 📊 Monitoring & Maintenance

### Monitoring Tools (توصیه می‌شود)

#### Uptime Monitoring
- **UptimeRobot** (رایگان): https://uptimerobot.com
  - Ping هر 5 دقیقه
  - Alert اگر down شد

#### Error Tracking
- **Sentry** (رایگان برای hobby): https://sentry.io
  ```bash
  npm install @sentry/node
  # تنظیم در server.js
  ```

#### Performance Monitoring
- **PM2 Plus** (رایگان برای 1 server): https://pm2.io
  ```bash
  pm2 link YOUR_SECRET_KEY YOUR_PUBLIC_KEY
  ```

### Daily Tasks
```bash
# بررسی health
npm run health

# بررسی logs
pm2 logs --lines 50

# بررسی disk space
df -h

# بررسی RAM
free -h
```

### Weekly Tasks
```bash
# Backup دستی
npm run backup

# بررسی pending claims
curl https://your-domain.com/api/admin/pending-claims \
  -u admin:YOUR_ADMIN_PASSWORD

# Update dependencies (با احتیاط)
npm outdated
```

### Monthly Tasks
```bash
# Security audit
npm audit

# Update dependencies
npm update

# بررسی Firestore usage (Firebase Console)

# بررسی revenue reports
curl https://your-domain.com/api/admin/dashboard \
  -u admin:YOUR_ADMIN_PASSWORD
```

---

## 🆘 در صورت مشکل

### مشکلات متداول

#### سرور down است
```bash
# بررسی status
pm2 status

# اگر stopped است
pm2 restart hads-backend

# اگر errored است
pm2 logs hads-backend --err --lines 50

# بررسی Nginx
sudo systemctl status nginx
sudo nginx -t
```

#### Memory leak
```bash
# بررسی RAM usage
pm2 monit

# Restart
pm2 restart hads-backend

# اگر مداوم است، scale down instances:
pm2 scale hads-backend 2  # به جای 4
```

#### High CPU
```bash
# بررسی processes
htop

# احتمالاً anti-cheat زیاد کار می‌کند
# Tune thresholds در .env:
ANTICHEAT_MAX_GAMES_PER_DAY=1000
ANTICHEAT_MAX_GAMES_PER_HOUR=200
```

#### Database slow
```bash
# بررسی Firestore indexes در Firebase Console
# مطمئن شوید این index موجود است:
# daily_leaderboard: totalPoints (DESC) + bestTime (ASC)
```

### پشتیبانی اضافی

#### مستندات
- خواندن `README.md` در backend
- خواندن `DATABASE.md` برای Firestore
- خواندن `API_EXAMPLES.md` برای تست

#### کامیونیتی
- Node.js docs: https://nodejs.org/docs
- Express docs: https://expressjs.com
- Firebase docs: https://firebase.google.com/docs
- Flutter docs: https://flutter.dev/docs

---

## 📝 Checklist نهایی

قبل از Launch، این موارد را بررسی کنید:

### Backend
- [ ] Firebase project ساخته شد
- [ ] serviceAccountKey.json در جای خود است
- [ ] `.env` با مقادیر production تنظیم شد
- [ ] تمام secrets تغییر کردند (JWT, Encryption)
- [ ] Firestore indexes ایجاد شدند
- [ ] Security Rules تنظیم شدند
- [ ] `npm test` موفق است
- [ ] سرور در production اجرا می‌شود
- [ ] HTTPS کار می‌کند
- [ ] Health check موفق است
- [ ] Daily reset cron کار می‌کند (00:00 تست کنید)
- [ ] Backup روزانه تنظیم شد

### Frontend
- [ ] ApiService base URL تنظیم شد
- [ ] Release APK ساخته شد
- [ ] در Myket upload شد
- [ ] IAP products تعریف شدند
- [ ] Sandbox test موفق بود
- [ ] تست end-to-end انجام شد

### Business
- [ ] Terms of Service نوشته شد
- [ ] Privacy Policy نوشته شد
- [ ] مشاوره حقوقی انجام شد
- [ ] فرآیند پرداخت جایزه مشخص شد
- [ ] تیم پشتیبانی آماده است

---

## 🎓 یادگیری بیشتر

### برای درک عمیق‌تر

#### Anti-Cheat
- خواندن `services/antiCheat.js`
- خواندن `tests/unit/services/antiCheat.test.js`
- Tune کردن thresholds بر اساس داده‌های واقعی

#### Leaderboard
- خواندن `services/leaderboard.js`
- فهمیدن Dual-key ranking (points + time)
- Context window برای "نمایش رتبه من"

#### Daily Reset
- خواندن `jobs/dailyReset.js`
- فهمیدن Cron schedule و timezone
- تست کردن manual reset

#### IAP Verification
- خواندن `services/myket.js`
- فهمیدن Myket API
- Duplicate prevention

---

## 🎉 پایان

شما اکنون تمام ابزارها و دانش لازم برای deploy و نگهداری این پروژه را دارید.

### مراحل پیشنهادی:
1. **Day 1-2**: Local setup + تست
2. **Day 3-5**: Production deploy + monitoring setup
3. **Day 6-7**: Flutter build + Myket submission
4. **Week 2**: Soft launch (تعداد محدود کاربر)
5. **Week 3**: بررسی metrics، tune anti-cheat
6. **Week 4**: Public launch

### یادتان باشد:
- **مشاوره حقوقی** حتماً قبل از launch
- **Backup** روزانه اتوماتیک
- **Monitoring** فعال باشد
- **تست، تست، تست!**

---

**موفق باشید! 🚀**

**سؤالات؟** مستندات را بخوانید:
- `FINAL_STATUS.md`
- `PROJECT_SUMMARY.md`
- `QUICK_START.md`
- `backend/README.md`
