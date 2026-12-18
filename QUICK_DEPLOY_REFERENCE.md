# 🚀 QUICK START: Automated Deployment
# خلاصه استقرار خودکار

---

## ⚡ 3-Step Quick Start

### Step 1: Setup Environment (5 min)
```bash
cd /path/to/GAME_PACKAGE
./setup-environment.sh

# Answer questions:
# → Hetzner API Token
# → SSH Key Path (~/.ssh/vps_key)
# → Domain (api.yourgame.com)
# → Optional: Myket API, Sentry DSN
```

### Step 2: Deploy (15 min)
```bash
source ~/.env.vps-deployment
./deploy-master.sh

# Output:
# ✅ Server created: 123.45.67.89
# ✅ All services running
# 📱 Backend URL: https://api.yourgame.com
```

### Step 3: Validate (5 min)
```bash
./validate-deployment.sh

# Output:
# ✅ All 20 checks passed
# 🎉 VPS is ready!
```

---

## 📋 What Gets Deployed

| Component | Status | Location |
|-----------|--------|----------|
| PostgreSQL 16 | ✅ Running | Container |
| Redis 7 | ✅ Running | Container |
| Express Backend | ✅ Running | Container |
| Nginx Proxy | ✅ Running | Container |
| SSL/HTTPS | ✅ Configured | Let's Encrypt |
| Health Checks | ✅ Automated | Every 5 min |
| Daily Backups | ✅ Scheduled | 02:00 AM |

---

## 📱 After Deployment

### Update Flutter
```bash
cd GAME_PACKAGE/hads_project

# Edit: lib/services/api_service.dart
const baseUrl = 'https://api.yourgame.com';

# Build APK
flutter pub get
flutter build apk --release

# Result: build/app/outputs/flutter-app.apk
```

### Test Backend
```bash
# Health check
curl https://api.yourgame.com/health

# Register user
curl -X POST https://api.yourgame.com/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "phone": "+989121234567",
    "name": "Test User"
  }'

# Get leaderboard
curl https://api.yourgame.com/api/leaderboard
```

---

## 🔧 Available Scripts

### Main Scripts
| Script | Purpose | Time |
|--------|---------|------|
| `setup-environment.sh` | Configure deployment settings | 5 min |
| `deploy-master.sh` | Full VPS deployment | 15 min |
| `validate-deployment.sh` | Health check all services | 5 min |

### Utility Scripts (in backend/)
| Script | Purpose |
|--------|---------|
| `generate-secrets.sh` | Generate secure keys |
| `deploy-vps.sh` | Manual backend deploy |
| `health-check.js` | Monitor backend health |
| `backup.js` | Database backup |

---

## 💾 Important Files

```
GAME_PACKAGE/
├── .server-info           ← Server IP, ID (created by deploy)
├── .secrets               ← DB password, JWT, etc (keep safe!)
├── .env.vps-deployment    ← ~/.env.vps-deployment (created by setup)
├── deploy-master.sh       ← Main deployment script
├── validate-deployment.sh ← Health checks
├── setup-environment.sh   ← Environment setup
└── hads_project/
    ├── lib/services/api_service.dart  ← Update baseUrl here
    └── build/app/outputs/flutter-app.apk  ← Build output
```

---

## 🆘 Troubleshooting Quick Reference

| Problem | Command | Fix |
|---------|---------|-----|
| SSH won't connect | `ssh -i ~/.ssh/vps_key root@SERVER_IP` | Check key, wait 2 min |
| Backend not healthy | `./validate-deployment.sh` | Check logs, restart |
| Containers not running | `ssh root@SERVER_IP 'docker ps'` | `docker-compose restart` |
| Database connection failed | `ssh root@SERVER_IP 'docker logs postgres'` | Check password in .env |
| SSL not working | `ssh root@SERVER_IP 'certbot renew'` | Update DNS, wait 24h |

---

## 📊 Deployment Timeline

```
0 min:   Start setup-environment.sh
5 min:   Setup complete, .env.vps-deployment saved
5 min:   Start deploy-master.sh
8 min:   Server created on Hetzner (123.45.67.89)
10 min:  SSH ready, Docker installed
12 min:  Secrets generated, app deployed
14 min:  SSL certificate configured
15 min:  Deployment complete! ✅
15 min:  Start validate-deployment.sh
20 min:  All checks passed! 🎉
20 min:  Update Flutter, build APK
65 min:  APK ready for Myket upload
```

---

## 🔐 Security Checklist

- [ ] Keep `.secrets` file safe
- [ ] Store server IP securely
- [ ] Add server to password manager
- [ ] Update DNS after deployment
- [ ] Enable Firewall (UFW)
- [ ] Review backup location
- [ ] Test backup restore process
- [ ] Configure monitoring alerts

---

## 💰 Costs (Monthly)

| Item | Cost |
|------|------|
| Hetzner CX21 | €10.49 |
| SSL Certificate | FREE (Let's Encrypt) |
| Backups (included) | Included |
| **Total** | **€10.49** |

---

## 📞 Need Help?

1. Run: `./validate-deployment.sh`
2. Read: `AUTOMATED_DEPLOYMENT_GUIDE_FA.md`
3. Check: `VPS_OPERATIONS_GUIDE_FA.md`
4. SSH logs: `docker-compose logs`

---

## ✅ Deployment Checklist

```
[ ] Downloaded GAME_PACKAGE
[ ] Have Hetzner account & API token
[ ] Have SSH key (~/.ssh/vps_key)
[ ] Have domain name (optional)
[ ] Ran ./setup-environment.sh
[ ] Ran ./deploy-master.sh successfully
[ ] Ran ./validate-deployment.sh (all passed)
[ ] Updated Flutter baseUrl
[ ] Built APK successfully
[ ] Tested backend: curl /health
[ ] Ready to upload to Myket!
```

---

**Happy Deploying! 🚀**

For detailed guide: See `AUTOMATED_DEPLOYMENT_GUIDE_FA.md`
