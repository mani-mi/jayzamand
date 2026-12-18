#!/bin/bash

# 🚀 VPS DEPLOYMENT SCRIPT
# استفاده: ./deploy-vps.sh

set -e

echo "================================"
echo "🚀 Hads Game - VPS Deployment"
echo "================================"

# تنظیمات
DOMAIN="api.yourdomain.com"
SSH_HOST="user@your_vps_ip"
PROJECT_PATH="/home/user/hads-game"
REPO_URL="https://github.com/yourusername/hads-game.git"

# رنگ‌ها برای output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# ✅ مرحله 1: SSH به سرور
echo -e "${YELLOW}📡 Connecting to VPS...${NC}"
ssh $SSH_HOST << 'REMOTE_SCRIPT'

# ✅ مرحله 2: نصب dependencies
echo -e "${YELLOW}📦 Installing system dependencies...${NC}"
sudo apt-get update
sudo apt-get install -y curl git docker.io docker-compose

# ✅ مرحله 3: نصب Docker
echo -e "${YELLOW}🐳 Starting Docker service...${NC}"
sudo systemctl start docker
sudo systemctl enable docker

# ✅ مرحله 4: Clone کردن repository
echo -e "${YELLOW}📥 Cloning repository...${NC}"
if [ -d "$PROJECT_PATH" ]; then
    cd $PROJECT_PATH
    git pull origin main
else
    git clone $REPO_URL $PROJECT_PATH
    cd $PROJECT_PATH
fi

# ✅ مرحله 5: آماده‌سازی .env
echo -e "${YELLOW}⚙️  Creating .env file...${NC}"
cat > backend/.env.production << 'EOF'
NODE_ENV=production
PORT=3000
DB_HOST=postgres
DB_PORT=5432
DB_USER=hads_user
DB_PASSWORD=CHANGE_ME_SECURE_PASSWORD
DB_NAME=hads_game_db
REDIS_HOST=redis
REDIS_PORT=6379
JWT_SECRET=CHANGE_ME_MIN_32_CHARS_SECRET
ENCRYPTION_KEY=CHANGE_ME_32_HEX_CHARS
API_URL=https://api.yourdomain.com
FRONTEND_URL=https://yourdomain.com
MYKET_API_KEY=YOUR_MYKET_KEY
EOF

echo -e "${RED}⚠️  EDIT .env.production WITH YOUR SECRETS!${NC}"
read -p "Press enter after editing .env file..."

# ✅ مرحله 6: بناء Docker images
echo -e "${YELLOW}🏗️  Building Docker images...${NC}"
cd $PROJECT_PATH/backend
docker-compose -f docker-compose.prod.yml build

# ✅ مرحله 7: شروع containers
echo -e "${YELLOW}🚀 Starting containers...${NC}"
docker-compose -f docker-compose.prod.yml up -d

# ✅ مرحله 8: انتظار برای database ready
echo -e "${YELLOW}⏳ Waiting for database to be ready...${NC}"
sleep 15

# ✅ مرحله 9: اجرای migrations
echo -e "${YELLOW}📊 Running database migrations...${NC}"
docker-compose -f docker-compose.prod.yml exec -T postgres psql -U hads_user -d hads_game_db < migrations/001_init_schema.sql

# ✅ مرحله 10: تست health check
echo -e "${YELLOW}🏥 Testing health check...${NC}"
curl -f http://localhost:3000/health || echo "Health check failed"

# ✅ مرحله 11: تنظیم SSL
echo -e "${YELLOW}🔒 Setting up SSL certificate...${NC}"
docker-compose -f docker-compose.prod.yml up certbot -d

# تمام!
echo -e "${GREEN}✅ Deployment completed successfully!${NC}"
echo -e "${GREEN}📱 Backend running at: https://$DOMAIN${NC}"
echo -e "${GREEN}📊 Check logs: docker logs hads_backend${NC}"

REMOTE_SCRIPT

echo -e "${GREEN}✅ VPS Deployment Complete!${NC}"
