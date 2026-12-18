# 🚀 راهنمای کامل: از صفر تا راه‌اندازی VPS

## 📋 فهرست مطالب

1. [نیازمندی‌ها](#نیازمندی‌ها)
2. [هزینه و زمان](#هزینه-و-زمان)
3. [مرحله‌به‌مرحله راه‌اندازی](#مرحله‌به‌مرحله-راه‌اندازی)
4. [تست و راستی‌آزمایی](#تست-و-راستی‌آزمایی)
5. [مشکل‌گیری](#مشکل‌گیری)
6. [پس از راه‌اندازی](#پس-از-راه‌اندازی)

---

## ❓ این راهنما برای چه کسی است؟

**برای:** شخصی که می‌خواهد بازی "جوایز میلیونی" را روی **سرور شخصی** (VPS) راه‌اندازی کند

**مزایا:**
- کنترل کامل بر data
- درخواست‌های قانونی راحت‌تر (نسبت به Firebase)
- هزینه پایین‌تر برای داو > 1000
- سرعت بیشتر (Local database)

**معایب:**
- خودمان مسئول backup و security
- نیاز به technical knowledge
- نیاز به نظارت روزانه

---

## 💰 هزینه و ⏱️ زمان

### هزینه (ماهانه)

| Item | قیمت |
|------|------|
| **VPS (Hetzner CX21)** | €10 |
| **Domain** | $1-3 |
| **SSL Certificate** | FREE (Let's Encrypt) |
| **Email (optional)** | $1 |
| **Backups (optional)** | FREE (manual) |
| **Total** | **€12-15/ماه** |

### زمان (یکبار)

| مرحله | زمان |
|------|------|
| VPS setup | 30 دقیقه |
| Docker install | 15 دقیقه |
| Clone code | 5 دقیقه |
| Environment setup | 10 دقیقه |
| Docker build | 20 دقیقه |
| Database migrate | 5 دقیقه |
| SSL setup | 10 دقیقه |
| Flutter update | 15 دقیقه |
| Testing | 30 دقیقه |
| **Total** | **2.5-3 ساعت** |

---

## 🔧 نیازمندی‌ها

### قبل از شروع

- [ ] GitHub Account (برای clone کردن code)
- [ ] Domain (مثل yourdomain.com) - **خریدی؟**
- [ ] VPS Account (Hetzner/DigitalOcean/etc)
- [ ] Terminal Access (Mac/Linux/Windows WSL)
- [ ] Flutter SDK نصب شده (برای build APK)
- [ ] Myket API Key (از Myket developer console)

### چیزی که ما فراهم کردیم

```
📦 /mnt/data/GAME_PACKAGE/
├── backend/
│   ├── server.js                 ← Node.js main
│   ├── routes/                   ← 5 route modules
│   ├── services/                 ← Leaderboard, Anti-cheat, Myket
│   ├── middleware/               ← Auth, Rate limiting
│   ├── migrations/               ← Database schema
│   ├── docker-compose.prod.yml   ← Production containers
│   ├── nginx.prod.conf           ← Web server config
│   └── deploy-vps.sh            ← Automated deployment
│
└── hads_project/                 ← Flutter app
    ├── lib/
    │   ├── main.dart
    │   ├── models.dart
    │   └── services/api_service.dart
    └── pubspec.yaml
```

---

## 🚀 مرحله‌به‌مرحله راه‌اندازی

### مرحله 1️⃣: Domain و VPS (15 دقیقه)

#### 1.1 خریدن Domain

```bash
# روی GoDaddy یا Cloudflare
# Domain بخر: yourdomain.com
# Budget: $1-3/سال
```

#### 1.2 خریدن VPS

```bash
# روی Hetzner (بهترین قیمت)
# یا DigitalOcean, Linode, AWS

# بهترین گزینه: Hetzner CX21
# - 2 vCPU
# - 4 GB RAM
# - 40 GB SSD
# - €10/ماه
# - OS: Ubuntu 22.04 LTS
```

#### 1.3 تنظیم DNS

```bash
# روی Domain Provider
# تغییر nameservers به:
# ns1.yourvps.com
# ns2.yourvps.com

# یا اگر DNS روی Hetzner:
# A Record: api.yourdomain.com → YOUR_VPS_IP
# A Record: yourdomain.com → YOUR_VPS_IP

# تست:
nslookup api.yourdomain.com
# باید IP سرور شما برگردد
```

---

### مرحله 2️⃣: SSH و Initial Setup (20 دقیقه)

#### 2.1 اولین بار Connect

```bash
# روی کامپیوتر خود
ssh root@YOUR_VPS_IP
# جواب: بله، من می‌خواهم
```

#### 2.2 Secure Setup

```bash
# 1. Password تغییر دهید
passwd

# 2. User جدید ایجاد کنید
adduser deploy
# جواب: یک password قوی (20+ characters)
# باقی fields: Enter کنید

# 3. Sudo access دهید
usermod -aG sudo deploy

# 4. SSH key setup (optional اما توصیه شده)
# روی کامپیوتر خود:
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_hads
# جواب: passphrase (یا خالی)

# روی سرور (هنوز root):
mkdir -p /home/deploy/.ssh
cat >> /home/deploy/.ssh/authorized_keys << 'EOF'
[Copy content از ~/.ssh/id_hads.pub]
EOF
chmod 700 /home/deploy/.ssh
chmod 600 /home/deploy/.ssh/authorized_keys
chown -R deploy:deploy /home/deploy/.ssh

# 5. Test
ssh deploy@YOUR_VPS_IP
# باید login شد بدون password
```

#### 2.3 Firewall

```bash
# روی سرور
sudo ufw allow 22/tcp    # SSH
sudo ufw allow 80/tcp    # HTTP
sudo ufw allow 443/tcp   # HTTPS
sudo ufw enable
sudo ufw status
```

---

### مرحله 3️⃣: Docker Installation (15 دقیقه)

```bash
# روی سرور (as deploy user)
sudo apt-get update
sudo apt-get upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Add deploy user to docker group
sudo usermod -aG docker deploy
newgrp docker

# Verify
docker --version
docker run hello-world  # باید مثل یک سلام باشد
```

---

### مرحله 4️⃣: Clone Project (5 دقیقه)

```bash
cd /home/deploy
git clone https://github.com/YOUR_USERNAME/hads-game-backend.git

cd hads-game-backend
ls -la

# باید دیده شود:
# ✅ backend/
# ✅ hads_project/
```

---

### مرحله 5️⃣: Environment Setup (10 دقیقه)

#### 5.1 تولید Secret Keys

```bash
cd backend

# روی کامپیوتر خود (نه سرور):
openssl rand -hex 16     # Encryption key
openssl rand -base64 32  # JWT secret
openssl rand -base64 32  # Database password

# کپی کنید (قرار است توی .env استفاده شود)
```

#### 5.2 تهیه .env File

```bash
# روی سرور
cd /home/deploy/hads-game-backend/backend
cp .env.production .env.production.backup
nano .env.production

# تغییرات:
# (پیدا کنید و تغییر دهید)

NODE_ENV=production
PORT=3000
DB_HOST=postgres
DB_PORT=5432
DB_USER=hads_user
DB_PASSWORD=YOUR_32_CHAR_PASSWORD_HERE
DB_NAME=hads_game_db
REDIS_HOST=redis
REDIS_PORT=6379
JWT_SECRET=YOUR_JWT_SECRET_32_CHARS_OR_MORE
ENCRYPTION_KEY=YOUR_HEX_32_CHARS
API_URL=https://api.yourdomain.com
FRONTEND_URL=https://yourdomain.com
MYKET_API_KEY=YOUR_MYKET_KEY_HERE

# Save: Ctrl+O, Enter, Ctrl+X
```

---

### مرحله 6️⃣: Docker Build (20 دقیقه)

```bash
# روی سرور
cd /home/deploy/hads-game-backend/backend

# Build images (این 10-15 دقیقه طول می‌کشه)
docker-compose -f docker-compose.prod.yml build

# بعد ببینید:
# ✅ postgres built
# ✅ redis built
# ✅ hads_backend built
# ✅ nginx built
# ✅ certbot built
```

---

### مرحله 7️⃣: Start Services (5 دقیقه)

```bash
# هنوز در backend/ directory
docker-compose -f docker-compose.prod.yml up -d

# Check status
docker-compose ps

# باید دیده شود:
# STATUS: Up (همه)
```

---

### مرحله 8️⃣: Database Setup (10 دقیقه)

```bash
# منتظر database باشید
sleep 15

# اجرای migrations
docker-compose -f docker-compose.prod.yml exec postgres psql -U hads_user -d hads_game_db < migrations/001_init_schema.sql

# تست
docker-compose exec postgres psql -U hads_user -d hads_game_db

# درون psql:
\dt
# باید 10+ tables دیده شود

# خروج:
\q
```

---

### مرحله 9️⃣: SSL/TLS Certificate (10 دقیقه)

```bash
# درخواست Certificate
docker-compose -f docker-compose.prod.yml run --rm certbot

# Follow prompts:
# 1. Email: your_email@domain.com
# 2. Terms: Agree (A)
# 3. Share email: No (N)

# بعد start Nginx
docker-compose -f docker-compose.prod.yml up -d nginx

# تست
curl https://api.yourdomain.com/health
# باید 200 OK برگردد (شاید timeout کند اول)
```

---

### مرحله 🔟: Flutter Update (20 دقیقه)

#### 10.1 Backend URL

```bash
# روی کامپیوتر خود
nano hads_project/lib/services/api_service.dart

# خط 14، تغییر دهید:
# FROM:
# static const String baseUrl = 'https://api.hads-game.ir';

# TO:
# static const String baseUrl = 'https://api.yourdomain.com';

# Save
```

#### 10.2 Build APK

```bash
cd hads_project

# دانلود dependencies
flutter pub get

# Build APK
flutter build apk --release

# خروجی:
# build/app/outputs/flutter-app.release.apk
# File size: ~90-120 MB

# Check
ls -lh build/app/outputs/flutter-app.release.apk
```

---

## 🧪 تست و راستی‌آزمایی

### Test 1: Backend Health

```bash
# روی کامپیوتر
curl https://api.yourdomain.com/health

# باید جواب دهد:
# {"status":"ok","timestamp":"2024-01-10T...","uptime":...}
```

### Test 2: Questions API

```bash
curl https://api.yourdomain.com/api/game/questions

# باید دهد:
# [{"id":"...","imageUrl":"...","options":[...],...}]
```

### Test 3: User Registration

```bash
curl -X POST https://api.yourdomain.com/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "phoneNumber": "09123456789",
    "name": "علی",
    "sheba": "IR9100000000000000000000",
    "accountName": "علی احمدی"
  }'

# باید دهد:
# {"userId":"...","token":"...","success":true}
```

### Test 4: Flutter App

```bash
# روی گوشی
# 1. نصب APK: adb install build/app/outputs/flutter-app.release.apk
# 2. اپ رو باز کن
# 3. Signup کن
# 4. یک بازی انجام بده
# 5. امتیاز ثبت شود؟
# 6. جدول امتیازات دیده می‌شود؟
```

---

## 🚨 مشکل‌گیری

### مشکل: "Connection refused"

```bash
# حل:
# 1. سرویس running است؟
docker-compose ps

# 2. اگر نه:
docker-compose -f docker-compose.prod.yml up -d

# 3. Logs چی می‌گه؟
docker-compose logs backend
```

### مشکل: "Database password incorrect"

```bash
# حل:
# 1. .env.production درست است؟
cat backend/.env.production | grep DB_PASSWORD

# 2. اگر نه:
nano backend/.env.production
# تغییر دهید

# 3. Restart
docker-compose -f docker-compose.prod.yml down -v
docker-compose -f docker-compose.prod.yml up -d
```

### مشکل: "SSL certificate error"

```bash
# حل:
# 1. Certificate exists?
docker-compose exec nginx ls /etc/letsencrypt/live/api.yourdomain.com/

# 2. اگر نه، دوباره try کنید:
docker-compose -f docker-compose.prod.yml run --rm certbot

# 3. DNS correct است؟
nslookup api.yourdomain.com
```

### مشکل: "Disk full"

```bash
# حل:
docker system prune -af  # حذف old containers/images
df -h                     # چک کنید space
```

---

## ✅ پس از راه‌اندازی

### روزانه

```bash
# 1. Health check
curl https://api.yourdomain.com/health

# 2. جدول امتیازات
# خودکار reset می‌شود 00:00

# 3. Logs
docker-compose logs backend | tail -20
```

### هفتگی

```bash
# Backup database
docker-compose exec postgres pg_dump -U hads_user hads_game_db | gzip > backup_$(date +%Y%m%d).sql.gz
```

### ماهانه

```bash
# SSL renewal
docker-compose -f docker-compose.prod.yml run --rm certbot renew
```

---

## 📊 Monitoring

```bash
# Real-time stats
docker stats

# Check container status
docker-compose ps

# View logs
docker-compose logs -f backend
```

---

## 🎉 بازی آماده‌ست!

```
✅ VPS راه‌اندازی شد
✅ Database تنظیم شد
✅ Backend running
✅ SSL active
✅ Flutter connected
✅ APK built
↓
📱 نصب روی گوشی
↓
🎮 Test بازی
↓
✅ Ready?
↓
📤 Upload to Myket
↓
🎊 LAUNCH!
```

---

## 🆘 کمک

اگر مشکلی داشتی:

1. **Logs رو ببینید:**
   ```bash
   docker-compose logs backend | grep -i "error"
   ```

2. **Specific error گوگل کنید** (+ "docker" یا "postgres")

3. **Files رو چک کنید:**
   - `.env.production` - Secrets OK?
   - `docker-compose.prod.yml` - Valid YAML?
   - `migrations/001_init_schema.sql` - Database schema OK?

4. **من کمک کنم:** 🚀

---

## 📚 مستندات بیشتر

```
📖 VPS_DEPLOYMENT_GUIDE_FA.md         ← تفصیلی (Step-by-step)
📖 VPS_OPERATIONS_GUIDE_FA.md         ← بعد از launch (Maintenance)
📖 FLUTTER_VPS_INTEGRATION.md         ← Flutter تغییرات
📖 INTEGRATION_CHECKLIST_FA.md        ← Checklist کامل
📖 backend/QUICK_START.md             ← Backend specific
📖 backend/README.md                  ← Full documentation
```

---

**خوشحالم کمک کردم! بازی موفق باشه!** 🎉🚀
