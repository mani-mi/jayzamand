# چک‌لیست آمادگی تولید (Production Readiness)

این چک‌لیست برای اطمینان از آماده بودن کامل پروژه قبل از انتشار است.

---

## ✅ Backend - اجرا و تست

### محیط توسعه
- [ ] `npm install` بدون خطا اجرا شد
- [ ] `.env` با تمام متغیرهای لازم ایجاد شد
- [ ] Firebase service account key در مسیر صحیح قرار دارد
- [ ] `npm start` سرور را بدون خطا اجرا می‌کند
- [ ] Endpoint `/health` پاسخ 200 می‌دهد
- [ ] تمام 20 endpoint با cURL یا Postman تست شدند

### تست‌ها
- [ ] `npm test` تمام تست‌ها را pass می‌کند
- [ ] Coverage بیش از 70% است (`npm run test:coverage`)
- [ ] تست‌های anti-cheat سناریوهای مختلف را پوشش می‌دهند
- [ ] تست‌های integration کار می‌کنند

### امنیت
- [ ] تمام secrets در `.env` هستند (نه در کد)
- [ ] `.gitignore` فایل‌های حساس را exclude می‌کند
- [ ] JWT secret قوی و منحصر به فرد است (حداقل 32 کاراکتر)
- [ ] ENCRYPTION_KEY دقیقاً 32 بایت است
- [ ] Admin password با bcrypt hash شده
- [ ] Rate limiters تنظیم و تست شده‌اند
- [ ] Helmet.js security headers فعال است
- [ ] CORS به درستی تنظیم شده

### Firestore
- [ ] Firebase project ایجاد شد
- [ ] Firestore database ایجاد شد
- [ ] تمام 7 collection ایجاد شدند
- [ ] Indexes لازم ایجاد شدند (DATABASE.md را ببینید)
- [ ] Security Rules تنظیم شدند
- [ ] Backup روزانه تنظیم شد

---

## ✅ Frontend (Flutter)

### کد
- [ ] `flutter pub get` بدون خطا اجرا شد
- [ ] ApiService با URL صحیح backend تنظیم شد
- [ ] Token management کار می‌کند
- [ ] تمام screens بدون خطا compile می‌شوند
- [ ] RTL به درستی کار می‌کند
- [ ] Animations smooth هستند

### Myket IAP
- [ ] Developer account در Myket ایجاد شد
- [ ] App در Myket ثبت شد (package: com.hads.quiz)
- [ ] سه SKU تعریف شدند:
  - [ ] coins_50 → 225,000 تومان
  - [ ] coins_100 → 400,000 تومان
  - [ ] coins_200 → 600,000 تومان
- [ ] IAP integration تست شد (sandbox)
- [ ] Purchase verification با backend کار می‌کند

### تست عملیاتی
- [ ] ثبت‌نام کاربر جدید کار می‌کند
- [ ] ورود کاربر موجود کار می‌کند
- [ ] خرید کوین و verification کار می‌کند
- [ ] بازی کامل (10 سؤال) اجرا می‌شود
- [ ] Submit score به backend ارسال می‌شود
- [ ] Leaderboard نمایش داده می‌شود
- [ ] رتبه کاربر درست محاسبه می‌شود
- [ ] Anti-cheat کار می‌کند (تست با داده‌های نامعتبر)

---

## ✅ Deployment

### سرور (VPS)
- [ ] سرور Linux با حداقل 2GB RAM و 20GB storage
- [ ] Node.js 18+ نصب شد
- [ ] PM2 نصب شد (`npm install -g pm2`)
- [ ] Nginx نصب شد
- [ ] Firewall تنظیم شد (ufw)
- [ ] Domain یا subdomain به IP سرور متصل شد

### SSL/TLS
- [ ] Let's Encrypt certificate نصب شد
- [ ] HTTPS کار می‌کند
- [ ] Auto-renewal تنظیم شد

### Backend Deployment
- [ ] کد در سرور clone/upload شد
- [ ] `.env` در سرور با مقادیر production تنظیم شد
- [ ] `npm install --production` اجرا شد
- [ ] `deploy.sh` اجرا شد و موفق بود
- [ ] PM2 سرویس را اجرا کرد
- [ ] Nginx reverse proxy کار می‌کند
- [ ] Health check endpoint در دسترس است

### Monitoring
- [ ] PM2 logs قابل دسترسی است (`pm2 logs`)
- [ ] Nginx logs مانیتور می‌شود
- [ ] Disk space و RAM مانیتور می‌شود
- [ ] Backup روزانه اتوماتیک تنظیم شد
- [ ] Alert برای downtime تنظیم شد (اختیاری)

---

## ✅ تصاویر بازی

- [ ] 1000 تصویر تولید شدند
- [ ] تمام تصاویر blur شده‌اند
- [ ] فرمت WebP (lossless)
- [ ] سایز هر تصویر < 500KB
- [ ] JSON metadata برای هر تصویر موجود است
- [ ] تصاویر در assets/images/ قرار دارند
- [ ] pubspec.yaml به‌روز شد

---

## ✅ قانونی و مالی

### قوانین
- [ ] قوانین استفاده (Terms of Service) نوشته شد
- [ ] سیاست حفظ حریم خصوصی (Privacy Policy) نوشته شد
- [ ] مشاوره حقوقی درباره جوایز نقدی انجام شد
- [ ] الزامات قانونی ایران بررسی شد

### پرداخت جوایز
- [ ] سیستم احراز هویت تأیید شد
- [ ] فرآیند واریز جایزه مشخص شد
- [ ] مالیات (در صورت نیاز) محاسبه شد

---

## ✅ تبلیغات و بازاریابی

- [ ] لوگوی اصلی طراحی شد
- [ ] اسکرین‌شات‌های Myket آماده شدند (حداقل 4 عدد)
- [ ] ویدیوی پیش‌نمایش ساخته شد
- [ ] توضیحات کوتاه (80 کاراکتر) نوشته شد
- [ ] توضیحات کامل (4000 کاراکتر) نوشته شد
- [ ] دسته‌بندی مناسب انتخاب شد
- [ ] کلمات کلیدی تعیین شدند

---

## ✅ Release

### Pre-launch
- [ ] تست کامل end-to-end انجام شد
- [ ] Load testing انجام شد (Apache Bench / Artillery)
- [ ] تمام TODO ها بررسی شدند
- [ ] Documentation به‌روز است
- [ ] CHANGELOG.md به‌روز شد

### Myket Submission
- [ ] APK/AAB ساخته شد (Release mode)
- [ ] APK sign شد
- [ ] فایل در Myket آپلود شد
- [ ] تمام metadata وارد شد
- [ ] Review درخواست شد

### Launch Day
- [ ] سرور در حال اجراست
- [ ] Monitoring فعال است
- [ ] تیم پشتیبانی آماده است
- [ ] شبکه‌های اجتماعی اطلاع‌رسانی شدند

---

## ✅ Post-Launch

### هفته اول
- [ ] Crash reports بررسی شدند
- [ ] User feedback جمع‌آوری شد
- [ ] Performance metrics بررسی شدند
- [ ] Leaderboard و prize system کار می‌کند
- [ ] Anti-cheat مؤثر است

### بهبود مستمر
- [ ] Bug fixes release شدند
- [ ] User requests اولویت‌بندی شدند
- [ ] A/B tests برنامه‌ریزی شدند

---

## 📊 Metrics برای Success

- **Backend**: Uptime > 99%, Response time < 200ms
- **Anti-Cheat**: False positive < 1%, Detection rate > 95%
- **IAP**: Verification success rate > 98%
- **Daily Active Users**: هدف اولیه شما
- **Revenue**: هدف اولیه شما
- **User Retention**: Day 1 > 40%, Day 7 > 20%

---

**آخرین به‌روزرسانی**: 2024-12-03
