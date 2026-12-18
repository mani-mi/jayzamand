# 📊 VPS Monitoring & Operations Guide

## 🚀 بخش اول: Setup Monitoring

### 1. سیستم Alerting

```bash
# نصب monitoring tools
sudo apt-get install -y prometheus grafana-server node-exporter

# تنظیم Health Check Script
cat > /home/deploy/health-monitor.sh << 'EOF'
#!/bin/bash

BACKEND_URL="https://api.yourdomain.com/health"
ALERT_EMAIL="admin@yourdomain.com"

# چک کردن backend
STATUS=$(curl -s -o /dev/null -w "%{http_code}" $BACKEND_URL)

if [ "$STATUS" != "200" ]; then
  echo "🚨 Backend DOWN! Status: $STATUS" | mail -s "Alert: Backend Down" $ALERT_EMAIL
  docker-compose -f /home/deploy/hads-game/backend/docker-compose.prod.yml restart backend
fi

# چک کردن database
docker-compose -f /home/deploy/hads-game/backend/docker-compose.prod.yml exec -T postgres pg_isready -U hads_user || \
  echo "🚨 Database DOWN!" | mail -s "Alert: DB Down" $ALERT_EMAIL

# چک کردن storage
USAGE=$(df / | awk 'NR==2 {print $5}' | cut -d'%' -f1)
if [ "$USAGE" -gt 85 ]; then
  echo "⚠️  Disk usage: $USAGE%" | mail -s "Alert: Disk High" $ALERT_EMAIL
fi
EOF

chmod +x /home/deploy/health-monitor.sh
```

### 2. Cron برای Monitoring

```bash
# هر 5 دقیقه
*/5 * * * * /home/deploy/health-monitor.sh

# روزانه backup
0 2 * * * docker-compose -f /home/deploy/hads-game/backend/docker-compose.prod.yml exec postgres pg_dump -U hads_user hads_game_db | gzip > /backups/db_$(date +\%Y\%m\%d_\%H\%M\%S).sql.gz

# هفتگی cleanup
0 3 * * 0 docker system prune -af
```

---

## 📈 بخش دوم: مشاهده Performance

### Real-time Dashboard

```bash
# 1. CPU و Memory
docker stats --no-stream

# خروجی:
# CONTAINER ID   NAME         CPU %   MEM USAGE / LIMIT
# a1b2c3d4e5f6   hads_backend  0.5%   256MB / 4GB
# f6e5d4c3b2a1   hads_postgres 2.1%   512MB / 4GB
# e1f2d3c4b5a6   hads_redis    0.1%   64MB / 1GB

# 2. Logs Real-time
docker-compose -f docker-compose.prod.yml logs -f backend

# 3. Network
docker network stats

# 4. Volume
docker volume ls
```

---

## 🔧 بخش سوم: Common Operations

### بازآغاز Services

```bash
cd /home/deploy/hads-game/backend

# تمام services
docker-compose -f docker-compose.prod.yml restart

# یک service خاص
docker-compose -f docker-compose.prod.yml restart backend
docker-compose -f docker-compose.prod.yml restart postgres
docker-compose -f docker-compose.prod.yml restart redis
docker-compose -f docker-compose.prod.yml restart nginx
```

### نمایش و جستجو در Logs

```bash
# آخرین 50 خط
docker-compose logs backend | tail -50

# جستجو برای خطا
docker-compose logs backend | grep -i "error"

# جستجو برای user خاص
docker-compose logs backend | grep "09123456789"

# Timeline logs
docker-compose logs backend --timestamps
```

### Database Operations

```bash
# اتصال direct
docker-compose -f docker-compose.prod.yml exec postgres psql -U hads_user -d hads_game_db

# درون PostgreSQL:
\dt                    # تمام tables
SELECT COUNT(*) FROM users;  # تعداد users
SELECT * FROM users LIMIT 5; # 5 کاربر اول
\q                     # خروج

# Backup
docker-compose exec postgres pg_dump -U hads_user hads_game_db > backup.sql

# Restore
docker-compose exec -T postgres psql -U hads_user hads_game_db < backup.sql
```

### Redis Operations

```bash
# اتصال
docker-compose -f docker-compose.prod.yml exec redis redis-cli

# درون redis:
PING                   # تست (باید PONG برگردد)
KEYS *                 # تمام keys
GET leaderboard:today  # یک key
FLUSHALL               # پاک کردن (احتیاط!)
```

---

## 🚨 بخش چهارم: Problem Solving

### مشکل 1: Backend Crashes

```bash
# علت بیابی
docker-compose logs backend | tail -100

# معمولی causes:
# 1. Out of Memory
docker stats backend

# Solution:
docker-compose -f docker-compose.prod.yml down
docker-compose -f docker-compose.prod.yml up -d backend

# 2. Database Connection Lost
docker-compose -f docker-compose.prod.yml restart postgres

# 3. Redis Connection Lost
docker-compose -f docker-compose.prod.yml restart redis
```

### مشکل 2: Slow Queries

```bash
# چک کردن database
docker-compose exec postgres psql -U hads_user -d hads_game_db

# درون PostgreSQL:
EXPLAIN ANALYZE SELECT * FROM daily_entries WHERE date = TODAY();

# اگر slow است، index اضافه کن:
CREATE INDEX idx_daily_entries_date ON daily_entries(date);
CREATE INDEX idx_game_scores_user ON game_scores(user_id, created_at);
```

### مشکل 3: High Disk Usage

```bash
# چک کردن
df -h
du -sh /var/lib/docker

# پاک کردن
docker system prune -af      # حذف old containers/images
docker volume prune          # حذف unused volumes

# اگر database بزرگ است:
docker-compose exec postgres VACUUM FULL;
```

### مشکل 4: SSL Certificate Expired

```bash
# تجدید
docker-compose -f docker-compose.prod.yml run --rm certbot renew

# یا manual
docker-compose -f docker-compose.prod.yml exec nginx certbot renew
```

---

## 📊 بخش پنجم: Daily Operations

### صبح هر روز

```bash
#!/bin/bash
# morning-check.sh

echo "=== صبح چک‌کردن ==="

# 1. Backend status
curl -f https://api.yourdomain.com/health || echo "⚠️  Backend مشکل دارد"

# 2. Database status
docker-compose exec -T postgres pg_isready -U hads_user || echo "⚠️  DB مشکل دارد"

# 3. Disk space
DISK=$(df -h / | awk 'NR==2 {print $5}')
echo "💾 Disk usage: $DISK"

# 4. Yesterday leaderboard winners
docker-compose exec -T postgres psql -U hads_user hads_game_db -c \
  "SELECT rank, (SELECT name FROM users WHERE id = user_id), prize_amount FROM prize_claims WHERE date = CURRENT_DATE - 1 ORDER BY rank;"

# 5. Payment/transactions
docker-compose exec -T postgres psql -U hads_user hads_game_db -c \
  "SELECT COUNT(*), SUM(amount) FROM transactions WHERE DATE(created_at) = CURRENT_DATE;"

echo "✅ صبح چک‌کردن تمام شد"
```

### هفتگی Maintenance

```bash
# یکشنبه شب
docker-compose -f docker-compose.prod.yml exec postgres \
  pg_dump -U hads_user hads_game_db | \
  gzip > /backups/weekly_$(date +%Y%m%d).sql.gz

# Cleanup old logs
find /var/log/hads -mtime +30 -delete

# Check SSL certificate (expires in 30 days)
docker-compose exec nginx certbot certificates
```

---

## 📱 بخش ششم: User Support

### کاربر مشکل گزارش داد؟

```bash
# تاریخچه user را ببینید
docker-compose exec -T postgres psql -U hads_user hads_game_db -c \
  "SELECT * FROM users WHERE phone_number = '09123456789';"

# Score history
docker-compose exec -T postgres psql -U hads_user hads_game_db -c \
  "SELECT * FROM game_scores WHERE user_id = 'USER_ID' ORDER BY created_at DESC LIMIT 10;"

# Prize claims
docker-compose exec -T postgres psql -U hads_user hads_game_db -c \
  "SELECT * FROM prize_claims WHERE user_id = 'USER_ID' ORDER BY date DESC;"

# Transactions
docker-compose exec -T postgres psql -U hads_user hads_game_db -c \
  "SELECT * FROM transactions WHERE user_id = 'USER_ID' ORDER BY created_at DESC;"
```

---

## 🔐 بخش هفتم: Security Checks

### ماهانه Security Audit

```bash
# 1. دیده‌بانی فایل‌های sensitive
ls -la /home/deploy/hads-game/backend/.env*
# باید -rw------- یا -rw-r----- (نه world-readable!)

# 2. چک کردن open ports
sudo netstat -tuln

# 3. چک کردن failed logins
grep "Failed" /var/log/auth.log | tail -20

# 4. بروزرسانی security patches
sudo apt-get update
sudo apt-get upgrade

# 5. چک Docker security
docker system info | grep -i security
```

---

## 📈 بخش هشتم: Scaling Up

### وقتی DAU > 1000

```bash
# 1. افزایش server
# Hetzner dashboard → Upgrade CX21 to CX31

# 2. بعد از restart
docker-compose -f docker-compose.prod.yml down
docker-compose -f docker-compose.prod.yml up -d

# 3. Database optimization
docker-compose exec postgres psql -U hads_user hads_game_db -c "ANALYZE;"

# 4. Redis memory tune
docker-compose exec redis redis-cli CONFIG SET maxmemory-policy allkeys-lru
```

---

## ✅ Operational Checklist

```
روزانه:
☐ Morning health check
☐ جدول امتیازات reset (00:00)
☐ قرعه‌کشی سه برنده
☐ Payment processing

هفتگی:
☐ Database backup
☐ Log rotation
☐ Performance review
☐ User support tickets

ماهانه:
☐ Security audit
☐ Certificate renewal check
☐ Scaling assessment
☐ Cost review (if cloud)

سالانه:
☐ Full disaster recovery test
☐ Legal compliance audit
☐ Infrastructure upgrade
☐ Security penetration test
```

---

## 📞 Emergency Contacts

```
Backend Error? 
→ docker-compose logs backend | tail -100

Database Down?
→ docker-compose restart postgres

Disk Full?
→ docker system prune -af

SSL Expired?
→ docker-compose run --rm certbot renew

Hacked?
→ Change all secrets in .env.production
→ Restart all containers
→ Check logs for suspicious activity
```

---

**نیاز کمک داشتی؟ من همینجام!** 🚀
