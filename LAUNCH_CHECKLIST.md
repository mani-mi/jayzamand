# ✅ چک‌لیست راه‌اندازی (Launch Checklist)

استفاده از این چک‌لیست برای اطمینان از آمادگی کامل پروژه قبل از انتشار عمومی.

---

## 🏁 Pre-Launch (قبل از راه‌اندازی)

### Week -4: تنظیمات اولیه

#### Backend Development Environment
- [x] Node.js نصب شد
- [x] Dependencies نصب شدند (`npm install`)
- [x] تست‌ها اجرا شدند (`npm test`) ✅ 100% Pass
- [x] Code quality بررسی شد (`npm run lint`)
- [ ] Firebase project ساخته شد
- [ ] `.env` با مقادیر واقعی تنظیم شد
- [ ] serviceAccountKey.json دانلود و در جای خود قرار گرفت
- [ ] سرور local اجرا شد و تست شد

#### Frontend Development
- [x] Flutter SDK نصب شد (در machine شما)
- [x] Dependencies اضافه شدند (http, shared_preferences)
- [x] ApiService با base URL local تست شد
- [ ] تمام screens compile شدند بدون خطا
- [ ] UI/UX بررسی شد
- [ ] RTL به درستی کار می‌کند

#### Firebase Setup
- [ ] Project ایجاد شد: `hads-quiz-game`
- [ ] Firestore database فعال شد (Production mode)
- [ ] 7 Collection ایجاد شدند:
  - [ ] users
  - [ ] scores
  - [ ] daily_leaderboard
  - [ ] winners
  - [ ] purchases
  - [ ] leaderboard_history
  - [ ] audit_log
- [ ] Index ایجاد شد:
  - [ ] daily_leaderboard: totalPoints (DESC) + bestTime (ASC)
- [ ] Security Rules تنظیم شدند
- [ ] Backup schedule تنظیم شد (روزانه)

---

### Week -3: Myket & IAP

#### Myket Developer Account
- [ ] حساب ایجاد شد
- [ ] احراز هویت انجام شد
- [ ] شماره شبا ثبت شد

#### App Registration
- [ ] App ایجاد شد
- [ ] Package name: `com.hads.quiz` ✅
- [ ] نام فارسی: "حدس تصویر | جوایز میلیونی"
- [ ] دسته‌بندی: معمایی / سرگرمی
- [ ] آیکون آپلود شد
- [ ] اسکرین‌شات‌ها آپلود شدند (حداقل 4)
- [ ] ویدیوی پیش‌نمایش آپلود شد (optional)
- [ ] توضیحات کوتاه نوشته شد (80 کاراکتر)
- [ ] توضیحات کامل نوشته شد (4000 کاراکتر)

#### IAP Products
- [ ] محصول 1: `coins_50` → 225,000 تومان
- [ ] محصول 2: `coins_100` → 400,000 تومان
- [ ] محصول 3: `coins_200` → 600,000 تومان
- [ ] تست sandbox موفق بود

#### Myket API Integration
- [ ] API Key دریافت شد
- [ ] در `.env` تنظیم شد: `MYKET_API_KEY`
- [ ] `MYKET_MOCK_MODE=false` در production
- [ ] Purchase verification تست شد

---

### Week -2: Legal & Business

#### قوانین و حقوقی
- [ ] **مشاوره حقوقی** انجام شد ⚠️ (ضروری)
- [ ] Terms of Service نوشته شد
- [ ] Privacy Policy نوشته شد
- [ ] قوانین بازی و جوایز شفاف شد
- [ ] الزامات قانونی ایران بررسی شد
- [ ] ریسک قمار بررسی شد ⚠️

#### مالی و پرداخت
- [ ] حساب بانکی برای دریافت درآمد
- [ ] سیستم احراز هویت برندگان تأیید شد
- [ ] فرآیند واریز جایزه مشخص شد
- [ ] مالیات (در صورت نیاز) محاسبه شد
- [ ] بودجه اولیه جوایز در نظر گرفته شد (180M/ماه)

#### تیم پشتیبانی
- [ ] شماره تلفن یا ایمیل پشتیبانی
- [ ] پاسخ‌های آماده برای سؤالات متداول
- [ ] شبکه‌های اجتماعی (Telegram, Instagram, etc.)

---

### Week -1: Production Deployment

#### Server Setup
- [ ] VPS خریداری شد (2GB+ RAM, 20GB+ Storage)
- [ ] OS نصب شد (Ubuntu 20.04+ توصیه)
- [ ] Node.js 18+ نصب شد
- [ ] PM2 نصب شد (`sudo npm install -g pm2`)
- [ ] Nginx نصب شد
- [ ] Git نصب شد
- [ ] Firewall تنظیم شد (ufw: ports 22, 80, 443)

#### Domain & DNS
- [ ] Domain خریداری شد (یا subdomain)
- [ ] DNS record به IP سرور: `A` record
- [ ] Subdomain برای API (optional): `api.yourdomain.com`
- [ ] Propagation تکمیل شد (24 ساعت)

#### SSL/TLS
- [ ] Let's Encrypt نصب شد (`certbot`)
- [ ] Certificate دریافت شد
- [ ] HTTPS کار می‌کند
- [ ] Auto-renewal تنظیم شد

#### Backend Deployment
- [ ] کد در سرور clone/upload شد
- [ ] `.env` با مقادیر production تنظیم شد:
  - [ ] NODE_ENV=production
  - [ ] JWT_SECRET تولید و تنظیم شد (جدید، قوی)
  - [ ] ENCRYPTION_KEY تولید شد (32 بایت)
  - [ ] ADMIN_PASSWORD hash شد
  - [ ] MYKET_API_KEY واقعی
  - [ ] MYKET_MOCK_MODE=false
  - [ ] PRIZE amounts بررسی شدند
- [ ] serviceAccountKey.json آپلود شد
- [ ] `npm install --production` اجرا شد
- [ ] `deploy.sh` اجرا شد و موفق بود
- [ ] PM2 سرویس را اجرا کرد:
  - [ ] `pm2 status` → online
  - [ ] `pm2 startup` برای auto-start
  - [ ] `pm2 save`
- [ ] Nginx config تنظیم شد
- [ ] Health check موفق: `curl https://yourdomain.com/health`

---

## 🧪 Testing (تست‌های نهایی)

### Backend API Testing
- [ ] Auth endpoints:
  - [ ] Register با شماره موبایل ایران
  - [ ] Login با شماره موجود
  - [ ] Profile با token معتبر
  - [ ] Sheba update با شماره معتبر
- [ ] Game endpoints:
  - [ ] Submit score با داده‌های معتبر
  - [ ] Submit با داده‌های نامعتبر → رد شود
  - [ ] Leaderboard نمایش داده شود
  - [ ] My rank درست محاسبه شود
  - [ ] Stats نمایش داده شود
- [ ] Billing endpoints:
  - [ ] Verify purchase (با mock یا واقعی)
  - [ ] Balance نمایش داده شود
  - [ ] History نمایش داده شود
- [ ] Prizes endpoints:
  - [ ] Current leaders (top 3)
  - [ ] Daily winners
  - [ ] Claim prize
  - [ ] My wins
- [ ] Admin endpoints:
  - [ ] Dashboard با basic auth
  - [ ] Users list
  - [ ] Pending claims
  - [ ] Payment confirmation
  - [ ] Manual reset

### Anti-Cheat Testing
- [ ] Submit با زمان خیلی کوتاه → رد شود
- [ ] Submit با accuracy خیلی بالا (بعد از 20+ بازی) → flag شود
- [ ] Submit سریع متوالی → flag شود
- [ ] Submit با pattern تکراری → flag شود
- [ ] Cheat score درست محاسبه می‌شود

### Daily Reset Testing
- [ ] Cron job در 00:00 اجرا می‌شود (یا manual)
- [ ] Top 3 به winners منتقل می‌شوند
- [ ] Prizes درست تعیین می‌شوند (3M/2M/1M)
- [ ] daily_leaderboard پاک می‌شود
- [ ] Archive در leaderboard_history ذخیره می‌شود
- [ ] Audit log نوشته می‌شود

### Flutter App Testing
- [ ] ApiService.loadToken() کار می‌کند
- [ ] Register screen کار می‌کند
- [ ] Login screen کار می‌کند
- [ ] Game screen:
  - [ ] تصاویر blur نمایش داده می‌شوند
  - [ ] Timer 10 ثانیه شمارش معکوس می‌کند
  - [ ] انتخاب پاسخ کار می‌کند
  - [ ] Submit در پایان کار می‌کند
  - [ ] Penalty به stage 1 برمی‌گرداند
- [ ] Leaderboard screen نمایش داده می‌شود
- [ ] Store screen IAP کار می‌کند (sandbox)
- [ ] Profile screen نمایش داده می‌شود
- [ ] Prizes screen جوایز را نمایش می‌دهد

### End-to-End Testing
- [ ] ثبت‌نام کاربر جدید از app
- [ ] خرید کوین از Myket (sandbox)
- [ ] بازی کامل (10 سؤال)
- [ ] Submit نمره
- [ ] بررسی در leaderboard
- [ ] (Admin) بررسی در Firestore
- [ ] (Admin) بررسی logs در PM2

### Load Testing
- [ ] با Apache Bench یا Artillery:
  ```bash
  ab -n 1000 -c 100 https://yourdomain.com/api/game/leaderboard
  ```
- [ ] Response time < 200ms (average)
- [ ] Error rate < 0.1%
- [ ] Server stable می‌ماند (no crash)

---

## 📱 App Release

### Build Release APK
- [ ] ApiService base URL به production تغییر کرد
- [ ] Debug logs حذف شدند
- [ ] Keystore ایجاد شد (اولین بار)
- [ ] key.properties تنظیم شد
- [ ] `flutter build apk --release` موفق بود
- [ ] APK size < 50MB (ترجیحاً)
- [ ] APK تست شد روی چند دستگاه

### Myket Submission
- [ ] APK آپلود شد
- [ ] تمام metadata تکمیل شد
- [ ] Review درخواست شد
- [ ] منتظر تأیید (معمولاً 2-5 روز کاری)

---

## 🚀 Launch Day

### قبل از انتشار عمومی
- [ ] تیم پشتیبانی آماده است
- [ ] شبکه‌های اجتماعی اطلاع‌رسانی شدند
- [ ] سرور در حال اجراست و stable
- [ ] Monitoring فعال است:
  - [ ] PM2 logs
  - [ ] Nginx logs
  - [ ] Uptime monitoring (UptimeRobot)
  - [ ] Error tracking (Sentry - optional)
- [ ] Backup روزانه کار می‌کند
- [ ] Health check endpoint در دسترس
- [ ] تمام credentials امن هستند

### روز راه‌اندازی
- [ ] App در Myket منتشر شد
- [ ] لینک دانلود کار می‌کند
- [ ] اولین کاربران موفق شدند ثبت‌نام کنند
- [ ] خرید اول موفق شد
- [ ] اولین نمره submit شد
- [ ] Leaderboard به‌روز می‌شود

### مانیتورینگ فوری (ساعت اول)
- [ ] Server uptime: 100%
- [ ] Response time: < 500ms
- [ ] Error rate: < 1%
- [ ] No crashes
- [ ] PM2 logs نشان می‌دهند همه چیز OK است

---

## 📊 Post-Launch (بعد از راه‌اندازی)

### Day 1
- [ ] Crash reports بررسی شدند
- [ ] User feedback جمع‌آوری شد
- [ ] Server metrics بررسی شدند
- [ ] اولین daily reset موفق بود (00:00)
- [ ] Anti-cheat مؤثر بود؟ False positives؟

### Week 1
- [ ] تعداد کاربران ثبت‌نام شده
- [ ] تعداد خریدها
- [ ] Revenue اولیه
- [ ] Leaderboard competition شروع شد
- [ ] Bug fixes release شدند (در صورت نیاز)
- [ ] Anti-cheat thresholds tune شدند

### Week 2-4
- [ ] User retention (Day 1, Day 7)
- [ ] ARPU (Average Revenue Per User)
- [ ] Conversion rate (نصب → خرید)
- [ ] Daily active users trend
- [ ] Anti-cheat effectiveness
- [ ] جوایز اول واریز شدند

### Monthly
- [ ] Revenue vs جوایز (سودآوری)
- [ ] User growth rate
- [ ] Churn rate
- [ ] A/B tests برای بهبود conversion
- [ ] Feature requests جمع‌آوری
- [ ] Update planning

---

## 🔧 Ongoing Maintenance

### روزانه
- [ ] `npm run health` → OK
- [ ] `pm2 status` → all online
- [ ] Disk space > 20% free
- [ ] RAM usage < 80%

### هفتگی
- [ ] Backup دستی و تست restore
- [ ] Pending prize claims بررسی
- [ ] Security audit logs
- [ ] npm audit

### ماهانه
- [ ] Dependencies update (با احتیاط)
- [ ] Firestore usage review
- [ ] Revenue reports
- [ ] Anti-cheat metrics review

---

## 🎯 Success Metrics

### Technical
- ✅ **Uptime**: > 99.9%
- ✅ **Response Time**: < 200ms (avg)
- ✅ **Error Rate**: < 0.1%
- ✅ **Anti-Cheat False Positive**: < 1%

### Business
- 🎯 **Daily Active Users**: هدف شما
- 🎯 **Revenue/Day**: > 6M تومان (break-even)
- 🎯 **Retention Day 1**: > 40%
- 🎯 **Retention Day 7**: > 20%
- 🎯 **Conversion Rate**: > 5%

---

## ⚠️ Red Flags (هشدارها)

اگر این موارد را دیدید، **فوراً** اقدام کنید:

- 🔴 Server downtime > 5 دقیقه
- 🔴 Error rate > 5%
- 🔴 Anti-cheat false positive > 10%
- 🔴 Daily prizes > Revenue (sustained)
- 🔴 Memory leak (RAM usage increasing)
- 🔴 Firestore read/write quota exceeded
- 🔴 Security breach reported
- 🔴 Legal complaint

---

## 📞 Emergency Contacts

در صورت بروز مشکل فوری:

- **Backend**: بررسی `pm2 logs`, `nginx logs`
- **Firebase**: Firebase Console → Usage
- **Myket**: Myket Developer Support
- **Legal**: وکیل/مشاور حقوقی
- **Server**: دسترسی SSH به VPS

---

## ✅ نتیجه‌گیری

این چک‌لیست جامع است. تمام موارد را به دقت بررسی کنید.

**قبل از launch عمومی**:
- ✅ تمام موارد Pre-Launch
- ✅ تمام تست‌ها موفق
- ✅ مشاوره حقوقی انجام شد

**توصیه**: Soft launch با تعداد محدود کاربر (100-500) برای 1-2 هفته، سپس public launch.

---

**موفق باشید! 🚀**

**نسخه**: 1.0
**تاریخ**: 1405/09/12 (2024-12-03)
