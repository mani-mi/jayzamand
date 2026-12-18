# Backend سرور بازی حدس تصویر

## 📋 معرفی

Backend سرور RESTful برای بازی "حدس تصویر" (جوایز میلیونی) با Node.js، Express و Firebase.

### ویژگی‌های اصلی
- 🔐 احراز هویت JWT با شماره تلفن
- 🎮 ثبت امتیاز و رتبه‌بندی روزانه
- 🏆 سیستم جوایز روزانه (3M/2M/1M تومان)
- 💰 مدیریت سکه و خرید از مایکت
- 🛡️ سیستم Anti-Cheat پیشرفته
- 🔒 رمزنگاری شماره شبا
- ⏰ Reset خودکار روزانه در 00:00
- 📊 پنل مدیریت Admin
- 📝 Audit logging کامل

---

## 🔧 پیش‌نیازها

- **Node.js** >= 18.0.0
- **npm** >= 9.0.0
- حساب Firebase (Firestore + Authentication)
- حساب توسعه‌دهنده مایکت
- سرور Linux با دسترسی SSH (برای production)

---

## 📦 نصب

### 1. Clone و نصب dependencies

```bash
cd backend
npm install
```

### 2. تنظیمات Firebase

1. در کنسول Firebase یک پروژه جدید بسازید
2. Firestore Database را فعال کنید
3. از قسمت Settings > Service accounts، کلید JSON دانلود کنید
4. فایل را با نام `serviceAccountKey.json` در پوشه backend ذخیره کنید

### 3. تنظیمات Environment

```bash
cp .env.example .env
nano .env
```

**متغیرهای مهم:**

```bash
# Server
PORT=3000
NODE_ENV=production

# Firebase
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_SERVICE_ACCOUNT_PATH=./serviceAccountKey.json

# JWT Secret (تولید با openssl)
JWT_SECRET=$(openssl rand -base64 32)

# Encryption Key (برای شماره شبا)
ENCRYPTION_KEY=$(openssl rand -hex 32)

# Myket
MYKET_API_KEY=your-myket-api-key
MYKET_PACKAGE_NAME=com.hads.quiz

# Admin (ساخت password hash)
ADMIN_USERNAME=admin
ADMIN_PASSWORD_HASH=$(node -e "console.log(require('bcrypt').hashSync('your-password', 10))")

# جوایز (تومان)
PRIZE_FIRST=3000000
PRIZE_SECOND=2000000
PRIZE_THIRD=1000000
```

### 4. راه‌اندازی Firestore Indexes

برای بهینه‌سازی queries، indexهای زیر را در Firebase Console ایجاد کنید:

**Collection: `daily_leaderboard`**
- Fields: `date` (Ascending), `totalPoints` (Descending), `bestTime` (Ascending)

**Collection: `scores`**
- Fields: `userId` (Ascending), `date` (Ascending)
- Fields: `userId` (Ascending), `submittedAt` (Descending)

**Collection: `winners`**
- Fields: `userId` (Ascending), `date` (Ascending)
- Fields: `claimed` (Ascending), `paid` (Ascending), `claimedAt` (Ascending)

---

## 🚀 اجرا

### Development (با nodemon)
```bash
npm run dev
```

### Production
```bash
npm start
```

### با PM2 (توصیه می‌شود)
```bash
npm install -g pm2
pm2 start server.js --name hads-backend
pm2 save
pm2 startup
```

---

## 📡 ساختار API

### Base URL
```
http://localhost:3000/api
```

### 1️⃣ Authentication (`/api/auth`)

#### ثبت‌نام / ورود
```http
POST /api/auth/register
Content-Type: application/json

{
  "phoneNumber": "09123456789",
  "name": "علی رضایی"
}

Response: { token, user }
```

#### دریافت پروفایل
```http
GET /api/auth/profile
Authorization: Bearer <token>

Response: { user }
```

#### به‌روزرسانی شماره شبا
```http
PUT /api/auth/sheba
Authorization: Bearer <token>

{
  "sheba": "IR123456789012345678901234",
  "accountName": "علی رضایی"
}
```

---

### 2️⃣ Game (`/api/game`)

#### ثبت امتیاز بازی
```http
POST /api/game/submit-score
Authorization: Bearer <token>

{
  "correctAnswers": 8,
  "totalQuestions": 10,
  "time": 45.5,
  "imageIds": ["img1", "img2", ...],
  "deviceId": "device-fingerprint",
  "ip": "1.2.3.4"
}

Response: { points, rank, totalPoints }
```

#### دریافت leaderboard
```http
GET /api/game/leaderboard?limit=100

Response: { leaderboard: [...] }
```

#### رتبه من
```http
GET /api/game/my-rank
Authorization: Bearer <token>

Response: { rank, totalPoints, bestTime }
```

---

### 3️⃣ Billing (`/api/billing`)

#### تایید خرید مایکت
```http
POST /api/billing/verify-purchase
Authorization: Bearer <token>

{
  "purchaseToken": "token-from-myket",
  "productId": "coins_50",
  "orderId": "order-id"
}

Response: { success, coins, newBalance }
```

#### موجودی سکه
```http
GET /api/billing/balance
Authorization: Bearer <token>

Response: { coins }
```

---

### 4️⃣ Prizes (`/api/prizes`)

#### 3 نفر برتر جاری
```http
GET /api/prizes/current-leaders

Response: { leaders: [...], prizes }
```

#### برندگان روز خاص
```http
GET /api/prizes/daily-winners?date=2024-12-03

Response: { winners: [...] }
```

#### درخواست دریافت جایزه
```http
POST /api/prizes/claim
Authorization: Bearer <token>

{
  "date": "2024-12-03"
}

Response: { success, rank, prizeAmount }
```

#### برد‌های من
```http
GET /api/prizes/my-wins
Authorization: Bearer <token>

Response: { wins: [...] }
```

---

### 5️⃣ Admin Panel (`/api/admin`)

**Authentication:** Basic Auth با username/password تعریف شده در `.env`

#### آمار داشبورد
```http
GET /api/admin/stats
Authorization: Basic base64(username:password)

Response: { stats: { users, games, revenue, prizes } }
```

#### لیست کاربران
```http
GET /api/admin/users?limit=50&offset=0
Authorization: Basic <credentials>

Response: { users: [...] }
```

#### درخواست‌های پرداخت در انتظار
```http
GET /api/admin/pending-claims
Authorization: Basic <credentials>

Response: { claims: [...] }
```

#### تایید پرداخت جایزه
```http
POST /api/admin/mark-paid
Authorization: Basic <credentials>

{
  "winnerId": "doc-id",
  "transactionId": "bank-transaction-id"
}

Response: { success }
```

#### Reset دستی
```http
POST /api/admin/reset-daily
Authorization: Basic <credentials>

Response: { success }
```

---

## ⏰ Cron Job - Reset روزانه

سرور هر شب در ساعت 00:00 به وقت تهران، به صورت خودکار:

1. ✅ 3 نفر برتر روز قبل را شناسایی می‌کند
2. ✅ آنها را در `winners` collection ذخیره می‌کند
3. ✅ مبالغ جایزه را ثبت می‌کند
4. ✅ Leaderboard را آرشیو می‌کند
5. ✅ Audit log ثبت می‌شود

### تنظیمات Timezone

```bash
# .env
RESET_CRON_SCHEDULE=0 0 * * *
TIMEZONE=Asia/Tehran
```

### اجرای دستی (تست)

برای تست reset روز خاص:

```bash
curl -X POST http://localhost:3000/api/admin/reset-daily \
  -H "Authorization: Basic $(echo -n 'admin:password' | base64)"
```

---

## 🛡️ امنیت

### Anti-Cheat System

سیستم تشخیص تقلب شامل:

- ✅ بررسی زمان بازی (حداقل 0.5s، حداکثر 12s هر تصویر)
- ✅ محدودیت روزانه (500 بازی)
- ✅ محدودیت ساعتی (100 بازی)
- ✅ تشخیص ارسال سریع (کمتر از 1 ثانیه بین بازی‌ها)
- ✅ تشخیص دقت مشکوک (95%+ مداوم)
- ✅ چک IP reuse
- ✅ تشخیص الگوهای پاسخ غیرعادی

### رمزنگاری

شماره شبا با الگوریتم AES-256-CBC رمز می‌شود:

```javascript
// Encryption
const cipher = crypto.createCipheriv('aes-256-cbc', key, iv);
encrypted = cipher.update(text, 'utf8', 'hex') + cipher.final('hex');

// Decryption
const decipher = crypto.createDecipheriv('aes-256-cbc', key, iv);
decrypted = decipher.update(encrypted, 'hex', 'utf8') + decipher.final('utf8');
```

### Rate Limiting

| Endpoint | محدودیت |
|----------|---------|
| General API | 100 req / 15 min |
| Auth | 10 req / 15 min |
| Game Submit | 60 req / 15 min |
| Purchase | 20 req / 15 min |

---

## 🗂️ ساختار Database

### Collections

#### `users`
```json
{
  "userId": "user-id",
  "phoneNumber": "09123456789",
  "name": "علی رضایی",
  "coins": 50,
  "isPurchaser": true,
  "sheba": "encrypted-sheba",
  "accountName": "encrypted-name",
  "createdAt": "2024-12-03T...",
  "lastActive": "2024-12-03T..."
}
```

#### `daily_leaderboard`
```json
{
  "userId": "user-id",
  "date": "2024-12-03",
  "totalPoints": 850,
  "bestTime": 42.5,
  "gamesPlayed": 5,
  "lastUpdated": "2024-12-03T..."
}
```

#### `winners`
```json
{
  "userId": "user-id",
  "date": "2024-12-03",
  "rank": 1,
  "totalPoints": 1200,
  "bestTime": 35.2,
  "prizeAmount": 3000000,
  "claimed": true,
  "claimedAt": "2024-12-04T...",
  "paid": false,
  "paidAt": null
}
```

#### `scores`
```json
{
  "userId": "user-id",
  "date": "2024-12-03",
  "correctAnswers": 8,
  "totalQuestions": 10,
  "time": 45.5,
  "points": 820,
  "imageIds": ["img1", "img2", ...],
  "deviceId": "device-fingerprint",
  "ip": "1.2.3.4",
  "submittedAt": "2024-12-03T..."
}
```

#### `purchases`
```json
{
  "userId": "user-id",
  "productId": "coins_50",
  "purchaseToken": "token",
  "orderId": "order-id",
  "coins": 50,
  "price": 225000,
  "verifiedAt": "2024-12-03T..."
}
```

---

## 🚢 دیپلوی Production

### با VPS (Ubuntu/Debian)

```bash
# 1. نصب Node.js
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# 2. نصب PM2
sudo npm install -g pm2

# 3. Clone پروژه
git clone <repo-url>
cd backend

# 4. نصب dependencies
npm install --production

# 5. تنظیمات
cp .env.example .env
nano .env

# 6. اجرا با PM2
pm2 start server.js --name hads-backend --time
pm2 save
pm2 startup

# 7. Nginx reverse proxy
sudo apt install nginx
sudo nano /etc/nginx/sites-available/hads
```

**Nginx config:**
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
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

```bash
sudo ln -s /etc/nginx/sites-available/hads /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

### SSL با Certbot

```bash
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d api.yourdomain.com
```

---

## 🧪 تست

### Health Check
```bash
curl http://localhost:3000/health
```

### تست Authentication
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber":"09123456789","name":"تست"}'
```

### تست با token
```bash
TOKEN="your-jwt-token"
curl http://localhost:3000/api/auth/profile \
  -H "Authorization: Bearer $TOKEN"
```

---

## 📊 Monitoring

### لاگ‌های PM2
```bash
pm2 logs hads-backend
pm2 monit
```

### Audit Logs
تمام رویدادهای مهم در `audit_log` collection ثبت می‌شوند:
- ثبت‌نام کاربر
- خرید سکه
- ثبت امتیاز
- تقلب مشکوک
- درخواست جایزه
- پرداخت جایزه
- Reset روزانه

---

## 🐛 خطایابی

### سرور start نمی‌شود
```bash
# چک کردن لاگ‌ها
pm2 logs hads-backend --lines 100

# چک Firebase credentials
ls -la serviceAccountKey.json

# چک environment variables
pm2 env 0
```

### Cron job اجرا نمی‌شود
```bash
# چک timezone
date
timedatectl

# اجرای دستی
curl -X POST http://localhost:3000/api/admin/reset-daily \
  -u admin:password
```

### خرید مایکت verify نمی‌شود
- مطمئن شوید `MYKET_API_KEY` صحیح است
- در حالت development، mock verification استفاده می‌شود
- لاگ‌های خطا را چک کنید: `pm2 logs`

---

## 📝 TODO و پیشنهادات

- [ ] افزودن Unit Tests (Jest)
- [ ] Rate limiting بر اساس IP
- [ ] Backup خودکار Firestore
- [ ] Dashboard مدیریت با React
- [ ] Notification برای برندگان (Firebase Cloud Messaging)
- [ ] Analytics (تعداد کاربران فعال، میانگین امتیاز، etc.)
- [ ] سیستم گزارش تقلب
- [ ] Export گزارش‌های مالی (Excel/PDF)

---

## 📞 پشتیبانی

در صورت بروز مشکل:
1. ابتدا لاگ‌های سرور را بررسی کنید
2. مستندات Firebase و Myket را مطالعه کنید
3. تنظیمات `.env` را double-check کنید
4. برای مشکلات امنیتی، حتماً تیم فنی را مطلع کنید

---

## ⚠️ نکات مهم

1. **حتماً** `JWT_SECRET` و `ENCRYPTION_KEY` را تغییر دهید
2. **هرگز** فایل `serviceAccountKey.json` را commit نکنید
3. **قبل از لانچ** حتماً مشاور حقوقی برای بررسی قانونی بودن جوایز نقدی مشورت کنید
4. شماره شبا و اطلاعات حساب کاربران **رمزنگاری شده** ذخیره می‌شود
5. برای production، حتماً SSL فعال کنید
6. Backup منظم از Firestore بگیرید

---

## 📄 لایسنس

MIT License - استفاده آزاد برای پروژه‌های تجاری

---

**نسخه:** 1.0.0  
**تاریخ:** آذر 1403  
**توسعه‌دهنده:** Hads Team
