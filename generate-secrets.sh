#!/bin/bash

# تولید Encryption Key و JWT Secret
echo "🔐 Generating Security Keys..."
echo ""

# Encryption Key (32 hex chars)
ENCRYPTION_KEY=$(openssl rand -hex 16)
echo "Encryption Key:"
echo "ENCRYPTION_KEY=$ENCRYPTION_KEY"
echo ""

# JWT Secret (minimum 32 chars)
JWT_SECRET=$(openssl rand -base64 32)
echo "JWT Secret:"
echo "JWT_SECRET=$JWT_SECRET"
echo ""

# Database Password (secure random)
DB_PASSWORD=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-32)
echo "Database Password:"
echo "DB_PASSWORD=$DB_PASSWORD"
echo ""

# Redis Password
REDIS_PASSWORD=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-32)
echo "Redis Password:"
echo "REDIS_PASSWORD=$REDIS_PASSWORD"
echo ""

echo "✅ Copy these to your .env.production file"
echo "⚠️  KEEP THESE SECURE!"
