#!/bin/bash

###############################################################################
# Hads Backend Deployment Script
# استفاده: ./deploy.sh [environment]
# مثال: ./deploy.sh production
###############################################################################

set -e # Exit on error

# رنگ‌ها برای output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# متغیرها
ENVIRONMENT=${1:-production}
APP_NAME="hads-backend"
APP_DIR="/var/www/$APP_NAME"
BACKUP_DIR="/var/backups/$APP_NAME"
LOG_FILE="/var/log/$APP_NAME-deploy.log"

# توابع کمکی
log() {
    echo -e "${GREEN}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1" | tee -a "$LOG_FILE"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1" | tee -a "$LOG_FILE"
    exit 1
}

warn() {
    echo -e "${YELLOW}[WARNING]${NC} $1" | tee -a "$LOG_FILE"
}

# بررسی دسترسی root
if [[ $EUID -ne 0 ]]; then
   error "این اسکریپت باید با دسترسی root اجرا شود (sudo)"
fi

log "شروع deployment در محیط: $ENVIRONMENT"

# بررسی وجود Node.js
if ! command -v node &> /dev/null; then
    error "Node.js نصب نیست. ابتدا Node.js را نصب کنید."
fi

NODE_VERSION=$(node -v)
log "نسخه Node.js: $NODE_VERSION"

# بررسی وجود PM2
if ! command -v pm2 &> /dev/null; then
    warn "PM2 نصب نیست. در حال نصب..."
    npm install -g pm2
fi

# ایجاد دایرکتری backup
mkdir -p "$BACKUP_DIR"

# Backup از نسخه قبلی (در صورت وجود)
if [ -d "$APP_DIR" ]; then
    log "ایجاد backup از نسخه قبلی..."
    BACKUP_NAME="backup-$(date +'%Y%m%d-%H%M%S').tar.gz"
    tar -czf "$BACKUP_DIR/$BACKUP_NAME" -C "$APP_DIR" . 2>/dev/null || warn "Backup با خطا مواجه شد"
    
    # نگه‌داری فقط 5 backup آخر
    cd "$BACKUP_DIR" && ls -t | tail -n +6 | xargs rm -f -- 2>/dev/null || true
    cd -
fi

# ایجاد دایرکتری اپلیکیشن
mkdir -p "$APP_DIR"
cd "$APP_DIR"

# دانلود یا کپی کد
if [ -n "$GIT_REPO" ]; then
    log "دریافت کد از Git..."
    if [ -d .git ]; then
        git fetch origin
        git reset --hard origin/main
    else
        git clone "$GIT_REPO" .
    fi
else
    log "کپی فایل‌ها از محل فعلی..."
    # در صورت اجرای local، فایل‌ها قبلاً کپی شده‌اند
fi

# نصب dependencies
log "نصب dependencies..."
npm ci --only=production --no-audit

# بررسی وجود فایل .env
if [ ! -f .env ]; then
    error "فایل .env یافت نشد. لطفاً .env را ایجاد کنید."
fi

# بررسی وجود Firebase credentials
if [ ! -f serviceAccountKey.json ]; then
    error "فایل serviceAccountKey.json یافت نشد."
fi

# تست سلامت پیکربندی
log "تست پیکربندی..."
node -e "
require('dotenv').config();
const required = ['JWT_SECRET', 'FIREBASE_PROJECT_ID', 'ADMIN_USERNAME', 'ADMIN_PASSWORD'];
const missing = required.filter(key => !process.env[key]);
if (missing.length > 0) {
    console.error('متغیرهای محیطی گم‌شده:', missing.join(', '));
    process.exit(1);
}
console.log('پیکربندی صحیح است.');
" || error "خطا در پیکربندی"

# ایجاد دایرکتری logs
mkdir -p logs

# تنظیم permissions
chown -R www-data:www-data "$APP_DIR"
chmod -R 755 "$APP_DIR"
chmod 600 .env serviceAccountKey.json

# مدیریت PM2
log "مدیریت PM2..."

if pm2 describe "$APP_NAME" > /dev/null 2>&1; then
    log "Reload اپلیکیشن..."
    pm2 reload "$APP_NAME" --update-env
else
    log "Start اپلیکیشن..."
    pm2 start ecosystem.config.js --env "$ENVIRONMENT"
fi

# ذخیره پیکربندی PM2
pm2 save

# تنظیم startup script
pm2 startup systemd -u www-data --hp /var/www

# چک سلامت
log "بررسی سلامت سرویس..."
sleep 5

if pm2 describe "$APP_NAME" | grep -q "online"; then
    log "${GREEN}✓${NC} اپلیکیشن با موفقیت deploy شد"
    
    # تست health endpoint
    if command -v curl &> /dev/null; then
        HEALTH_CHECK=$(curl -s http://localhost:3000/health | grep -o "healthy" || echo "failed")
        if [ "$HEALTH_CHECK" = "healthy" ]; then
            log "${GREEN}✓${NC} Health check موفق بود"
        else
            warn "Health check با مشکل مواجه شد"
        fi
    fi
    
    # نمایش اطلاعات
    log "مشاهده logs: pm2 logs $APP_NAME"
    log "مانیتورینگ: pm2 monit"
    log "وضعیت: pm2 status"
    
else
    error "اپلیکیشن start نشد. لاگ‌ها را بررسی کنید: pm2 logs $APP_NAME"
fi

log "Deployment تکمیل شد!"

# اطلاعات نهایی
echo ""
echo "========================================="
echo "Deployment Summary"
echo "========================================="
echo "Environment: $ENVIRONMENT"
echo "App Directory: $APP_DIR"
echo "Node Version: $NODE_VERSION"
echo "Timestamp: $(date)"
echo "========================================="
