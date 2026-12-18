# نمونه‌های فراخوانی API

این سند نمونه‌های عملی برای تست تمام endpointهای API را ارائه می‌دهد.

**Base URL:** `http://localhost:3000/api`

---

## 🧪 تست با cURL

### 1️⃣ Authentication

#### ثبت‌نام کاربر جدید
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "phoneNumber": "09123456789",
    "name": "علی رضایی"
  }'
```

**پاسخ موفق:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "userId": "abc123",
    "phoneNumber": "09123456789",
    "name": "علی رضایی",
    "coins": 0,
    "isPurchaser": false
  }
}
```

#### ورود (با شماره تلفن موجود)
```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "phoneNumber": "09123456789"
  }'
```

#### دریافت پروفایل
```bash
TOKEN="your-jwt-token-here"

curl -X GET http://localhost:3000/api/auth/profile \
  -H "Authorization: Bearer $TOKEN"
```

#### به‌روزرسانی شماره شبا
```bash
curl -X PUT http://localhost:3000/api/auth/sheba \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "sheba": "IR123456789012345678901234",
    "accountName": "علی رضایی"
  }'
```

---

### 2️⃣ Game

#### ثبت امتیاز بازی
```bash
curl -X POST http://localhost:3000/api/game/submit-score \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "correctAnswers": 8,
    "totalQuestions": 10,
    "time": 45.5,
    "imageIds": ["img001", "img002", "img003", "img004", "img005", 
                 "img006", "img007", "img008", "img009", "img010"],
    "deviceId": "device-fingerprint-xyz",
    "ip": "1.2.3.4"
  }'
```

**پاسخ:**
```json
{
  "success": true,
  "points": 854,
  "totalPoints": 2543,
  "rank": 15
}
```

#### دریافت leaderboard
```bash
# 100 نفر برتر
curl -X GET "http://localhost:3000/api/game/leaderboard?limit=100"

# با پارامترهای اضافی
curl -X GET "http://localhost:3000/api/game/leaderboard?limit=50&date=2024-12-03"
```

#### رتبه من
```bash
curl -X GET http://localhost:3000/api/game/my-rank \
  -H "Authorization: Bearer $TOKEN"
```

**پاسخ:**
```json
{
  "rank": 15,
  "totalPoints": 2543,
  "bestTime": 42.3,
  "gamesPlayed": 5,
  "above": [
    {"userId": "user1", "name": "محمد ح.", "totalPoints": 2600},
    {"userId": "user2", "name": "سارا م.", "totalPoints": 2580}
  ],
  "below": [
    {"userId": "user3", "name": "رضا ک.", "totalPoints": 2520},
    {"userId": "user4", "name": "زهرا ن.", "totalPoints": 2500}
  ]
}
```

#### آمار بازی
```bash
curl -X GET http://localhost:3000/api/game/stats \
  -H "Authorization: Bearer $TOKEN"
```

---

### 3️⃣ Billing

#### تایید خرید مایکت
```bash
curl -X POST http://localhost:3000/api/billing/verify-purchase \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "purchaseToken": "token-from-myket-sdk",
    "productId": "coins_50",
    "orderId": "GPA.1234-5678-9012-3456"
  }'
```

**پاسخ موفق:**
```json
{
  "success": true,
  "coins": 50,
  "newBalance": 125,
  "price": 225000
}
```

#### موجودی سکه
```bash
curl -X GET http://localhost:3000/api/billing/balance \
  -H "Authorization: Bearer $TOKEN"
```

#### تاریخچه خریدها
```bash
curl -X GET http://localhost:3000/api/billing/history \
  -H "Authorization: Bearer $TOKEN"
```

---

### 4️⃣ Prizes

#### 3 نفر برتر جاری
```bash
curl -X GET http://localhost:3000/api/prizes/current-leaders
```

**پاسخ:**
```json
{
  "leaders": [
    {
      "userId": "user1",
      "name": "محمد ح.",
      "totalPoints": 4523,
      "bestTime": 38.2,
      "rank": 1
    },
    {
      "userId": "user2",
      "name": "علی ر.",
      "totalPoints": 4201,
      "bestTime": 40.5,
      "rank": 2
    },
    {
      "userId": "user3",
      "name": "سارا م.",
      "totalPoints": 3987,
      "bestTime": 42.1,
      "rank": 3
    }
  ],
  "prizes": {
    "1": 3000000,
    "2": 2000000,
    "3": 1000000
  }
}
```

#### برندگان روز خاص
```bash
curl -X GET "http://localhost:3000/api/prizes/daily-winners?date=2024-12-03"
```

#### درخواست دریافت جایزه
```bash
curl -X POST http://localhost:3000/api/prizes/claim \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "date": "2024-12-03"
  }'
```

**پاسخ موفق:**
```json
{
  "success": true,
  "message": "درخواست جایزه ثبت شد",
  "rank": 1,
  "prizeAmount": 3000000
}
```

**خطا - شبا وارد نشده:**
```json
{
  "error": "لطفاً ابتدا شماره شبا خود را در پروفایل وارد کنید"
}
```

#### برد‌های من
```bash
curl -X GET http://localhost:3000/api/prizes/my-wins \
  -H "Authorization: Bearer $TOKEN"
```

#### تاریخچه عمومی برندگان
```bash
# 30 روز اخیر
curl -X GET "http://localhost:3000/api/prizes/history?limit=90"
```

---

### 5️⃣ Admin Panel

**توجه:** Endpoints مدیریت نیاز به Basic Authentication دارند.

#### تولید Basic Auth header
```bash
# روش 1: دستی
USERNAME="admin"
PASSWORD="your-password"
AUTH=$(echo -n "$USERNAME:$PASSWORD" | base64)
echo "Authorization: Basic $AUTH"

# روش 2: خودکار در curl
curl -u admin:password ...
```

#### آمار داشبورد
```bash
curl -X GET http://localhost:3000/api/admin/stats \
  -u admin:password
```

**پاسخ:**
```json
{
  "stats": {
    "totalUsers": 1523,
    "activeToday": 342,
    "totalGames": 15234,
    "gamesToday": 1823,
    "totalRevenue": 125000000,
    "revenueToday": 3400000,
    "totalPrizesPaid": 45000000,
    "pendingClaims": 3
  }
}
```

#### لیست کاربران
```bash
curl -X GET "http://localhost:3000/api/admin/users?limit=50&offset=0" \
  -u admin:password
```

#### جزئیات کاربر
```bash
USER_ID="abc123"
curl -X GET "http://localhost:3000/api/admin/users/$USER_ID" \
  -u admin:password
```

#### درخواست‌های جایزه در انتظار
```bash
curl -X GET http://localhost:3000/api/admin/pending-claims \
  -u admin:password
```

**پاسخ:**
```json
{
  "claims": [
    {
      "winnerId": "win-001",
      "userId": "user123",
      "userName": "علی رضایی",
      "phoneNumber": "09123456789",
      "date": "2024-12-03",
      "rank": 1,
      "prizeAmount": 3000000,
      "sheba": "IR123456789012345678901234",
      "accountName": "علی رضایی",
      "claimedAt": "2024-12-04T09:15:00Z"
    }
  ]
}
```

#### تایید پرداخت جایزه
```bash
curl -X POST http://localhost:3000/api/admin/mark-paid \
  -u admin:password \
  -H "Content-Type: application/json" \
  -d '{
    "winnerId": "win-001",
    "transactionId": "TRX-20241204-001"
  }'
```

#### Reset دستی leaderboard
```bash
curl -X POST http://localhost:3000/api/admin/reset-daily \
  -u admin:password
```

#### لاگ‌های Audit
```bash
# 100 رویداد اخیر
curl -X GET "http://localhost:3000/api/admin/audit-logs?limit=100" \
  -u admin:password

# با فیلتر eventType
curl -X GET "http://localhost:3000/api/admin/audit-logs?eventType=PRIZE_CLAIMED&limit=50" \
  -u admin:password
```

#### گزارش درآمد
```bash
# 30 روز اخیر
curl -X GET "http://localhost:3000/api/admin/revenue-report?days=30" \
  -u admin:password
```

---

## 🧪 تست با Postman

### Import Collection

فایل JSON زیر را در Postman import کنید:

```json
{
  "info": {
    "name": "Hads Backend API",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "variable": [
    {
      "key": "baseUrl",
      "value": "http://localhost:3000/api"
    },
    {
      "key": "token",
      "value": ""
    }
  ],
  "item": [
    {
      "name": "Auth",
      "item": [
        {
          "name": "Register",
          "request": {
            "method": "POST",
            "header": [{"key": "Content-Type", "value": "application/json"}],
            "url": "{{baseUrl}}/auth/register",
            "body": {
              "mode": "raw",
              "raw": "{\n  \"phoneNumber\": \"09123456789\",\n  \"name\": \"علی رضایی\"\n}"
            }
          }
        },
        {
          "name": "Get Profile",
          "request": {
            "method": "GET",
            "header": [{"key": "Authorization", "value": "Bearer {{token}}"}],
            "url": "{{baseUrl}}/auth/profile"
          }
        }
      ]
    }
  ]
}
```

### Environment Variables در Postman

```json
{
  "name": "Hads Dev",
  "values": [
    {"key": "baseUrl", "value": "http://localhost:3000/api"},
    {"key": "token", "value": "your-jwt-token"},
    {"key": "adminUser", "value": "admin"},
    {"key": "adminPass", "value": "your-password"}
  ]
}
```

---

## 🔄 جریان تست کامل

### سناریو 1: ثبت‌نام و بازی

```bash
# 1. ثبت‌نام
RESPONSE=$(curl -s -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber":"09123456789","name":"تست کاربر"}')

# استخراج token
TOKEN=$(echo $RESPONSE | jq -r '.token')
echo "Token: $TOKEN"

# 2. ثبت امتیاز
curl -X POST http://localhost:3000/api/game/submit-score \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "correctAnswers": 8,
    "totalQuestions": 10,
    "time": 45.5,
    "imageIds": ["img1","img2","img3","img4","img5","img6","img7","img8","img9","img10"],
    "deviceId": "test-device",
    "ip": "127.0.0.1"
  }'

# 3. چک رتبه
curl -X GET http://localhost:3000/api/game/my-rank \
  -H "Authorization: Bearer $TOKEN"

# 4. لیدربورد
curl -X GET "http://localhost:3000/api/game/leaderboard?limit=10"
```

### سناریو 2: خرید و مصرف سکه

```bash
# 1. چک موجودی قبل از خرید
curl -X GET http://localhost:3000/api/billing/balance \
  -H "Authorization: Bearer $TOKEN"

# 2. خرید سکه
curl -X POST http://localhost:3000/api/billing/verify-purchase \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "purchaseToken": "test-token-123",
    "productId": "coins_50",
    "orderId": "order-123"
  }'

# 3. چک موجودی بعد از خرید
curl -X GET http://localhost:3000/api/billing/balance \
  -H "Authorization: Bearer $TOKEN"
```

### سناریو 3: برنده شدن و دریافت جایزه

```bash
# 1. چک 3 نفر برتر
curl -X GET http://localhost:3000/api/prizes/current-leaders

# 2. فرض: شما رتبه 1 هستید - وارد کردن شبا
curl -X PUT http://localhost:3000/api/auth/sheba \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "sheba": "IR123456789012345678901234",
    "accountName": "علی رضایی"
  }'

# 3. Reset روزانه (admin)
curl -X POST http://localhost:3000/api/admin/reset-daily \
  -u admin:password

# 4. کلیم جایزه
curl -X POST http://localhost:3000/api/prizes/claim \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"date": "2024-12-03"}'

# 5. چک برد‌های من
curl -X GET http://localhost:3000/api/prizes/my-wins \
  -H "Authorization: Bearer $TOKEN"

# 6. Admin: چک pending claims
curl -X GET http://localhost:3000/api/admin/pending-claims \
  -u admin:password

# 7. Admin: تایید پرداخت
curl -X POST http://localhost:3000/api/admin/mark-paid \
  -u admin:password \
  -H "Content-Type: application/json" \
  -d '{
    "winnerId": "winner-id-from-step-6",
    "transactionId": "TRX-123456"
  }'
```

---

## 🐛 تست خطاها

### Invalid Token
```bash
curl -X GET http://localhost:3000/api/auth/profile \
  -H "Authorization: Bearer invalid-token"

# Expected: 401 Unauthorized
```

### Missing Required Fields
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber":"09123456789"}'

# Expected: 400 Bad Request - name required
```

### Invalid Phone Number
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber":"123","name":"تست"}'

# Expected: 400 Bad Request - invalid phone
```

### Rate Limiting
```bash
# ارسال 15 درخواست سریع
for i in {1..15}; do
  curl -X POST http://localhost:3000/api/auth/register \
    -H "Content-Type: application/json" \
    -d "{\"phoneNumber\":\"0912345678$i\",\"name\":\"تست $i\"}"
done

# Expected: درخواست‌های آخر 429 Too Many Requests
```

### Anti-Cheat Detection
```bash
# زمان غیرمعمول کم
curl -X POST http://localhost:3000/api/game/submit-score \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "correctAnswers": 10,
    "totalQuestions": 10,
    "time": 2.0,
    "imageIds": ["img1","img2","img3","img4","img5","img6","img7","img8","img9","img10"],
    "deviceId": "test-device",
    "ip": "127.0.0.1"
  }'

# Expected: flag در response یا کاهش امتیاز
```

---

## 📊 ابزارهای تست بار (Load Testing)

### با Apache Bench
```bash
# 100 درخواست با 10 همزمان
ab -n 100 -c 10 http://localhost:3000/health

# با authentication
ab -n 100 -c 10 -H "Authorization: Bearer $TOKEN" \
   http://localhost:3000/api/auth/profile
```

### با Artillery
```bash
npm install -g artillery

# ایجاد فایل test
cat > load-test.yml << EOF
config:
  target: "http://localhost:3000"
  phases:
    - duration: 60
      arrivalRate: 10
scenarios:
  - name: "Health check"
    flow:
      - get:
          url: "/health"
EOF

# اجرا
artillery run load-test.yml
```

---

## 🔐 تست امنیتی

### SQL Injection Attempts (باید block شود)
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber":"09123456789 OR 1=1--","name":"تست"}'
```

### XSS Attempts (باید sanitize شود)
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber":"09123456789","name":"<script>alert(1)</script>"}'
```

### JWT Token Tampering
```bash
# Token دستکاری شده
FAKE_TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.fake.signature"
curl -X GET http://localhost:3000/api/auth/profile \
  -H "Authorization: Bearer $FAKE_TOKEN"

# Expected: 401 Unauthorized
```

---

**نکته:** برای تست production، baseUrl را به آدرس سرور واقعی تغییر دهید.

**نسخه:** 1.0.0
