# ✅ جدول کامل Integration Checklist

## مرحله 1: تهیه سرور (30 دقیقه)

- [ ] **VPS خریدی**
  - [ ] OS: Ubuntu 22.04 LTS یا CentOS 8+
  - [ ] Specs: 2vCPU, 4GB RAM, 40GB SSD
  - [ ] Public IP دریافت شد
  
- [ ] **DNS Setup**
  - [ ] Domain خریدی (`yourdomain.com`)
  - [ ] DNS A record: `api.yourdomain.com` → VPS IP
  - [ ] DNS verified: `nslookup api.yourdomain.com`
  
- [ ] **Initial SSH Setup**
  - [ ] SSH به سرور شد: `ssh root@VPS_IP`
  - [ ] root password تغییر داد
  - [ ] New user ایجاد کرد: `adduser deploy`
  - [ ] sudo access داد

---

## مرحله 2: Docker Setup (20 دقیقه)

- [ ] **Docker Installation**
  - [ ] `curl -fsSL https://get.docker.com | sh`
  - [ ] user added to docker group: `sudo usermod -aG docker deploy`
  - [ ] Docker version: `docker --version`

- [ ] **Docker Compose Installation**
  - [ ] Downloaded: `curl -L ... -o /usr/local/bin/docker-compose`
  - [ ] Executable: `sudo chmod +x /usr/local/bin/docker-compose`
  - [ ] Version: `docker-compose --version`

- [ ] **Firewall Setup**
  - [ ] UFW enabled
  - [ ] Port 22 (SSH): open
  - [ ] Port 80 (HTTP): open
  - [ ] Port 443 (HTTPS): open

---

## مرحله 3: Project Setup (15 دقیقه)

- [ ] **Clone Repository**
  - [ ] `git clone <repo> /home/deploy/hads-game`
  - [ ] `.git/config` verified

- [ ] **Environment Configuration**
  - [ ] `.env.production` created
  - [ ] Database password set (32+ chars): `DB_PASSWORD=`
  - [ ] JWT secret set (32+ chars): `JWT_SECRET=`
  - [ ] Encryption key generated: `openssl rand -hex 16`
  - [ ] Myket API key added: `MYKET_API_KEY=`
  - [ ] All secrets are secure (not in git)

- [ ] **Files Verified**
  - [ ] `docker-compose.prod.yml` exists
  - [ ] `migrations/001_init_schema.sql` exists
  - [ ] `.env.production` correct values

---

## مرحله 4: Docker Compose Build (15 دقیقه)

- [ ] **Build Images**
  - [ ] `docker-compose -f docker-compose.prod.yml build`
  - [ ] All images built successfully
  - [ ] No errors in build output

- [ ] **Start Containers**
  - [ ] `docker-compose -f docker-compose.prod.yml up -d`
  - [ ] All containers running: `docker-compose ps`
  - [ ] Container status: all "Up"

---

## مرحله 5: Database Setup (10 دقیقه)

- [ ] **Wait for PostgreSQL**
  - [ ] `docker-compose logs postgres | grep "ready to accept"`
  - [ ] Wait 10-15 seconds for initialization

- [ ] **Run Migrations**
  - [ ] `docker-compose exec postgres psql -U hads_user -d hads_game_db < migrations/001_init_schema.sql`
  - [ ] Tables created successfully
  - [ ] Indexes created: `\dt` in psql

- [ ] **Test Database**
  - [ ] `docker-compose exec postgres psql -U hads_user -d hads_game_db`
  - [ ] `SELECT COUNT(*) FROM users;` → 0 (empty)
  - [ ] `\q` to exit

---

## مرحله 6: Backend Verification (10 دقیقه)

- [ ] **Health Check**
  - [ ] `curl http://localhost:3000/health`
  - [ ] Response: `{"status":"ok"}`

- [ ] **API Endpoints**
  - [ ] `curl http://localhost:3000/api/game/questions`
  - [ ] Returns questions array
  - [ ] `curl http://localhost:3000/api/game/leaderboard`
  - [ ] Returns leaderboard array

- [ ] **Backend Logs**
  - [ ] `docker-compose logs backend | tail -50`
  - [ ] No critical errors
  - [ ] All connections OK

---

## مرحله 7: SSL/TLS Certificate (10 دقیقه)

- [ ] **Request Certificate**
  - [ ] `docker-compose -f docker-compose.prod.yml run --rm certbot`
  - [ ] Follow prompts
  - [ ] Email confirmed

- [ ] **Start Nginx**
  - [ ] `docker-compose -f docker-compose.prod.yml up -d nginx`
  - [ ] Container running: `docker ps | grep nginx`

- [ ] **HTTPS Test**
  - [ ] `curl https://api.yourdomain.com/health`
  - [ ] Response successful
  - [ ] No SSL errors

- [ ] **Certificate Renewal Cron**
  - [ ] Added to crontab: `0 0 1 * * docker-compose ... run --rm certbot renew`

---

## مرحله 8: Flutter Integration (20 دقیقه)

- [ ] **Update Backend URL**
  - [ ] File: `hads_project/lib/services/api_service.dart`
  - [ ] Changed `baseUrl` to: `https://api.yourdomain.com`
  - [ ] Verified in code

- [ ] **Build APK**
  - [ ] `cd hads_project`
  - [ ] `flutter pub get`
  - [ ] `flutter build apk --release`
  - [ ] APK created: `build/app/outputs/flutter-app.release.apk`
  - [ ] File size reasonable (~80-120MB)

- [ ] **Test APK Installation**
  - [ ] Install on physical device: `flutter install`
  - [ ] App launches successfully
  - [ ] No crashes on startup

---

## مرحله 9: End-to-End Testing (30 دقیقه)

### Test 1: User Registration
- [ ] `curl -X POST https://api.yourdomain.com/api/auth/register`
  - [ ] Payload: phone, name, sheba, accountName
  - [ ] Response: 201 Created
  - [ ] User ID returned

### Test 2: User Login
- [ ] `curl -X POST https://api.yourdomain.com/api/auth/login`
  - [ ] Payload: phone number
  - [ ] Response: 200 OK
  - [ ] JWT token returned

### Test 3: Get Questions
- [ ] `curl https://api.yourdomain.com/api/game/questions`
  - [ ] Response: 10 random questions
  - [ ] Each has: id, imageUrl, options, difficulty

### Test 4: Submit Score
- [ ] `curl -X POST https://api.yourdomain.com/api/game/submit-score`
  - [ ] Headers: Authorization: Bearer TOKEN
  - [ ] Response: 200 OK
  - [ ] Score saved

### Test 5: Get Leaderboard
- [ ] `curl https://api.yourdomain.com/api/game/leaderboard`
  - [ ] Response: Top 100 users
  - [ ] Each has: rank, name, points, games

### Test 6: Purchase Coins (IAP)
- [ ] In app: Purchase 50 coins
  - [ ] Myket dialog appears
  - [ ] Transaction recorded
  - [ ] Coins added to balance

### Test 7: Claim Prize
- [ ] If in top 3: `curl -X POST https://api.yourdomain.com/api/prizes/claim`
  - [ ] Response: 200 OK
  - [ ] Prize amount added
  - [ ] Transaction logged

---

## مرحله 10: Monitoring Setup (15 دقیقه)

- [ ] **Health Check Script**
  - [ ] `create health-monitor.sh`
  - [ ] `chmod +x health-monitor.sh`
  - [ ] Added to crontab: `*/5 * * * * /path/to/health-monitor.sh`

- [ ] **Daily Backup**
  - [ ] Added cron: `0 2 * * * docker-compose exec postgres pg_dump ...`
  - [ ] Backups directory exists
  - [ ] Backup file created

- [ ] **Log Rotation**
  - [ ] Docker logs configured with max size
  - [ ] Old logs rotate automatically

---

## مرحله 11: Myket Registration (1-2 روز)

- [ ] **Developer Account**
  - [ ] Registered on myket.ir
  - [ ] Email verified
  - [ ] ID verified

- [ ] **App Configuration**
  - [ ] Package name: `com.yourdomain.hads`
  - [ ] App name: `جوایز میلیونی`
  - [ ] Privacy policy added
  - [ ] Terms & conditions added

- [ ] **IAP Products**
  - [ ] Product 1: 50 coins = 50,000 تومان
  - [ ] Product 2: 100 coins = 100,000 تومان
  - [ ] Product 3: 200 coins = 200,000 تومان
  - [ ] API key obtained

- [ ] **Backend Configuration**
  - [ ] Updated `.env.production`: `MYKET_API_KEY=`
  - [ ] Restarted backend: `docker-compose restart backend`

---

## مرحله 12: Legal & Compliance (3-5 روز)

- [ ] **Legal Review**
  - [ ] Consulted with attorney re: cash prizes
  - [ ] Terms & conditions drafted
  - [ ] Privacy policy drafted
  - [ ] All documents approved

- [ ] **Regulatory Compliance**
  - [ ] Payment method verified (Sheba encryption)
  - [ ] Tax documentation ready
  - [ ] Age verification implemented (18+)
  - [ ] User data handling policy in place

---

## مرحله 13: Pre-Launch Testing (1 روز)

- [ ] **Load Testing**
  - [ ] Simulated 100 concurrent users
  - [ ] Performance acceptable (< 500ms response time)
  - [ ] No crashes

- [ ] **Security Testing**
  - [ ] SQL injection tests: ✓ Protected
  - [ ] XSS tests: ✓ Protected
  - [ ] Rate limiting tests: ✓ Working
  - [ ] Token hijacking: ✓ Protected

- [ ] **Data Integrity**
  - [ ] Leaderboard calculated correctly
  - [ ] Prizes awarded to correct users
  - [ ] Transactions logged accurately
  - [ ] No data loss on crash

---

## مرحله 14: Soft Launch (Optional, 1 روز)

- [ ] **Beta Testing**
  - [ ] APK distributed to 100-500 testers
  - [ ] Feedback collected
  - [ ] Bugs fixed
  - [ ] User experience verified

---

## مرحله 15: Public Launch

- [ ] **Final Checks**
  - [ ] All endpoints tested ✓
  - [ ] SSL certificate valid ✓
  - [ ] Myket approval received ✓
  - [ ] Backups in place ✓
  - [ ] Monitoring running ✓
  - [ ] Team trained on operations ✓

- [ ] **APK Upload to Myket**
  - [ ] APK file uploaded
  - [ ] Release notes added (Persian)
  - [ ] Screenshots added
  - [ ] Category: Games
  - [ ] Submitted for review

- [ ] **Post-Launch Monitoring**
  - [ ] Server logs monitored
  - [ ] User feedback monitored
  - [ ] Payment processing verified
  - [ ] Daily leaderboard resets working
  - [ ] Prize payouts processing

---

## 📊 Status Summary

```
Phase          Tasks    Completed  Status
─────────────────────────────────────────
1. Server       4        ☐          ⏳
2. Docker       3        ☐          ⏳
3. Project      3        ☐          ⏳
4. Build        2        ☐          ⏳
5. Database     3        ☐          ⏳
6. Backend      3        ☐          ⏳
7. SSL          4        ☐          ⏳
8. Flutter      3        ☐          ⏳
9. E2E Tests    7        ☐          ⏳
10. Monitoring  3        ☐          ⏳
11. Myket       4        ☐          ⏳
12. Legal       4        ☐          ⏳
13. Pre-Launch  4        ☐          ⏳
14. Beta        4        ☐          ☐ Optional
15. Launch      5        ☐          ⏳
─────────────────────────────────────────
Total         64        0/64       0%
```

---

## 🎯 نتیجه گیری

```
✅ تمام items checked?
├─ Server آماده است
├─ Code تمام شد
├─ Database migrations اجرا شد
├─ SSL/TLS active
├─ Flutter connected
├─ E2E tests passed
├─ Myket registered
├─ Legal approved
├─ Monitoring setup
└─ 🎉 READY FOR LAUNCH!
```

---

**هر مشکلی داشتی؟ چک کن:** VPS_OPERATIONS_GUIDE_FA.md
