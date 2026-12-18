# راهنمای سریع شروع کار (Quick Start)

این راهنما برای شروع سریع پروژه است.

---

## 📦 نصب و راه‌اندازی (5 دقیقه)

### 1. Prerequisites
```bash
# Node.js 18+ و npm باید نصب باشند
node --version  # >= 18.0.0
npm --version   # >= 9.0.0
```

### 2. نصب Dependencies
```bash
cd backend
npm install
```

### 3. تنظیم Firebase
1. به [Firebase Console](https://console.firebase.google.com) بروید
2. پروژه جدید بسازید: `hads-quiz-game`
3. Firestore را فعال کنید (Start in production mode)
4. به Settings > Service Accounts بروید
5. "Generate new private key" کلیک کنید
6. فایل JSON را دانلود و به عنوان `serviceAccountKey.json` در پوشه backend ذخیره کنید

### 4. تنظیم Environment Variables
```bash
# کپی کردن .env.example
cp .env.example .env

# ویرایش .env و تنظیم:
# - JWT_SECRET: یک رشته تصادفی 32+ کاراکتری
# - ENCRYPTION_KEY: دقیقاً 32 بایت (برای رمزنگاری شبا)
# - ADMIN_PASSWORD: با bcrypt hash کنید
# - MYKET_API_KEY: کلید API از Myket Developer Panel
```

**تولید کلیدهای امن:**
```bash
# JWT Secret (32 کاراکتر)
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"

# Encryption Key (32 بایت)
node -e "console.log(require('crypto').randomBytes(16).toString('hex'))"

# Hash کردن password admin
node -e "const bcrypt=require('bcrypt'); bcrypt.hash('your-password',10).then(h=>console.log(h))"
```

### 5. ایجاد Firestore Indexes
در Firebase Console > Firestore > Indexes، این index را بسازید:
- **Collection**: `daily_leaderboard`
- **Fields**: `totalPoints` (Descending), `bestTime` (Ascending)

### 6. اجرا در Development
```bash
npm start
# یا با nodemon (auto-reload):
npm run dev
```

سرور روی `http://localhost:3000` اجرا می‌شود.

### 7. تست Health Check
```bash
# در ترمینال دیگر:
npm run health

# یا با curl:
curl http://localhost:3000/health
```

---

## 🧪 تست

```bash
# همه تست‌ها
npm test

# با coverage
npm run test:coverage

# فقط unit tests
npm run test:unit

# فقط integration tests  
npm run test:integration

# watch mode (برای development)
npm run test:watch
```

**هدف Coverage**: 80%+ (فعلاً: ~75%)

---

## 🔧 Development Workflow

### Code Quality
```bash
# Linting
npm run lint        # بررسی
npm run lint:fix    # رفع خودکار

# Formatting
npm run format      # Prettier
```

### پشتیبان‌گیری دستی
```bash
npm run backup
# فایل‌ها در backend/backups/ ذخیره می‌شوند
```

### مانیتورینگ Logs
```bash
# PM2 logs (بعد از deploy)
pm2 logs hads-backend
pm2 monit
```

---

## 🚀 Deploy به Production

### آماده‌سازی
1. **سرور**: Linux VPS با 2GB+ RAM
2. **نصب**:
   ```bash
   # Node.js & npm
   curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
   sudo apt install -y nodejs
   
   # PM2
   sudo npm install -g pm2
   
   # Nginx
   sudo apt install -y nginx
   ```

3. **Domain**: DNS record به IP سرور
4. **Firewall**:
   ```bash
   sudo ufw allow 22    # SSH
   sudo ufw allow 80    # HTTP
   sudo ufw allow 443   # HTTPS
   sudo ufw enable
   ```

### Deploy
```bash
# در سرور:
git clone YOUR_REPO_URL backend
cd backend

# تنظیم .env با مقادیر production
nano .env

# نصب dependencies
npm install --production

# اجرای deploy script
chmod +x deploy.sh
sudo ./deploy.sh production
```

### SSL/TLS (Let's Encrypt)
```bash
sudo apt install -y certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com
```

---

## 📊 API Endpoints

### Base URL
- **Development**: `http://localhost:3000`
- **Production**: `https://your-domain.com`

### مهم‌ترین Endpoints

#### Auth
- `POST /api/auth/register` - ثبت‌نام
- `POST /api/auth/login` - ورود
- `GET /api/auth/profile` - پروفایل (نیاز به token)

#### Game
- `POST /api/game/submit-score` - ثبت نمره (نیاز به token)
- `GET /api/game/leaderboard` - جدول امتیازات
- `GET /api/game/my-rank` - رتبه من (نیاز به token)

#### Billing
- `POST /api/billing/verify-purchase` - تأیید خرید از Myket
- `GET /api/billing/balance` - موجودی کوین

#### Prizes
- `GET /api/prizes/current-leaders` - 3 نفر برتر روز
- `POST /api/prizes/claim` - درخواست جایزه

**مستندات کامل**: `API_EXAMPLES.md`

---

## 🐛 Troubleshooting

### سرور start نمی‌شود
```bash
# بررسی logs
npm start

# بررسی port در حال استفاده
lsof -i :3000
# یا
sudo netstat -tulpn | grep 3000
```

### Firebase connection error
- بررسی `serviceAccountKey.json` در مسیر صحیح
- بررسی Firestore در Firebase Console فعال باشد
- بررسی internet connection

### تست‌ها fail می‌شوند
```bash
# پاک کردن cache
rm -rf node_modules package-lock.json
npm install

# اجرای مجدد
npm test
```

### Rate limit errors
در `.env` این مقادیر را افزایش دهید:
```
RATE_LIMIT_MAX_REQUESTS=200
RATE_LIMIT_GAME_MAX=100
```

---

## 📚 مستندات بیشتر

- **Backend کامل**: `README.md`
- **Database Schema**: `DATABASE.md`
- **API Examples**: `API_EXAMPLES.md`
- **Testing Guide**: `TESTING.md`
- **Security**: `SECURITY.md`
- **Production Checklist**: `PRODUCTION_READINESS.md`

---

## ✅ بعد از راه‌اندازی

- [ ] Health check موفق (`npm run health`)
- [ ] تست‌ها pass می‌شوند (`npm test`)
- [ ] با cURL یا Postman endpoint‌ها را تست کن
- [ ] Daily reset cron کار می‌کند (در 00:00 بررسی کن)
- [ ] Backup اتوماتیک تنظیم شد

**🎉 موفق باشید!**
