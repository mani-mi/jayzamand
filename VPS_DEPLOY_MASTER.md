# 🚀 VPS Deploy Master - خودکار کامل

## ⚡ خلاصه: 3 مرحله فقط

```
مرحله 1: جواب 5 سؤال (2 دقیقه)
مرحله 2: یک دستور اجرا کن (wait...)
مرحله 3: بررسی خودکار (validated!)
```

---

## 📋 مرحله 1: Pre-Deployment Checklist (بله/خیر)

قبل از شروع، این 5 چیز را آماده کن:

### ✅ سؤال 1: Hetzner Account آماده است؟
```
بله ✓ → ادامه
خیر ✗ → برو به https://www.hetzner.com
        • ثبت نام کن
        • Credit Card اضافه کن
        • Done! برگرد اینجا
```

### ✅ سؤال 2: SSH Key آماده است؟
```
بله ✓ → SSH public key خود را آماده کن
خیر ✗ → اجرا کن:
        ssh-keygen -t ed25519 -f ~/.ssh/vps_key -N ""
        cat ~/.ssh/vps_key.pub
        (کپی کن تا بعد)
```

### ✅ سؤال 3: Domain Name تصمیم‌گرفتی؟
```
مثال: game.example.com (یا subdomain چه می‌تواند باشد)
      (اختیاری - آپ مست کند بعداً اضافه کند)
```

### ✅ سؤال 4: Myket API Key آماده است؟
```
بله ✓ → آن را در اینجا نگه‌دار (بعداً اضافه می‌کنی)
خیر ✗ → بعداً از Myket مراجعه کن
```

### ✅ سؤال 5: Sentry DSN می‌خواهی؟
```
بله ✓ → ثبت نام کن sentry.io و DSN را آماده کن
خیر ✗ → از Firebase Crashlytics استفاده می‌کنی (رایگان)
```

---

## 🎬 مرحله 2: یک دستور = کل Setup

### گام 2.1: فایل آماده‌سازی ایجاد کن

فایل جدید بسازید: `deploy-config.sh`

```bash
#!/bin/bash
# VPS DEPLOYMENT CONFIG - تنظیمات deployment

# ===== مقادیر را تغییر دهید =====

# 1. Hetzner Cloud Credentials
HETZNER_API_TOKEN="your_hetzner_api_token_here"
HETZNER_LOCATION="nbg1"              # یا fsn1, hel1
HETZNER_SERVER_TYPE="cx21"           # 2 vCPU, 4GB RAM, €10/mo

# 2. SSH Configuration
SSH_KEY_PATH="~/.ssh/vps_key"        # مسیر SSH key شما
SSH_PUBLIC_KEY="your_ssh_public_key_here"

# 3. Domain & DNS
DOMAIN_NAME="game.example.com"       # جایگزین کن
DOMAIN_EMAIL="your@email.com"        # برای Let's Encrypt

# 4. Database Credentials (تولید می‌شود)
DB_PASSWORD="auto_generated"
REDIS_PASSWORD="auto_generated"
JWT_SECRET="auto_generated"
ENCRYPTION_KEY="auto_generated"

# 5. Myket & Sentry (اختیاری)
MYKET_API_KEY="your_myket_api_key"
SENTRY_DSN="your_sentry_dsn"

# 6. Backend Environment
BACKEND_PORT="3000"
ENVIRONMENT="production"
BACKEND_URL="https://${DOMAIN_NAME}"

echo "✅ Configuration loaded!"
```

### گام 2.2: تنظیمات را پر کن

```bash
# 1. Hetzner Token دریافت کن:
#    https://console.hetzner.cloud/ → Security → API Tokens

# 2. اختصار کن:
export HETZNER_API_TOKEN="your_token_here"
export SSH_PUBLIC_KEY="$(cat ~/.ssh/vps_key.pub)"
export DOMAIN_NAME="your-domain.com"

# 3. تایید کن:
echo "Token: $HETZNER_API_TOKEN"
echo "Domain: $DOMAIN_NAME"
```

### گام 2.3: Master Deployment Script اجرا کن

```bash
bash /mnt/data/GAME_PACKAGE/deploy-master.sh
```

**این اسکریپت خودکار انجام می‌دهد:**
1. ✅ Hetzner Server ایجاد (CX21)
2. ✅ SSH Access تنظیم
3. ✅ Docker & Docker Compose نصب
4. ✅ PostgreSQL 16 نصب و Setup
5. ✅ Redis 7 نصب
6. ✅ Backend Code Deploy
7. ✅ Environment Variables تنظیم
8. ✅ Database Migration اجرا
9. ✅ SSL Certificate (Let's Encrypt)
10. ✅ Nginx Reverse Proxy تنظیم
11. ✅ Health Checks فعال
12. ✅ PM2 Service فعال

**زمان:** 15-20 دقیقه (تمام خودکار)

---

## ✅ مرحله 3: Deployment Validator

### گام 3.1: Validator Script اجرا کن

```bash
bash /mnt/data/GAME_PACKAGE/validate-deployment.sh
```

**این بررسی می‌کند:**
- ✅ Server آنلاین است
- ✅ Docker containers درحال اجرا
- ✅ PostgreSQL سالم
- ✅ Redis سالم
- ✅ Backend API پاسخ می‌دهد
- ✅ Database schema صحیح
- ✅ SSL Certificate معتبر
- ✅ Health check OK

### خروجی موفق:
```
✅ Server: 192.168.1.100 (آنلاین)
✅ Docker: 4/4 containers درحال اجرا
✅ PostgreSQL: Connected & healthy
✅ Redis: Connected & healthy
✅ API: http://backend:3000 (پاسخ OK)
✅ SSL: Valid until 2025-12-04
✅ Leaderboard: Tables exist
✅ Users: Tables exist

🎉 DEPLOYMENT SUCCESSFUL!
```

---

## 📊 Output: Server Information

بعد از deployment موفق، این اطلاعات خواهی داشت:

```
════════════════════════════════════════
VPS DEPLOYMENT COMPLETE ✅
════════════════════════════════════════

🌐 Server Info:
   • IP Address: 192.168.1.100
   • Domain: game.example.com
   • Location: nbg1 (Nuremberg)
   • OS: Ubuntu 22.04
   • Status: Running ✅

💾 Database:
   • PostgreSQL: 192.168.1.100:5432
   • Database: game_production
   • User: game_user
   • Pass: [auto-generated, in .env]

⚡ Cache:
   • Redis: 192.168.1.100:6379
   • Password: [auto-generated, in .env]

🔐 Backend:
   • URL: https://game.example.com
   • Port: 3000 (Nginx reverse proxy)
   • Status: Running ✅
   • Health Check: OK

🔒 SSL:
   • Certificate: Let's Encrypt
   • Valid until: 2025-12-04
   • Auto-renewal: Enabled

📱 Flutter Configuration:
   Update lib/services/api_service.dart:
   
   const baseUrl = 'https://game.example.com';

🚀 Next Steps:
   1. Configure Flutter baseUrl (کپی کن بالا)
   2. Build APK: flutter build apk --release
   3. Upload to Myket
   4. Test gameplay
   5. Launch!
```

---

## 🔧 اگر مشکل پیش آمد

### مشکل 1: Deployment متوقف شد
```bash
# Logs را ببینید:
ssh root@192.168.1.100

# Container logs:
docker-compose logs backend
docker-compose logs postgres
docker-compose logs redis

# یا بازنشانی کن:
bash /mnt/data/GAME_PACKAGE/reset-deployment.sh
```

### مشکل 2: Backend جواب نمی‌دهد
```bash
# Server SSH کن:
ssh root@192.168.1.100

# Backend restart کن:
docker-compose restart backend

# Health check کن:
curl http://localhost:3000/health
```

### مشکل 3: Database Connection خطا
```bash
# PostgreSQL logs:
docker-compose logs postgres

# Database check:
docker exec backend psql -U game_user -d game_production -c "SELECT * FROM users LIMIT 1;"
```

---

## 🎯 موارد یادآوری

### حفاظت:
```bash
# اطلاعات حساس در .env قرار دارند:
# - DB_PASSWORD
# - REDIS_PASSWORD
# - JWT_SECRET
# - ENCRYPTION_KEY
# - MYKET_API_KEY
# - SENTRY_DSN

⚠️ اینها را از کسی پنهان نگاه دار!
⚠️ Backups آنها را محفوظ کن!
```

### Backups:
```bash
# روزانه اجرا می‌شود (خودکار)
# یا دستی:
bash /mnt/data/GAME_PACKAGE/backend/scripts/backup.js

# Restore:
bash /mnt/data/GAME_PACKAGE/restore-backup.sh backup-2024-12-04.tar.gz
```

### Monitoring:
```bash
# Server health check:
bash /mnt/data/GAME_PACKAGE/health-check.sh 192.168.1.100

# جاری logs:
ssh root@192.168.1.100
docker-compose logs -f backend
```

---

## 📱 Flutter Configuration (بعد از Deployment)

```dart
// lib/services/api_service.dart
// تغییر این خط:

const baseUrl = 'https://game.example.com';  // جایگزین کن با domain تو
```

سپس:
```bash
flutter pub get
flutter build apk --release

# APK location:
# build/app/outputs/flutter-app.apk
```

---

## 🚀 Launch Checklist

```
[ ] Server deployed & health check passed
[ ] SSL certificate valid
[ ] PostgreSQL healthy & data loaded
[ ] Redis cache working
[ ] Backend API responding
[ ] Flutter baseUrl configured
[ ] APK built & signed
[ ] Myket API key configured
[ ] Database backups scheduled
[ ] Error tracking (Sentry/Crashlytics) configured
[ ] Monitoring scripts active
[ ] 10 test plays completed
[ ] Ready for Myket!
```

---

## ✨ پایان!

```
✅ VPS deployment complete
✅ Zero manual configuration needed
✅ Everything automated
✅ Monitoring active
✅ Backups scheduled
✅ Ready to launch!

🎉 بازی تو حالا آماده است!
```

---

## 📞 Support

اگر مشکل داشتی:
1. Logs را ببینید (بالا ببین)
2. `validate-deployment.sh` اجرا کن
3. اگر هنوز مشکل است → reset کن و دوباره شروع کن

**Time to deployment: 15-20 minutes! 🚀**

