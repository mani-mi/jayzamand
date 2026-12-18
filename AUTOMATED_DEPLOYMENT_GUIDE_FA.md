# 🚀 راهنمای استقرار خودکار VPS
# Automated VPS Deployment Guide

**نسخه**: 1.0  
**زبان**: فارسی (Farsi)  
**تاریخ**: آذر ۱۴۰۵  
**وضعیت**: ✅ تمام‌شده

---

## 📋 فهرست محتویات

1. [نمای کلی](#نمای-کلی)
2. [شرایط پیش‌نیاز](#شرایط-پیش‌نیاز)
3. [مرحله ۱: تنظیم Environment](#مرحله-۱-تنظیم-environment)
4. [مرحله ۲: استقرار خودکار](#مرحله-۲-استقرار-خودکار)
5. [مرحله ۳: اعتبارسنجی استقرار](#مرحله-۳-اعتبارسنجی-استقرار)
6. [مرحله ۴: تنظیم Flutter](#مرحله-۴-تنظیم-flutter)
7. [عیب‌یابی و راه‌حل‌ها](#عیب‌یابی-و-راه‌حل‌ها)
8. [نکات مهم امنیتی](#نکات-مهم-امنیتی)

---

## نمای کلی

این راهنما فرایند استقرار کامل سرور VPS بر روی **Hetzner Cloud** را خودکار می‌سازد.

### 🎯 اهداف
- ✅ ایجاد سرور در Hetzner
- ✅ نصب Docker و Docker Compose
- ✅ استقرار PostgreSQL، Redis و Backend
- ✅ تنظیم SSL Certificate
- ✅ راه‌اندازی Monitoring و Backup
- ✅ تایید سلامت تمام سرویس‌ها

### ⏱️ مدت زمان کل
**30-45 دقیقه** (شامل تنظیمات اولیه و راه‌اندازی)

### 💰 هزینه
- **تنظیمات**: €1-3 (یکبار)
- **ماهانه**: €10.49 (cx21) یا €20.99 (cx31)

---

## شرایط پیش‌نیاز

### ✅ حساب و دسترسی‌ها

1. **حساب Hetzner Cloud**
   - ایجاد حساب: https://console.hetzner.cloud/
   - تایید ایمیل
   - اضافه کردن روش پرداخت

2. **API Token از Hetzner**
   - Console → Project → API Tokens
   - Create Token → Copy Token
   - ذخیره کردن برای استفاده بعدی

3. **Domain Name** (اختیاری اما توصیه‌شده)
   - مثال: `api.yourgame.com`
   - DNS support (NameCheap, Cloudflare, etc.)

### 🔧 نرم‌افزار روی دستگاه محلی

```bash
# macOS
brew install curl openssh netcat openssl

# Ubuntu/Debian
sudo apt-get install -y curl openssh-client netcat-openbsd openssl

# Windows (با Git Bash)
# یا استفاده از WSL (Windows Subsystem for Linux)
```

### 🔑 کلید SSH

**اگر کلید SSH ندارید:**

```bash
# ایجاد کلید جدید
ssh-keygen -t ed25519 -f ~/.ssh/vps_key -C "your-email@example.com"

# تایید ایجاد (output باید این‌گونه باشد)
# Your identification has been saved in /Users/you/.ssh/vps_key
# Your public key has been saved in /Users/you/.ssh/vps_key.pub
```

**اگر قبلاً کلید دارید:**

```bash
# کلید موجود را استفاده کنید
# معمولاً: ~/.ssh/id_rsa یا ~/.ssh/id_ed25519
```

---

## مرحله ۱: تنظیم Environment

### 1️⃣ اجرای اسکریپت تنظیم

```bash
# به دایرکتوری GAME_PACKAGE بروید
cd /path/to/GAME_PACKAGE

# اسکریپت تنظیم را اجرا کنید
./setup-environment.sh
```

### 2️⃣ پاسخ به سوالات

اسکریپت سوالات زیر را می‌پرسد:

**الف. Hetzner Configuration**
```
Hetzner API Token: [وارد کنید، مخفی نمایش داده می‌شود]
Hetzner location [nbg1]: 
  → fbg1 (Germany)
  → fsn1 (Germany)  
  → ash (US-East)
  → hel (Finland)
  
Server type [cx21]:
  → cx21 (€10.49/mo) - For MVP/testing
  → cx31 (€20.99/mo) - For 10K+ DAU
  → cx41 (€40.99/mo) - For 50K+ DAU
```

**ب. SSH Key**
```
Path to SSH private key [~/.ssh/vps_key]: 
  → اگر کلید دارید، مسیر را وارد کنید
  → Public key خودکار بارگذاری می‌شود
```

**ج. Domain & SSL**
```
Domain name for backend [api.game.local]: 
  → مثال: api.yourgame.com
  → یا api.game.local (تمام DNS‌ها)
  
Email for SSL certificate [admin@example.com]:
  → ایمیل برای Let's Encrypt
```

**د. Myket (اختیاری)**
```
Myket API Key [skip]:
  → اگر دارید، وارد کنید
  → اگر ندارید، Skip کنید (Enter)
  → بعداً می‌توانید اضافه کنید
```

**ه. Sentry (اختیاری)**
```
Sentry DSN [skip]:
  → اگر دارید، وارد کنید
  → اگر ندارید، Skip کنید
  → برای error tracking بعداً تنظیم کنید
```

### 3️⃣ نتیجه

```
✅ Environment variables saved to: ~/.env.vps-deployment

🚀 NEXT STEPS
1. Load environment variables:
   source ~/.env.vps-deployment
   
2. Run deployment:
   ./deploy-master.sh
```

---

## مرحله ۲: استقرار خودکار

### 1️⃣ بارگذاری Environment Variables

```bash
# متغیرهای محیط را بارگذاری کنید
source ~/.env.vps-deployment

# تایید بارگذاری
echo $HETZNER_API_TOKEN  # باید توکن را نمایش دهد (با * پنهان)
```

### 2️⃣ اجرای استقرار

```bash
# به دایرکتوری GAME_PACKAGE بروید
cd /path/to/GAME_PACKAGE

# اسکریپت استقرار را شروع کنید
./deploy-master.sh
```

### 3️⃣ فازهای استقرار

اسکریپت 7 فاز را اجرا می‌کند:

**📍 فاز ۱: ایجاد سرور Hetzner**
```
✅ Creating SSH key in Hetzner...
✅ SSH key created: ID=12345678
✅ Creating server...
✅ Server created: ID=98765432
✅ Server running: 123.45.67.89
```

**🔐 فاز ۲: اتصال SSH آماده**
```
✅ Waiting for SSH to be ready...
✅ SSH is ready!
```

**🖥️ فاز ۳: تنظیم سرور**
```
✅ Updating system packages...
✅ Docker installed
✅ Docker Compose installed
✅ Directory created
```

**🔑 فاز ۴: ایجاد رمزهای امنیتی**
```
✅ Generating secure secrets...
✅ Secrets generated
✅ Secrets saved securely
```

**📦 فاز ۵: استقرار Application**
```
✅ Creating .env file...
✅ Files copied
✅ Services started
✅ Backend is healthy!
```

**🔒 فاز ۶: تنظیم SSL**
```
✅ Installing Certbot...
✅ Requesting SSL certificate...
✅ SSL certificate installed
✅ Nginx configured with SSL
```

**📊 فاز ۷: تنظیم Monitoring**
```
✅ Health check cron installed
✅ Backup cron installed
```

### 4️⃣ نتیجه نهایی

```
✅ DEPLOYMENT COMPLETE!

📊 Server Information:
  • IP Address: 123.45.67.89
  • Domain: api.yourgame.com
  • API URL: https://api.yourgame.com

📱 Flutter Configuration:
  Update lib/services/api_service.dart:
  const baseUrl = 'https://api.yourgame.com';

🚀 Next Steps:
  1. Update Flutter baseUrl
  2. Build APK: flutter build apk --release
  3. Test backend: https://api.yourgame.com/health
  4. Upload to Myket
  5. Launch!
```

### 📝 ذخیره اطلاعات مهم

```bash
# اطلاعات سرور در این فایل ذخیره می‌شود
cat .server-info
# Output:
# SERVER_ID=98765432
# SERVER_IP=123.45.67.89
# SSH_KEY_ID=12345678
# DOMAIN_NAME=api.yourgame.com

# رمزهای امنیتی در این فایل ذخیره می‌شوند
cat .secrets
# Output:
# DB_PASSWORD=...
# REDIS_PASSWORD=...
# JWT_SECRET=...
# ENCRYPTION_KEY=...
```

---

## مرحله ۳: اعتبارسنجی استقرار

### 1️⃣ اجرای اعتبارسنج

```bash
cd /path/to/GAME_PACKAGE
./validate-deployment.sh
```

### 2️⃣ چک‌های اعتبارسنج

**🔌 اتصالات**
```
✅ SSH is reachable on 123.45.67.89:22
```

**🐳 Docker**
```
✅ Docker is installed
✅ Backend container is running
✅ PostgreSQL container is running
✅ Redis container is running
✅ Nginx container is running
```

**❤️ سلامت Backend**
```
✅ Backend health check passed (HTTP)
```

**💾 پایگاه داده**
```
✅ PostgreSQL is accessible
✅ Database tables are initialized
```

**📍 Redis**
```
✅ Redis is accessible
```

**🌐 API Endpoints**
```
✅ GET /health endpoint is working
✅ POST /api/auth/register endpoint is responding
✅ GET /api/leaderboard endpoint is responding
```

**🔐 SSL**
```
✅ SSL certificate exists for api.yourgame.com
✅ SSL certificate expires: ...
```

**📊 منابع**
```
✅ Disk usage is healthy (45%)
✅ Memory usage is healthy (60%)
```

### 3️⃣ نتیجه

```
✅ VALIDATION SUMMARY
✅ Passed: 20
❌ Failed: 0

🎉 All checks passed! Your VPS is ready.

📱 Flutter Configuration:
  const baseUrl = 'https://api.yourgame.com';

🧪 Test the backend:
  curl https://api.yourgame.com/health

🚀 Next Steps:
  1. Update Flutter baseUrl
  2. Build APK
  3. Upload to Myket
  4. Launch!
```

---

## مرحله ۴: تنظیم Flutter

### 1️⃣ بروز رسانی BaseUrl

```bash
# فایل را باز کنید
nano GAME_PACKAGE/hads_project/lib/services/api_service.dart

# این خط را پیدا کنید (حدود خط ۱۴):
# const String baseUrl = 'http://localhost:3000';

# آن را اصلاح کنید:
const String baseUrl = 'https://api.yourgame.com';

# ذخیره: Ctrl+X → Y → Enter
```

### 2️⃣ Build APK

```bash
# به دایرکتوری Flutter بروید
cd GAME_PACKAGE/hads_project

# Package ها را بروزرسانی کنید
flutter pub get

# Build APK
flutter build apk --release

# نتیجه: build/app/outputs/flutter-app.apk
# حجم تقریبی: 50-70 MB
```

### 3️⃣ آپلود به Myket

- فایل APK را آماده کنید: `build/app/outputs/flutter-app.apk`
- به https://seller.myket.ir بروید
- Login کنید
- App جدید ایجاد کنید
- APK را آپلود کنید
- انتظار تایید: 2-7 روز

---

## عیب‌یابی و راه‌حل‌ها

### ❌ خطا: API Token نامعتبر

**نشانه:**
```
❌ API token is invalid or unreachable
```

**راه‌حل:**
1. دوباره به https://console.hetzner.cloud بروید
2. Token جدید ایجاد کنید
3. اسکریپت را دوباره اجرا کنید

```bash
export HETZNER_API_TOKEN='new-token-here'
./setup-environment.sh
```

---

### ❌ خطا: SSH اتصال برقرار نمی‌شود

**نشانه:**
```
❌ SSH not reachable after 2 minutes
```

**راه‌حل:**
1. مطمئن شوید SSH key صحیح است
2. منتظر 2-3 دقیقه بیشتر باشید
3. دوباره اسکریپت را اجرا کنید

```bash
# تست دستی
ssh -i ~/.ssh/vps_key root@123.45.67.89

# اگر کار کرد:
./deploy-master.sh
```

---

### ❌ خطا: Docker سرویس‌ها شروع نمی‌شوند

**نشانه:**
```
❌ Backend container is not running
```

**راه‌حل:**
```bash
# SSH به سرور
ssh -i ~/.ssh/vps_key root@123.45.67.89

# بررسی logs
docker-compose -f /app/docker-compose.prod.yml logs

# restart کنید
docker-compose -f /app/docker-compose.prod.yml restart

# تایید
docker ps
```

---

### ❌ خطا: SSL certificate ثبت نمی‌شود

**نشانه:**
```
⚠️  SSL certificate not found
```

**راه‌حل:**
1. DNS را تنظیم کنید (نام‌دامن را به IP سرور اشاره دهید)
2. 24-48 ساعت منتظر بمانید
3. دوباره اجرا کنید

```bash
# تست DNS
nslookup api.yourgame.com

# اگر IP سرور را نمایش داد، OK است
# منتظر 24-48 ساعت باشید
```

---

### ❌ خطا: PostgreSQL اتصال برقرار نمی‌شود

**نشانه:**
```
❌ PostgreSQL is not accessible
```

**راه‌حل:**
```bash
# SSH به سرور
ssh -i ~/.ssh/vps_key root@123.45.67.89

# بررسی container
docker ps | grep postgres

# logs
docker logs postgres

# اگر password مشکل است:
docker-compose -f /app/docker-compose.prod.yml down
docker-compose -f /app/docker-compose.prod.yml up -d postgres

# wait 10 seconds
sleep 10

# test connection
docker exec postgres psql -U game_user -d game_production -c 'SELECT 1;'
```

---

## نکات مهم امنیتی

### 🔐 حفاظت رمزهای امنیتی

```bash
# فایل .secrets را محافظت کنید
chmod 600 .secrets
chmod 600 .server-info

# Backup امن کنید
# و در جای امن ذخیره کنید (password manager, etc.)

# هرگز commit نکنید
echo ".secrets" >> .gitignore
echo ".server-info" >> .gitignore
```

---

### 🚨 تغییر رمزهای پیش‌فرض

```bash
# SSH به سرور
ssh -i ~/.ssh/vps_key root@123.45.67.89

# رمز PostgreSQL را تغییر دهید
docker exec postgres psql -U postgres -c \
  "ALTER USER game_user WITH PASSWORD 'new-password';"

# .env را بروزرسانی کنید
nano /app/.env
# DB_PASSWORD=new-password

# restart
docker-compose -f /app/docker-compose.prod.yml restart backend
```

---

### 🔒 Firewall تنظیمات

```bash
# SSH به سرور
ssh -i ~/.ssh/vps_key root@123.45.67.89

# UFW فعال کنید
ufw enable

# پورت‌های لازم را باز کنید
ufw allow 22/tcp    # SSH
ufw allow 80/tcp    # HTTP
ufw allow 443/tcp   # HTTPS

# تایید
ufw status
```

---

### 📋 بررسی‌های منظم

**روزانه:**
```bash
# Backend health
curl https://api.yourgame.com/health

# Logs
ssh -i ~/.ssh/vps_key root@123.45.67.89 \
  'docker-compose -f /app/docker-compose.prod.yml logs --tail 50'
```

**هفتگی:**
```bash
# Disk space
ssh -i ~/.ssh/vps_key root@123.45.67.89 \
  'df -h /'

# Services status
./validate-deployment.sh

# Backups exist
ssh -i ~/.ssh/vps_key root@123.45.67.89 \
  'ls -lh /app/backups/ | head'
```

**ماهانه:**
```bash
# Update system
ssh -i ~/.ssh/vps_key root@123.45.67.89 \
  'apt-get update && apt-get upgrade -y'

# Review logs for errors
ssh -i ~/.ssh/vps_key root@123.45.67.89 \
  'docker-compose -f /app/docker-compose.prod.yml logs | grep error | wc -l'
```

---

## 📚 منابع اضافی

### راهنماهای مرتبط
- 📖 `VPS_START_HERE_FA.md` - نمای کلی و فصل‌بندی
- 📖 `VPS_DEPLOYMENT_GUIDE_FA.md` - راهنمای کامل (فاز‌ها و جزئیات)
- 📖 `VPS_OPERATIONS_GUIDE_FA.md` - عملیات روزمره و نگهداری
- 📖 `INTEGRATION_CHECKLIST_FA.md` - چک‌لیست تکمیل (64 مورد)

### Hetzner Cloud
- 🌐 Console: https://console.hetzner.cloud
- 📖 Documentation: https://docs.hetzner.cloud
- 💬 Community: https://community.hetzner.cloud

### Docker
- 🌐 Documentation: https://docs.docker.com
- 📖 Compose: https://docs.docker.com/compose

### SSL/Let's Encrypt
- 🌐 Certbot: https://certbot.eff.org
- 📖 Documentation: https://letsencrypt.org/docs

---

## ✅ چک‌لیست نهایی

```
[ ] Hetzner حساب ایجاد شد
[ ] API Token دریافت شد
[ ] SSH Key ایجاد شد
[ ] Domain ثبت شد
[ ] setup-environment.sh اجرا شد
[ ] deploy-master.sh اجرا شد
[ ] validate-deployment.sh موفق بود
[ ] Flutter baseUrl بروزرسانی شد
[ ] APK build شد
[ ] APK به Myket آپلود شد
[ ] SSL certificate فعال است
[ ] Monitoring راه‌اندازی شد
[ ] Backups تایید شد
```

---

## 📞 پشتیبانی و مساعدت

### اگر مشکل دارید:

1. **بررسی خودکار:** `./validate-deployment.sh`
2. **Logs مشاهده کنید:**
   ```bash
   ssh -i ~/.ssh/vps_key root@SERVER_IP \
     'docker-compose -f /app/docker-compose.prod.yml logs'
   ```
3. **راهنماهای عیب‌یابی** را در بالا مشاهده کنید
4. **Community Hetzner** یا **Docker** را جستجو کنید

---

## 🎉 تبریک!

شما اکنون یک سرور VPS کاملاً کاربردی دارید! 

### بعدی‌ها:
- ✅ Flutter APK را بسازید
- ✅ به Myket آپلود کنید
- ✅ تست بتای را اجرا کنید
- ✅ Public release را منتشر کنید
- ✅ Monitoring را کنترل کنید

**خوش به سر، توسعه‌دهنده! 🚀**

---

**آخرین بروزرسانی**: آذر ۱۴۰۵  
**نسخه**: 1.0  
**نویسندگان**: Development Team
