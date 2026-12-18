# ساختار پایگاه داده Firestore

این سند ساختار کامل collections و documents در Firestore را توضیح می‌دهد.

---

## 📊 Collections

### 1. `users`

اطلاعات کاربران برنامه.

#### Schema
```typescript
{
  userId: string,              // Document ID - unique identifier
  phoneNumber: string,         // شماره تلفن (09xxxxxxxxx)
  name: string,                // نام و نام خانوادگی
  coins: number,               // موجودی سکه فعلی
  isPurchaser: boolean,        // آیا حداقل یک خرید انجام داده؟
  sheba?: string,              // شماره شبا رمزنگاری شده
  shebaIV?: string,            // IV برای decrypt شبا
  accountName?: string,        // نام صاحب حساب رمزنگاری شده
  accountNameIV?: string,      // IV برای decrypt نام
  createdAt: Timestamp,        // زمان ثبت‌نام
  lastActive: Timestamp,       // آخرین فعالیت
  isBanned?: boolean,          // آیا بن شده؟
  banReason?: string           // دلیل بن
}
```

#### Indexes مورد نیاز
```
1. phoneNumber (Ascending)
2. isPurchaser (Ascending), createdAt (Descending)
3. isBanned (Ascending), lastActive (Descending)
```

#### نکات امنیتی
- ⚠️ **شبا و نام حساب باید رمزنگاری شوند**
- ⚠️ **شماره تلفن را validate کنید (09xxxxxxxxx)**
- ⚠️ **userId را از Firebase Auth بگیرید، نه از client**

---

### 2. `daily_leaderboard`

رتبه‌بندی روزانه کاربران. هر شب reset می‌شود.

#### Schema
```typescript
{
  // Document ID: userId
  userId: string,              // شناسه کاربر
  date: string,                // تاریخ روز (YYYY-MM-DD)
  totalPoints: number,         // مجموع امتیاز روز
  bestTime: number,            // بهترین زمان (ثانیه)
  gamesPlayed: number,         // تعداد بازی‌های انجام شده
  lastUpdated: Timestamp       // آخرین بروزرسانی
}
```

#### Indexes مورد نیاز
```
1. date (Ascending), totalPoints (Descending), bestTime (Ascending)
   ⚠️ Composite Index - حتماً در Firebase Console ایجاد کنید

2. userId (Ascending), date (Ascending)
```

#### محاسبه Points
```javascript
points = (correctAnswers * 100) + speedBonus
speedBonus = Math.max(0, 100 - Math.floor(time))

// مثال:
// 8/10 درست در 45 ثانیه
points = (8 * 100) + (100 - 45) = 800 + 55 = 855
```

#### Ranking Rules
1. بیشترین `totalPoints` → رتبه بالاتر
2. در صورت تساوی points → کمترین `bestTime` → رتبه بالاتر
3. اگر هر دو مساوی → ترتیب ثبت امتیاز

---

### 3. `scores`

تاریخچه تمام بازی‌های انجام شده.

#### Schema
```typescript
{
  // Document ID: auto-generated
  userId: string,              // شناسه کاربر
  date: string,                // تاریخ بازی (YYYY-MM-DD)
  correctAnswers: number,      // تعداد پاسخ‌های درست (0-10)
  totalQuestions: number,      // تعداد کل سوالات (10)
  time: number,                // زمان کل بازی (ثانیه)
  points: number,              // امتیاز محاسبه شده
  imageIds: string[],          // ID تصاویر استفاده شده
  deviceId: string,            // شناسه دستگاه
  ip: string,                  // IP address
  submittedAt: Timestamp,      // زمان ثبت
  cheatingScore?: number,      // امتیاز مشکوک بودن (0-100)
  flags?: string[]             // پرچم‌های anti-cheat
}
```

#### Indexes مورد نیاز
```
1. userId (Ascending), date (Ascending)
2. userId (Ascending), submittedAt (Descending)
3. date (Ascending), ip (Ascending)
4. cheatingScore (Descending), submittedAt (Descending)
```

#### Flags مشکوک
```javascript
flags: [
  "TIME_TOO_SHORT",      // زمان خیلی کم
  "TIME_TOO_LONG",       // زمان خیلی زیاد
  "DAILY_LIMIT",         // بیش از حد روزانه
  "RAPID_SUBMISSION",    // ارسال پشت سر هم
  "HIGH_ACCURACY",       // دقت مشکوک
  "IP_REUSE",           // IP تکراری
  "ANSWER_PATTERN"       // الگوی پاسخ
]
```

---

### 4. `winners`

برندگان روزانه که واجد دریافت جایزه هستند.

#### Schema
```typescript
{
  // Document ID: auto-generated
  userId: string,              // شناسه کاربر
  date: string,                // تاریخ روز برنده (YYYY-MM-DD)
  rank: number,                // رتبه (1, 2, 3)
  totalPoints: number,         // امتیاز کل روز
  bestTime: number,            // بهترین زمان
  prizeAmount: number,         // مبلغ جایزه (تومان)
  
  claimed: boolean,            // آیا کلیم شده؟
  claimedAt?: Timestamp,       // زمان کلیم
  
  paid: boolean,               // آیا پرداخت شده؟
  paidAt?: Timestamp,          // زمان پرداخت
  transactionId?: string,      // شناسه تراکنش بانکی
  paidBy?: string,             // admin username
  
  createdAt: Timestamp         // زمان ایجاد رکورد
}
```

#### Indexes مورد نیاز
```
1. userId (Ascending), date (Ascending)
2. claimed (Ascending), paid (Ascending), claimedAt (Ascending)
3. date (Descending), rank (Ascending)
4. paid (Ascending), claimedAt (Ascending)
```

#### Prize Amounts
```javascript
const prizes = {
  1: 3000000,  // 3 میلیون تومان
  2: 2000000,  // 2 میلیون تومان
  3: 1000000   // 1 میلیون تومان
};
```

#### نکات مهم
- ⚠️ کاربر باید `sheba` و `accountName` وارد کرده باشد
- ⚠️ هر روز فقط یک بار می‌تواند برنده شود
- ⚠️ پرداخت توسط admin تایید می‌شود

---

### 5. `purchases`

تاریخچه خریدهای مایکت.

#### Schema
```typescript
{
  // Document ID: auto-generated
  userId: string,              // شناسه خریدار
  productId: string,           // SKU مایکت (coins_50, coins_100, coins_200)
  purchaseToken: string,       // Token از مایکت
  orderId: string,             // شماره سفارش
  coins: number,               // تعداد سکه خریداری شده
  price: number,               // قیمت (تومان)
  verifiedAt: Timestamp,       // زمان تایید خرید
  consumed: boolean            // آیا consume شده؟
}
```

#### Indexes مورد نیاز
```
1. userId (Ascending), verifiedAt (Descending)
2. purchaseToken (Ascending)
3. verifiedAt (Descending)
```

#### محصولات
```javascript
const PRODUCTS = {
  coins_50: { coins: 50, price: 225000 },
  coins_100: { coins: 100, price: 400000 },
  coins_200: { coins: 200, price: 600000 }
};
```

#### نکات امنیتی
- ⚠️ **هرگز به client اعتماد نکنید**
- ⚠️ **همه خریدها باید server-side verify شوند**
- ⚠️ **purchaseToken نباید تکراری باشد**
- ⚠️ **consumed flag از double-spending جلوگیری می‌کند**

---

### 6. `leaderboard_history`

آرشیو leaderboard روزهای گذشته.

#### Schema
```typescript
{
  // Document ID: auto-generated
  userId: string,              // شناسه کاربر
  date: string,                // تاریخ (YYYY-MM-DD)
  rank: number,                // رتبه نهایی روز
  totalPoints: number,         // امتیاز کل
  bestTime: number,            // بهترین زمان
  gamesPlayed: number,         // تعداد بازی
  archivedAt: Timestamp        // زمان آرشیو
}
```

#### Indexes مورد نیاز
```
1. date (Descending), rank (Ascending)
2. userId (Ascending), date (Descending)
```

#### استفاده
- نمایش تاریخچه رتبه‌بندی
- آمارگیری از عملکرد کاربران
- آنالیز روندها

---

### 7. `audit_log`

لاگ تمام رویدادهای مهم سیستم.

#### Schema
```typescript
{
  // Document ID: auto-generated
  eventType: string,           // نوع رویداد
  userId?: string,             // شناسه کاربر (اگر مرتبط باشد)
  details: object,             // جزئیات رویداد
  ip?: string,                 // IP address
  timestamp: Timestamp,        // زمان وقوع
  severity: string             // "info" | "warning" | "error" | "critical"
}
```

#### Event Types
```javascript
const EVENT_TYPES = {
  // User events
  USER_REGISTERED: "user_registered",
  USER_LOGIN: "user_login",
  USER_BANNED: "user_banned",
  
  // Game events
  SCORE_SUBMITTED: "score_submitted",
  CHEATING_DETECTED: "cheating_detected",
  
  // Purchase events
  PURCHASE_VERIFIED: "purchase_verified",
  PURCHASE_FAILED: "purchase_failed",
  
  // Prize events
  PRIZE_CLAIMED: "prize_claimed",
  PRIZE_PAID: "prize_paid",
  WINNER_PROMOTED: "winner_promoted",
  
  // Admin events
  DAILY_RESET: "daily_reset",
  MANUAL_RESET: "manual_reset",
  ADMIN_ACTION: "admin_action"
};
```

#### Indexes مورد نیاز
```
1. timestamp (Descending)
2. eventType (Ascending), timestamp (Descending)
3. userId (Ascending), timestamp (Descending)
4. severity (Ascending), timestamp (Descending)
```

---

## 🔄 جریان داده (Data Flow)

### جریان بازی
```
1. کاربر بازی می‌کند
2. امتیاز به /api/game/submit-score ارسال می‌شود
3. Anti-cheat بررسی می‌کند
4. اگر OK → رکورد در scores ذخیره می‌شود
5. daily_leaderboard به‌روزرسانی می‌شود
6. رتبه کاربر محاسبه و return می‌شود
```

### جریان reset روزانه
```
1. ساعت 00:00 → Cron job اجرا می‌شود
2. Top 3 از daily_leaderboard شناسایی می‌شوند
3. رکوردهای winner در winners ذخیره می‌شوند
4. تمام daily_leaderboard به leaderboard_history منتقل می‌شود
5. daily_leaderboard پاک می‌شود
6. Audit log ثبت می‌شود
```

### جریان دریافت جایزه
```
1. کاربر برنده → /api/prizes/claim
2. بررسی sheba و accountName
3. winner.claimed = true
4. اعلان به admin
5. Admin پرداخت می‌کند
6. /api/admin/mark-paid
7. winner.paid = true
8. Audit log
```

---

## 📈 بهینه‌سازی Performance

### Composite Indexes

**مهم‌ترین index:**
```
Collection: daily_leaderboard
Fields: 
  - date (Ascending)
  - totalPoints (Descending)
  - bestTime (Ascending)
```

این index برای query سریع leaderboard ضروری است:
```javascript
db.collection('daily_leaderboard')
  .where('date', '==', today)
  .orderBy('totalPoints', 'desc')
  .orderBy('bestTime', 'asc')
  .limit(100);
```

### Caching Strategy

برای کاهش Firestore reads:

1. **Leaderboard:** Cache 5 دقیقه‌ای
2. **User profile:** Cache 10 دقیقه‌ای
3. **Winners:** Cache 1 ساعته
4. **Stats:** Cache 30 دقیقه‌ای

---

## 🔒 Security Rules

**مثال Firestore Security Rules:**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users collection
    match /users/{userId} {
      // کاربر فقط پروفایل خودش را می‌بیند
      allow read: if request.auth != null && request.auth.uid == userId;
      // Server-side writes only
      allow write: if false;
    }
    
    // Scores collection
    match /scores/{scoreId} {
      // همه می‌توانند ببینند
      allow read: if request.auth != null;
      // Server-side writes only
      allow write: if false;
    }
    
    // Daily leaderboard
    match /daily_leaderboard/{userId} {
      // همه می‌توانند ببینند
      allow read: if request.auth != null;
      // Server-side writes only
      allow write: if false;
    }
    
    // Winners
    match /winners/{winnerId} {
      // همه می‌توانند تاریخچه برندگان را ببینند
      allow read: if true;
      // Server-side writes only
      allow write: if false;
    }
    
    // Purchases
    match /purchases/{purchaseId} {
      // کاربر فقط خریدهای خودش را می‌بیند
      allow read: if request.auth != null 
                  && resource.data.userId == request.auth.uid;
      // Server-side writes only
      allow write: if false;
    }
    
    // Audit log - admin only
    match /audit_log/{logId} {
      allow read, write: if false;
    }
  }
}
```

**⚠️ نکته:** تمام writeها از طریق Firebase Admin SDK انجام می‌شوند که Security Rules را bypass می‌کند.

---

## 🧪 نمونه Queries

### Top 10 امروز
```javascript
const today = new Date().toISOString().split('T')[0];
const snapshot = await db.collection('daily_leaderboard')
  .where('date', '==', today)
  .orderBy('totalPoints', 'desc')
  .orderBy('bestTime', 'asc')
  .limit(10)
  .get();
```

### رتبه کاربر
```javascript
const userDoc = await db.collection('daily_leaderboard')
  .doc(userId)
  .get();

const above = await db.collection('daily_leaderboard')
  .where('date', '==', today)
  .where('totalPoints', '>', userDoc.data().totalPoints)
  .get();

const rank = above.size + 1;
```

### برندگان ماه گذشته
```javascript
const thirtyDaysAgo = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000)
  .toISOString().split('T')[0];

const snapshot = await db.collection('winners')
  .where('date', '>=', thirtyDaysAgo)
  .orderBy('date', 'desc')
  .orderBy('rank', 'asc')
  .get();
```

### کل فروش امروز
```javascript
const startOfDay = new Date();
startOfDay.setHours(0, 0, 0, 0);

const snapshot = await db.collection('purchases')
  .where('verifiedAt', '>=', Timestamp.fromDate(startOfDay))
  .get();

const totalRevenue = snapshot.docs.reduce((sum, doc) => 
  sum + doc.data().price, 0);
```

---

## 📦 Backup Strategy

### روش 1: Firebase CLI
```bash
# Export تمام Firestore
gcloud firestore export gs://your-bucket/backups/$(date +%Y%m%d)

# Import
gcloud firestore import gs://your-bucket/backups/20241203
```

### روش 2: Scheduled Backups
در Firebase Console:
1. Firestore → Backups
2. Schedule daily backups
3. Retention: 30 days

### روش 3: Programmatic Backup
```javascript
const admin = require('firebase-admin');
const bucket = admin.storage().bucket();

async function backupCollection(collectionName) {
  const snapshot = await db.collection(collectionName).get();
  const data = snapshot.docs.map(doc => ({
    id: doc.id,
    ...doc.data()
  }));
  
  const filename = `backup-${collectionName}-${Date.now()}.json`;
  const file = bucket.file(filename);
  await file.save(JSON.stringify(data, null, 2));
}
```

---

## 📊 مثال داده‌های واقعی

### کاربر نمونه
```json
{
  "userId": "abc123",
  "phoneNumber": "09123456789",
  "name": "علی رضایی",
  "coins": 150,
  "isPurchaser": true,
  "sheba": "2f8a1b3c4d5e6f7a8b9c0d1e2f3a4b5c",
  "shebaIV": "1a2b3c4d5e6f7a8b9c0d1e2f",
  "accountName": "9f8e7d6c5b4a3f2e1d0c9b8a7f6e5d4c",
  "accountNameIV": "5f4e3d2c1b0a9f8e7d6c5b4a",
  "createdAt": "2024-12-01T10:00:00Z",
  "lastActive": "2024-12-03T15:30:00Z"
}
```

### امتیاز نمونه
```json
{
  "userId": "abc123",
  "date": "2024-12-03",
  "correctAnswers": 9,
  "totalQuestions": 10,
  "time": 52.3,
  "points": 947,
  "imageIds": ["img001", "img002", "img003", "img004", "img005", 
               "img006", "img007", "img008", "img009", "img010"],
  "deviceId": "device-fingerprint-xyz",
  "ip": "1.2.3.4",
  "submittedAt": "2024-12-03T14:20:15Z",
  "cheatingScore": 0,
  "flags": []
}
```

### برنده نمونه
```json
{
  "userId": "abc123",
  "date": "2024-12-03",
  "rank": 1,
  "totalPoints": 4523,
  "bestTime": 42.1,
  "prizeAmount": 3000000,
  "claimed": true,
  "claimedAt": "2024-12-04T09:15:00Z",
  "paid": true,
  "paidAt": "2024-12-04T16:30:00Z",
  "transactionId": "TRX-20241204-001",
  "paidBy": "admin",
  "createdAt": "2024-12-04T00:01:00Z"
}
```

---

**نسخه:** 1.0.0  
**آخرین بروزرسانی:** آذر 1403
