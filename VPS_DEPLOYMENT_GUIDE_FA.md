# 🚀 راهنمای کامل VPS Deployment برای بازی جوایز میلیونی

## ⏱️ زمان کل: 2-3 ساعت

---

## 📋 پیش‌نیازها

### 1. دامنه (Domain)
```bash
# خریدی دامنه؟ مثل yourdomain.com
# Point DNS to your VPS IP:
#   A record: api.yourdomain.com → YOUR_VPS_IP
#   A record: yourdomain.com → YOUR_VPS_IP

# تست DNS:
nslookup api.yourdomain.com
```

### 2. VPS (Virtual Private Server)
```bash
بهترین گزینه‌ها:
- Hetzner CX21: €10/ماه (توصیه شده)
- DigitalOcean: $12/ماه
- AWS t3.medium: ~$30/ماه
- Linode: $12/ماه

نیازمندی‌ها:
✅ 2 vCPU (یا بیشتر)
✅ 4-8 GB RAM
✅ 40+ GB SSD
✅ Ubuntu 22.04 LTS یا CentOS 8+
```

---

## 🔧 مرحله 1: راه‌اندازی VPS (30 دقیقه)

### گام 1.1: دسترسی اولیه
```bash
# روی صفحه شما (Local Machine)
ssh root@YOUR_VPS_IP

# تغییر password
passwd

# ایجاد user جدید
adduser deploy
usermod -aG sudo deploy
su deploy

# تست sudo
sudo whoami
# Output: root (بدون password)
```

### گام 1.2: بروزرسانی سیستم
```bash
sudo apt-get update
sudo apt-get upgrade -y
sudo apt-get install -y curl wget git vim htop

# تنظیم firewall
sudo ufw allow 22
sudo ufw allow 80
sudo ufw allow 443
sudo ufw enable
sudo ufw status
```

### گام 1.3: نصب Docker
```bash
# دانلود و نصب Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# اضافه کردن user به docker group
sudo usermod -aG docker deploy
newgrp docker

# تست Docker
docker --version
docker run hello-world
```

### گام 1.4: نصب Docker Compose
```bash
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
docker-compose --version
```

---

## 📂 مرحله 2: Clone Project (5 دقیقه)

```bash
# روی VPS
cd ~
git clone https://github.com/yourusername/hads-game-backend.git
cd hads-game-backend

# یا اگر private repository:
git clone git@github.com:yourusername/hads-game-backend.git
# (نیاز به SSH key)
```

---

## ⚙️ مرحله 3: تنظیم Environment (10 دقیقه)

```bash
# تهیه .env.production
cd backend
cp .env.production .env.production.backup
nano .env.production

# تغییرات لازم:
# 1. DATABASE PASSWORD (رشته 32 کاراکتری قوی):
DB_PASSWORD=your_very_secure_password_32_chars_min_12345678

# 2. JWT_SECRET (کلید رمزگذاری، 32+ کاراکتر):
JWT_SECRET=your_jwt_secret_key_32_chars_or_more_1234567890

# 3. ENCRYPTION_KEY (32 کاراکتر hex):
# روش تولید:
openssl rand -hex 16
# Output: a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6
ENCRYPTION_KEY=a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6

# 4. API_URL:
API_URL=https://api.yourdomain.com

# 5. FRONTEND_URL:
FRONTEND_URL=https://yourdomain.com

# 6. MYKET_API_KEY (از Myket developer console):
MYKET_API_KEY=your_myket_api_key

# Save: Ctrl+O, Enter, Ctrl+X
```

---

## 🐳 مرحله 4: Docker Compose Setup (20 دقیقه)

```bash
# هنوز در backend/ directory
cd backend

# بناء images
docker-compose -f docker-compose.prod.yml build
# این 10-15 دقیقه طول می‌کشه

# شروع containers
docker-compose -f docker-compose.prod.yml up -d

# تست
docker-compose ps
# باید تمام containers "Up" باشند

# تست database
docker-compose logs postgres
# باید "ready to accept connections" دیده شود
```

---

## 📊 مرحله 5: Database Migrations (10 دقیقه)

```bash
# اجرای SQL migration
docker-compose -f docker-compose.prod.yml exec postgres psql -U hads_user -d hads_game_db < migrations/001_init_schema.sql

# تست database
docker-compose -f docker-compose.prod.yml exec postgres psql -U hads_user -d hads_game_db

# در prompt:
\dt
# باید تمام tables را ببینید

\q
# خروج
```

---

## 🏥 مرحله 6: Health Check (5 دقیقه)

```bash
# تست backend
curl http://localhost:3000/health
# Output:
# {"status":"ok","timestamp":"2024-01-10T10:30:00.000Z","uptime":125}

# تست database
curl -X GET http://localhost:3000/api/game/questions
# باید questions array برگرداند

# تست logs
docker-compose logs -f backend
# Ctrl+C برای خروج
```

---

## 🔒 مرحله 7: SSL/TLS Certificate (10 دقیقه)

```bash
# اولین بار Let's Encrypt درخواست
docker-compose -f docker-compose.prod.yml run --rm certbot

# سپس Nginx:
docker-compose -f docker-compose.prod.yml up -d nginx

# تست HTTPS
curl https://api.yourdomain.com/health

# تجدید خودکار (هر ماه)
# بیرون از docker:
0 0 1 * * docker-compose -f /path/to/docker-compose.prod.yml run --rm certbot renew
```

---

## 📱 مرحله 8: تغییرات Flutter (15 دقیقه)

### تغییر 1: Backend URL
```dart
// lib/services/api_service.dart

class ApiService {
  // بجای:
  // static const String baseUrl = 'https://api.hads-game.ir';
  
  // تغییر به:
  static const String baseUrl = 'https://api.yourdomain.com';
}
```

### تغییر 2: بناء APK
```bash
cd ../hads_project

# دانلود dependencies
flutter pub get

# بناء APK
flutter build apk --release

# Output:
# build/app/outputs/flutter-app.release.apk
```

---

## 🧪 مرحله 9: تست End-to-End (30 دقیقه)

### تست 1: Signup
```bash
curl -X POST http://api.yourdomain.com/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "phoneNumber": "09123456789",
    "name": "علی",
    "sheba": "IR9100000000000000000000",
    "accountName": "علی احمدی"
  }'
```

### تست 2: Login
```bash
curl -X POST http://api.yourdomain.com/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber": "09123456789"}'
```

### تست 3: Submit Score
```bash
TOKEN="your_jwt_token_from_login"

curl -X POST http://api.yourdomain.com/api/game/submit-score \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "score": 85,
    "time": 5000,
    "stage": 1,
    "imageId": "apple",
    "hintsUsed": 0
  }'
```

### تست 4: Leaderboard
```bash
curl http://api.yourdomain.com/api/game/leaderboard
```

---

## 📊 مرحله 10: Monitoring & Maintenance

### مشاهده Logs
```bash
# Real-time logs
docker-compose -f docker-compose.prod.yml logs -f backend

# تاریخچه logs
docker-compose -f docker-compose.prod.yml logs backend | tail -50

# Log specific container
docker-compose logs postgres
```

### Backup Database
```bash
# روزانه backup کن
docker-compose -f docker-compose.prod.yml exec postgres pg_dump -U hads_user hads_game_db > backup_$(date +%Y%m%d).sql

# یا automated:
0 2 * * * docker-compose -f /path/to/docker-compose.prod.yml exec postgres pg_dump -U hads_user hads_game_db > /backups/backup_$(date +\%Y\%m\%d).sql
```

### بررسی Resources
```bash
# CPU و Memory
docker stats

# Disk space
df -h
du -sh .

# Network
netstat -tuln | grep 3000
```

---

## 🚨 Troubleshooting

### مشکل 1: Database Connection Failed
```bash
# علت: PostgreSQL نتوانسته start کند
docker-compose logs postgres

# حل:
docker-compose -f docker-compose.prod.yml down -v  # پاک کردن volumes
docker-compose -f docker-compose.prod.yml up -d postgres
```

### مشکل 2: Port Already in Use
```bash
# علت: پورت 3000 استفاده می‌شود
lsof -i :3000

# حل:
kill -9 <PID>
# یا تغییر پورت در docker-compose
```

### مشکل 3: SSL Certificate Failed
```bash
# علت: DNS یا firewall مشکل دارد
nslookup api.yourdomain.com

# حل:
# 1. DNS record check
# 2. firewall port 80 و 443 باز باشد
sudo ufw allow 80
sudo ufw allow 443
```

### مشکل 4: Backend Crashes
```bash
# Log مشاهده کن
docker-compose logs backend | tail -100

# اگر out of memory:
docker system prune -a

# افزایش swap:
sudo fallocate -l 4G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

---

## 📈 بعدی: بهینه‌سازی Performance

```bash
# 1. Redis Persistence
# docker-compose یا بالا تنظیم شده

# 2. Database Indexing
# migration file داره indexes

# 3. Nginx Caching
# nginx.prod.conf تنظیم شده

# 4. CDN برای images
# تصاویر رو CloudFlare یا AWS CloudFront upload کن
```

---

## ✅ Checklist نهایی

```
✅ VPS راه‌اندازی شد
✅ Docker installed
✅ Project cloned
✅ .env configured (SECRETS CHANGED!)
✅ Database migrations اجرا شد
✅ Backend health check: ✓
✅ SSL certificate active
✅ Flutter updated
✅ APK built
✅ End-to-end tests passed
✅ Backups configured
✅ Monitoring setup
✅ Myket registration done
✅ Legal review completed
✅ Ready for launch!
```

---

## 🎉 بازی آماده‌ست!

```
📱 نصب APK روی گوشی
🎮 Test: Signup → Login → Play → Score
📊 Leaderboard چک کن
💰 Prize claim test
✅ همه کارها درست است؟ → Launch!
```

**نیاز کمک داشتی؟ من همینجام!** 🚀
