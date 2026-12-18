# Changelog

تمام تغییرات مهم این پروژه در این فایل مستند می‌شود.

فرمت بر اساس [Keep a Changelog](https://keepachangelog.com/fa/1.0.0/)

---

## [Unreleased]

### برنامه‌ریزی شده
- [ ] Swagger/OpenAPI documentation
- [ ] WebSocket support برای real-time leaderboard
- [ ] Push notifications برای برندگان
- [ ] Admin dashboard UI
- [ ] Data analytics و reporting
- [ ] A/B testing framework

---

## [1.0.0] - 2024-12-03

### اضافه شده
- ✅ Authentication system (register, login, JWT)
- ✅ Game score submission با anti-cheat validation
- ✅ Daily leaderboard با dual-key ranking (points + time)
- ✅ Prize management system (top 3 daily winners)
- ✅ Myket IAP integration
- ✅ Admin panel endpoints
- ✅ Daily reset cron job (00:00 Asia/Tehran)
- ✅ Rate limiting برای تمام endpoints
- ✅ Comprehensive logging با Morgan
- ✅ Sheba encryption برای امنیت داده‌های مالی
- ✅ Audit logging برای عملیات حساس

### Services
- ✅ **Leaderboard Service**: محاسبه رتبه، points formula، context window
- ✅ **Anti-Cheat Service**: 7-layer validation با cheat score 0-100
- ✅ **Myket Service**: IAP verification، duplicate prevention

### Documentation
- ✅ README.md (~6,000 کلمه) - راهنمای کامل setup و API
- ✅ DATABASE.md (~4,500 کلمه) - schema، indexes، Security Rules
- ✅ API_EXAMPLES.md - نمونه‌های عملی curl و Postman
- ✅ TESTING.md - راهنمای تست‌نویسی با Jest

### Infrastructure
- ✅ Dockerfile (multi-stage build)
- ✅ docker-compose.yml
- ✅ nginx.conf.example (SSL, security headers, rate limiting)
- ✅ PM2 ecosystem.config.js (clustering support)
- ✅ Deployment script (deploy.sh)
- ✅ Health check script

### Security
- ✅ JWT authentication
- ✅ bcrypt password hashing برای admin
- ✅ Helmet.js security headers
- ✅ CORS configuration
- ✅ Rate limiting (general, auth, game, billing)
- ✅ Input validation با Joi
- ✅ AES-256-CBC encryption برای Sheba numbers

### Database Collections
- ✅ users - اطلاعات کاربران
- ✅ scores - تاریخچه بازی‌ها
- ✅ daily_leaderboard - leaderboard روزانه
- ✅ winners - برندگان روزانه
- ✅ purchases - تاریخچه خریدها
- ✅ leaderboard_history - آرشیو leaderboard‌ها
- ✅ audit_log - لاگ عملیات حساس

### API Endpoints (20 total)
#### Auth (3)
- POST /api/auth/register
- POST /api/auth/login
- GET /api/auth/profile
- PUT /api/auth/sheba

#### Game (4)
- POST /api/game/submit-score
- GET /api/game/leaderboard
- GET /api/game/my-rank
- GET /api/game/stats

#### Billing (3)
- POST /api/billing/verify-purchase
- GET /api/billing/balance
- GET /api/billing/history

#### Prizes (5)
- GET /api/prizes/current-leaders
- GET /api/prizes/daily-winners
- POST /api/prizes/claim
- GET /api/prizes/my-wins
- GET /api/prizes/history

#### Admin (5)
- GET /api/admin/stats
- GET /api/admin/users
- GET /api/admin/pending-claims
- POST /api/admin/mark-paid
- POST /api/admin/reset-daily
- GET /api/admin/audit-logs
- GET /api/admin/revenue-report

### تنظیمات
- Environment variables در .env.example
- Firebase Admin SDK integration
- Myket API configuration
- Timezone support (Asia/Tehran)
- Configurable prize amounts
- Configurable anti-cheat thresholds

---

## نسخه‌های آینده

### [1.1.0] - برنامه‌ریزی شده
- WebSocket برای real-time leaderboard updates
- Push notifications
- Advanced analytics dashboard
- Automated prize payment integration

### [1.2.0] - برنامه‌ریزی شده
- Multi-language support
- Social features (friends, challenges)
- Achievement system
- Referral program

---

## یادداشت‌ها

### فرمت Semantic Versioning
- **MAJOR**: تغییرات breaking که با نسخه قبلی سازگار نیستند
- **MINOR**: قابلیت‌های جدید که backward-compatible هستند
- **PATCH**: bug fixes که backward-compatible هستند

### دسته‌بندی تغییرات
- **Added**: قابلیت‌های جدید
- **Changed**: تغییرات در قابلیت‌های موجود
- **Deprecated**: قابلیت‌هایی که به زودی حذف می‌شوند
- **Removed**: قابلیت‌های حذف شده
- **Fixed**: رفع باگ‌ها
- **Security**: رفع مشکلات امنیتی
