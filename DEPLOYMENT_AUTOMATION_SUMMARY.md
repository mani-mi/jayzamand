# ✅ DEPLOYMENT AUTOMATION COMPLETE
# خودکارسازی استقرار کامل شد

**نسخه**: 1.0  
**تاریخ**: آذر ۱۴۰۵  
**وضعیت**: ✅ تمام‌شده و آماده استفاده

---

## 🎯 چه چیزی اضافه شد؟

### 3 اسکریپت نو:

#### 1️⃣ `setup-environment.sh` (13 KB)
**هدف**: تنظیم متغیرهای محیط و اطلاعات نیاز‌شده

**ویژگی‌ها**:
- ✅ تایید وجود ابزارهای لازم (curl, ssh, openssl)
- ✅ تایید صحت API Token Hetzner
- ✅ درخواست و تایید SSH Key
- ✅ ذخیره متغیرها در `~/.env.vps-deployment`
- ✅ خروجی رنگی و راهنمای مرحله‌به‌مرحله
- ✅ خلاصه‌ی نهایی و بعدی‌ها

**زمان اجرا**: 5 دقیقه  
**نیاز**: Hetzner account + API Token + SSH Key

---

#### 2️⃣ `deploy-master.sh` (17 KB)
**هدف**: خودکار‌کردن کامل استقرار VPS

**فازهای 7‌گانه**:
1. ایجاد سرور در Hetzner
2. اتصال SSH آماده‌سازی
3. نصب Docker و Docker Compose
4. ایجاد رمزهای امنیتی
5. استقرار Application
6. تنظیم SSL Certificate
7. راه‌اندازی Monitoring و Backup

**خروجی**:
- Server IP address
- Backend URL
- Database credentials
- Redis info
- SSL status

**زمان اجرا**: 15 دقیقه  
**نیاز**: Environment variables از `setup-environment.sh`

---

#### 3️⃣ `validate-deployment.sh` (13 KB)
**هدف**: تایید سلامت تمام سرویس‌ها پس از استقرار

**چک‌های 11‌گانه**:
1. ✅ SSH اتصال
2. ✅ Docker نصب شده
3. ✅ تمام Containers روشن
4. ✅ Backend health check
5. ✅ PostgreSQL اتصال
6. ✅ Redis accessible
7. ✅ API endpoints response
8. ✅ SSL certificate
9. ✅ Backend logs (no errors)
10. ✅ Disk usage
11. ✅ Memory usage

**نتیجه**:
- Pass/Fail counter
- مشاکل شناسایی‌شده
- توصیه‌های عیب‌یابی

**زمان اجرا**: 5 دقیقه  
**نیاز**: سرور فعال (از `deploy-master.sh`)

---

## 📂 فایل‌های جدید

```
GAME_PACKAGE/
├── setup-environment.sh            ← NEW: Environment setup
├── deploy-master.sh                ← UPDATED: Added orchestration
├── validate-deployment.sh          ← NEW: Health checks
├── AUTOMATED_DEPLOYMENT_GUIDE_FA.md ← NEW: تمام جزئیات
├── QUICK_DEPLOY_REFERENCE.md       ← NEW: خلاصه سریع
└── backend/
    ├── deploy-vps.sh               ← Existing (called by master)
    ├── generate-secrets.sh         ← Existing (called by master)
    └── ...
```

---

## 🚀 نحوه استفاده

### مسیر کوتاه (۲۵ دقیقه):

```bash
# 1. Setup environment
cd /path/to/GAME_PACKAGE
./setup-environment.sh

# 2. Deploy
source ~/.env.vps-deployment
./deploy-master.sh

# 3. Validate
./validate-deployment.sh

# 4. Update Flutter
nano hads_project/lib/services/api_service.dart
# Change: const baseUrl = 'https://api.yourgame.com';

# 5. Build & Upload
cd hads_project
flutter build apk --release
# Upload APK to Myket
```

### مسیر کامل (با تفاصیل):

1. **خواندن راهنما**: `AUTOMATED_DEPLOYMENT_GUIDE_FA.md` (۱۵ دقیقه)
2. **تنظیم**: `./setup-environment.sh` (۵ دقیقه)
3. **استقرار**: `./deploy-master.sh` (۱۵ دقیقه)
4. **اعتبارسنجی**: `./validate-deployment.sh` (۵ دقیقه)
5. **تنظیم Flutter**: بروزرسانی baseUrl (۵ دقیقه)
6. **Build**: `flutter build apk --release` (۴۵ دقیقه)
7. **آپلود**: Myket (۲-۷ روز for approval)

---

## 🔄 جریان خودکارسازی

```
START
  ↓
./setup-environment.sh
  ├─ Check prerequisites
  ├─ Verify Hetzner token
  ├─ Load SSH key
  ├─ Ask for domain & email
  └─ Save ~/.env.vps-deployment
  ↓
source ~/.env.vps-deployment
  ↓
./deploy-master.sh
  ├─ Phase 1: Create server
  ├─ Phase 2: Wait for SSH
  ├─ Phase 3: Install Docker
  ├─ Phase 4: Generate secrets
  ├─ Phase 5: Deploy app
  ├─ Phase 6: Setup SSL
  ├─ Phase 7: Setup monitoring
  └─ Save .server-info & .secrets
  ↓
./validate-deployment.sh
  ├─ Check 11 health metrics
  ├─ Verify all containers
  ├─ Test API endpoints
  └─ Report pass/fail
  ↓
Update Flutter baseUrl
  ↓
flutter build apk --release
  ↓
Upload to Myket
  ↓
LAUNCH! 🎉
```

---

## 📊 توازن زمان استقرار

| مرحله | زمان | توضیح |
|------|------|------|
| setup-environment.sh | 5 دقیقه | تنظیم اطلاعات |
| deploy-master.sh | 15 دقیقه | استقرار کامل |
| validate-deployment.sh | 5 دقیقه | تایید سلامت |
| Update Flutter | 5 دقیقه | baseUrl بروزرسانی |
| Build APK | 45 دقیقه | (اولین بار) |
| **کل** | **75 دقیقه** | شامل اولین بیلد APK |

---

## 🔐 امنیت

### فایل‌های محرمانه:

```bash
~/.env.vps-deployment     # متغیرهای محیط (600 permissions)
GAME_PACKAGE/.secrets     # رمزهای Database (600 permissions)
GAME_PACKAGE/.server-info # اطلاعات سرور (600 permissions)
~/.ssh/vps_key            # SSH Private Key (600 permissions)
```

### نکات مهم:

✅ **نکنید commit کنید:**
```bash
echo ".secrets" >> .gitignore
echo ".server-info" >> .gitignore
```

✅ **Backup امن کنید:**
- `.secrets` را ذخیره کنید
- SSH key را backup کنید
- Server IP را یادداشت کنید

✅ **تغییر رمزهای پیش‌فرض:**
```bash
ssh -i ~/.ssh/vps_key root@SERVER_IP
# Change DB password, Redis password, etc.
```

---

## ✨ ویژگی‌های خودکارسازی

### ✅ خودکار

- Server provisioning
- Docker installation
- Database initialization
- SSL certificate request
- Health monitoring setup
- Backup scheduling
- Nginx configuration

### ⚙️ نیمه‌خودکار

- DNS configuration (manual)
- Flutter baseUrl (manual edit)
- APK build (manual command)
- Myket upload (manual)

### 📋 دستی

- API key configuration (optional)
- Monitoring alerts setup (optional)
- Advanced scaling (optional)

---

## 🆘 اگر مشکل دارید

### مشکلات متداول:

1. **API Token نامعتبر**
   ```bash
   ./setup-environment.sh
   # ایجاد token جدید
   ```

2. **SSH اتصال نمی‌شود**
   ```bash
   ssh -i ~/.ssh/vps_key root@SERVER_IP
   # منتظر 2-3 دقیقه باشید
   ```

3. **Containers شروع نمی‌شوند**
   ```bash
   ./validate-deployment.sh
   # مشاهده logs و مشکلات
   ```

4. **Backend غیرفعال**
   ```bash
   curl https://api.yourgame.com/health
   # بررسی SSL و DNS
   ```

### راهنماهای کامل:

📖 **AUTOMATED_DEPLOYMENT_GUIDE_FA.md** - تمام جزئیات (۳۰۰۰+ خط)

📖 **VPS_OPERATIONS_GUIDE_FA.md** - نگهداری و مراقبت

📖 **QUICK_DEPLOY_REFERENCE.md** - خلاصه سریع

---

## 🎓 چگونه کار می‌کنند

### setup-environment.sh

```bash
1. بررسی ابزارهای لازم (curl, ssh, etc.)
2. دریافت Hetzner API Token
3. تایید token
4. درخواست اطلاعات (location, server type, SSH key)
5. بررسی SSH key
6. ذخیره متغیرها در ~/.env.vps-deployment
7. نمایش بعدی‌ها
```

### deploy-master.sh

```bash
1. بارگذاری متغیرها از ~/.env.vps-deployment
2. ایجاد server در Hetzner
3. انتظار برای SSH ready
4. SSH به سرور و نصب Docker
5. ایجاد رمزهای امنیتی
6. کپی فایل‌ها و docker-compose up
7. انتظار برای سلامت backend
8. نصب Certbot و SSL
9. تنظیم health check و backup cron
10. نمایش اطلاعات خروجی
```

### validate-deployment.sh

```bash
1. بارگذاری اطلاعات سرور
2. تست SSH اتصال
3. بررسی Docker نصب
4. بررسی containers روشن
5. تست backend health
6. تست database اتصال
7. تست Redis ping
8. تست API endpoints
9. بررسی SSL certificate
10. بررسی logs
11. بررسی disk و memory
12. نمایش خلاصه pass/fail
```

---

## 📈 بعد از استقرار

### فوری (ساعت اول):
- ✅ Update Flutter baseUrl
- ✅ Build & test APK locally
- ✅ Test backend API endpoints

### امروز (روز اول):
- ✅ Upload APK to Myket
- ✅ Configure Myket IAP products
- ✅ Set up error tracking (Sentry)

### این هفته:
- ✅ Beta testing with users
- ✅ Monitor logs and metrics
- ✅ Fix any issues

### این ماه:
- ✅ Myket approval (2-7 days)
- ✅ Public release
- ✅ Monitor user activity
- ✅ Scale if needed

---

## 💡 نکات طلایی

1. **متغیرهای محیط را ذخیره کنید**
   ```bash
   # آن‌ها دوباره‌ی آن را نمی‌خواهید!
   cat ~/.env.vps-deployment
   ```

2. **رمزهای امنیتی را backup کنید**
   ```bash
   cp GAME_PACKAGE/.secrets ~/backup-secrets.txt
   chmod 600 ~/backup-secrets.txt
   ```

3. **DNS را بزودی تنظیم کنید**
   ```bash
   # SSL برای این منتظر می‌ماند
   # 24-48 ساعت برای propagation
   ```

4. **Backups را تست کنید**
   ```bash
   # مطمئن شوید restore کار می‌کند
   ```

5. **Monitoring تنظیم کنید**
   ```bash
   # پیش‌فرض: health check هر 5 دقیقه
   # اختیاری: Sentry error tracking
   ```

---

## 📞 پشتیبانی

### مستندات:
- 📖 `AUTOMATED_DEPLOYMENT_GUIDE_FA.md` - کامل
- 📖 `QUICK_DEPLOY_REFERENCE.md` - سریع
- 📖 `VPS_START_HERE_FA.md` - شروع
- 📖 `VPS_OPERATIONS_GUIDE_FA.md` - نگهداری

### Community:
- 🌐 Hetzner: https://community.hetzner.cloud
- 🌐 Docker: https://forums.docker.com
- 🌐 Stack Overflow: `hetzner-cloud` tag

### SSH Access:
```bash
ssh -i ~/.ssh/vps_key root@SERVER_IP
# تمام اطلاعات در .server-info
```

---

## ✅ نتیجه‌گیری

### قبل:
- ❌ ۳-۴ ساعت تنظیم دستی
- ❌ خطاهای انسانی
- ❌ مستندات پیچیده
- ❌ فرآیند نامشخص

### بعد:
- ✅ ۲۵ دقیقه استقرار
- ✅ خودکار و قابل‌تکرار
- ✅ راهنماهای جامع
- ✅ فرآیند واضح

---

## 🎉 شروع کنید!

```bash
cd /path/to/GAME_PACKAGE

# خط اول:
./setup-environment.sh

# بقیه‌ی راهنمایی توسط script انجام می‌شود! 🚀
```

---

**خوش به سر! 🌟**

**نسخه**: 1.0  
**تاریخ**: آذر ۱۴۰۵  
**وضعیت**: ✅ تمام‌شده و آماده

For detailed setup: See `AUTOMATED_DEPLOYMENT_GUIDE_FA.md`
