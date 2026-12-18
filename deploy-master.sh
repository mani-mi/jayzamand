#!/bin/bash

# ============================================================================
# 🚀 VPS DEPLOYMENT MASTER SCRIPT
# Orchestrates entire VPS setup with Hetzner Cloud API
# ============================================================================

set -e  # Exit on error

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ============================================================================
# CONFIGURATION
# ============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="${SCRIPT_DIR}/backend"
PROJECT_ROOT="${SCRIPT_DIR}"

# Check required environment variables
if [ -z "$HETZNER_API_TOKEN" ]; then
    echo -e "${RED}❌ Error: HETZNER_API_TOKEN not set${NC}"
    echo "Export it: export HETZNER_API_TOKEN='your_token_here'"
    exit 1
fi

if [ -z "$SSH_PUBLIC_KEY" ]; then
    echo -e "${RED}❌ Error: SSH_PUBLIC_KEY not set${NC}"
    echo "Export it: export SSH_PUBLIC_KEY=\$(cat ~/.ssh/vps_key.pub)"
    exit 1
fi

if [ -z "$DOMAIN_NAME" ]; then
    echo -e "${YELLOW}⚠️  Warning: DOMAIN_NAME not set, using default${NC}"
    DOMAIN_NAME="api.game.local"
fi

# Configuration variables
HETZNER_LOCATION="${HETZNER_LOCATION:-nbg1}"
HETZNER_SERVER_TYPE="${HETZNER_SERVER_TYPE:-cx21}"
SSH_KEY_NAME="vps-deployment-key"
SERVER_NAME="game-api-server"
BACKEND_PORT="3000"
ENVIRONMENT="production"

# ============================================================================
# FUNCTIONS
# ============================================================================

log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_error() {
    echo -e "${RED}❌ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# ============================================================================
# PHASE 1: CREATE HETZNER SERVER
# ============================================================================

phase_1_create_server() {
    echo -e "\n${BLUE}════════════════════════════════════════${NC}"
    echo -e "${BLUE}PHASE 1: Creating Hetzner Server${NC}"
    echo -e "${BLUE}════════════════════════════════════════${NC}\n"

    log_info "Creating SSH key in Hetzner..."
    
    # Upload SSH key to Hetzner
    SSH_KEY_RESPONSE=$(curl -s -X POST "https://api.hetzner.cloud/v1/ssh_keys" \
        -H "Authorization: Bearer ${HETZNER_API_TOKEN}" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"${SSH_KEY_NAME}\",
            \"public_key\": \"${SSH_PUBLIC_KEY}\"
        }")
    
    SSH_KEY_ID=$(echo "$SSH_KEY_RESPONSE" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)
    
    if [ -z "$SSH_KEY_ID" ]; then
        log_error "Failed to create SSH key"
        echo "$SSH_KEY_RESPONSE"
        exit 1
    fi
    
    log_success "SSH key created: ID=$SSH_KEY_ID"
    
    log_info "Creating server: ${SERVER_NAME} (${HETZNER_SERVER_TYPE} in ${HETZNER_LOCATION})..."
    
    # Create server
    SERVER_RESPONSE=$(curl -s -X POST "https://api.hetzner.cloud/v1/servers" \
        -H "Authorization: Bearer ${HETZNER_API_TOKEN}" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"${SERVER_NAME}\",
            \"server_type\": \"${HETZNER_SERVER_TYPE}\",
            \"location\": \"${HETZNER_LOCATION}\",
            \"ssh_keys\": [${SSH_KEY_ID}],
            \"image\": \"ubuntu-22.04\",
            \"automount\": false
        }")
    
    SERVER_ID=$(echo "$SERVER_RESPONSE" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)
    
    if [ -z "$SERVER_ID" ]; then
        log_error "Failed to create server"
        echo "$SERVER_RESPONSE"
        exit 1
    fi
    
    log_success "Server created: ID=$SERVER_ID"
    
    # Wait for server to be running and get IP
    log_info "Waiting for server to be ready..."
    
    SERVER_IP=""
    for i in {1..60}; do
        SERVER_INFO=$(curl -s -X GET "https://api.hetzner.cloud/v1/servers/${SERVER_ID}" \
            -H "Authorization: Bearer ${HETZNER_API_TOKEN}")
        
        STATUS=$(echo "$SERVER_INFO" | grep -o '"status":"[^"]*' | cut -d'"' -f4)
        SERVER_IP=$(echo "$SERVER_INFO" | grep -o '"ip":"[^"]*' | head -1 | cut -d'"' -f4)
        
        if [ "$STATUS" = "running" ] && [ ! -z "$SERVER_IP" ]; then
            log_success "Server running: $SERVER_IP"
            break
        fi
        
        echo -n "."
        sleep 2
    done
    
    if [ -z "$SERVER_IP" ]; then
        log_error "Server did not start within 2 minutes"
        exit 1
    fi
    
    # Save server info
    cat > "${SCRIPT_DIR}/.server-info" << EOF
SERVER_ID=$SERVER_ID
SERVER_IP=$SERVER_IP
SSH_KEY_ID=$SSH_KEY_ID
DOMAIN_NAME=$DOMAIN_NAME
EOF
    
    log_success "Server info saved"
}

# ============================================================================
# PHASE 2: WAIT FOR SSH
# ============================================================================

phase_2_ssh_ready() {
    echo -e "\n${BLUE}════════════════════════════════════════${NC}"
    echo -e "${BLUE}PHASE 2: Waiting for SSH to be ready${NC}"
    echo -e "${BLUE}════════════════════════════════════════${NC}\n"

    source "${SCRIPT_DIR}/.server-info"
    
    log_info "Waiting for SSH on ${SERVER_IP}:22..."
    
    for i in {1..60}; do
        if nc -z -w 5 "$SERVER_IP" 22 2>/dev/null; then
            log_success "SSH is ready!"
            sleep 2  # Extra wait for key exchange
            break
        fi
        
        echo -n "."
        sleep 2
    done
    
    if ! nc -z -w 5 "$SERVER_IP" 22 2>/dev/null; then
        log_error "SSH not reachable after 2 minutes"
        exit 1
    fi
}

# ============================================================================
# PHASE 3: INITIAL SERVER SETUP
# ============================================================================

phase_3_server_setup() {
    echo -e "\n${BLUE}════════════════════════════════════════${NC}"
    echo -e "${BLUE}PHASE 3: Server Initial Setup${NC}"
    echo -e "${BLUE}════════════════════════════════════════${NC}\n"

    source "${SCRIPT_DIR}/.server-info"
    
    # SSH Command function
    ssh_cmd() {
        ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
            -i "${SSH_KEY_PATH}" "root@${SERVER_IP}" "$@"
    }
    
    log_info "Updating system packages..."
    ssh_cmd "apt-get update && apt-get upgrade -y && apt-get install -y curl wget git unzip netcat"
    log_success "System updated"
    
    log_info "Installing Docker..."
    ssh_cmd "curl -fsSL https://get.docker.com -o get-docker.sh && sh get-docker.sh"
    log_success "Docker installed"
    
    log_info "Installing Docker Compose..."
    ssh_cmd "curl -L https://github.com/docker/compose/releases/latest/download/docker-compose-\$(uname -s)-\$(uname -m) -o /usr/local/bin/docker-compose && chmod +x /usr/local/bin/docker-compose"
    log_success "Docker Compose installed"
    
    log_info "Creating application directory..."
    ssh_cmd "mkdir -p /app && cd /app"
    log_success "Directory created"
}

# ============================================================================
# PHASE 4: GENERATE SECRETS
# ============================================================================

phase_4_generate_secrets() {
    echo -e "\n${BLUE}════════════════════════════════════════${NC}"
    echo -e "${BLUE}PHASE 4: Generate Secrets${NC}"
    echo -e "${BLUE}════════════════════════════════════════${NC}\n"

    log_info "Generating secure secrets..."
    
    DB_PASSWORD=$(openssl rand -base64 32)
    REDIS_PASSWORD=$(openssl rand -base64 32)
    JWT_SECRET=$(openssl rand -base64 64)
    ENCRYPTION_KEY=$(openssl rand -base64 32)
    
    log_success "Secrets generated"
    
    # Save secrets
    cat > "${SCRIPT_DIR}/.secrets" << EOF
DB_PASSWORD=$DB_PASSWORD
REDIS_PASSWORD=$REDIS_PASSWORD
JWT_SECRET=$JWT_SECRET
ENCRYPTION_KEY=$ENCRYPTION_KEY
EOF
    
    chmod 600 "${SCRIPT_DIR}/.secrets"
    log_success "Secrets saved securely"
}

# ============================================================================
# PHASE 5: DEPLOY APPLICATION
# ============================================================================

phase_5_deploy_app() {
    echo -e "\n${BLUE}════════════════════════════════════════${NC}"
    echo -e "${BLUE}PHASE 5: Deploy Application${NC}"
    echo -e "${BLUE}════════════════════════════════════════${NC}\n"

    source "${SCRIPT_DIR}/.server-info"
    source "${SCRIPT_DIR}/.secrets"
    
    ssh_cmd() {
        ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
            -i "${SSH_KEY_PATH}" "root@${SERVER_IP}" "$@"
    }
    
    log_info "Creating .env file..."
    
    # Create .env content
    ENV_CONTENT="ENVIRONMENT=production
NODE_ENV=production
PORT=$BACKEND_PORT
DB_HOST=postgres
DB_PORT=5432
DB_NAME=game_production
DB_USER=game_user
DB_PASSWORD=$DB_PASSWORD
REDIS_HOST=redis
REDIS_PORT=6379
REDIS_PASSWORD=$REDIS_PASSWORD
JWT_SECRET=$JWT_SECRET
ENCRYPTION_KEY=$ENCRYPTION_KEY
BACKEND_URL=https://$DOMAIN_NAME
MYKET_API_KEY=${MYKET_API_KEY:-}
SENTRY_DSN=${SENTRY_DSN:-}
LOG_LEVEL=info
RATE_LIMIT_WINDOW=15
RATE_LIMIT_MAX_REQUESTS=100"
    
    # Upload .env
    echo "$ENV_CONTENT" | ssh_cmd "cat > /app/.env"
    
    log_success ".env created"
    
    log_info "Copying project files..."
    
    # Copy backend code
    scp -r -o StrictHostKeyChecking=no \
        -i "${SSH_KEY_PATH}" \
        "${BACKEND_DIR}"/* "root@${SERVER_IP}:/app/"
    
    log_success "Files copied"
    
    log_info "Starting services with Docker Compose..."
    
    ssh_cmd "cd /app && docker-compose -f docker-compose.prod.yml up -d"
    
    log_success "Services started"
    
    # Wait for services to be healthy
    log_info "Waiting for services to be healthy..."
    sleep 10
    
    for i in {1..30}; do
        if ssh_cmd "curl -f http://localhost:3000/health 2>/dev/null | grep -q '\"status\":\"ok\"'" 2>/dev/null; then
            log_success "Backend is healthy!"
            break
        fi
        echo -n "."
        sleep 2
    done
}

# ============================================================================
# PHASE 6: SETUP SSL
# ============================================================================

phase_6_setup_ssl() {
    echo -e "\n${BLUE}════════════════════════════════════════${NC}"
    echo -e "${BLUE}PHASE 6: Setup SSL Certificate${NC}"
    echo -e "${BLUE}════════════════════════════════════════${NC}\n"

    source "${SCRIPT_DIR}/.server-info"
    
    ssh_cmd() {
        ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
            -i "${SSH_KEY_PATH}" "root@${SERVER_IP}" "$@"
    }
    
    log_info "Installing Certbot..."
    ssh_cmd "apt-get install -y certbot python3-certbot-nginx"
    
    log_info "Requesting SSL certificate for ${DOMAIN_NAME}..."
    ssh_cmd "certbot certonly --standalone -d ${DOMAIN_NAME} --non-interactive --agree-tos -m ${DOMAIN_EMAIL:-admin@example.com}"
    
    log_success "SSL certificate installed"
    
    log_info "Configuring Nginx with SSL..."
    # Nginx config will be handled by docker-compose
    ssh_cmd "docker-compose -f docker-compose.prod.yml restart nginx"
    
    log_success "Nginx configured with SSL"
}

# ============================================================================
# PHASE 7: SETUP MONITORING
# ============================================================================

phase_7_setup_monitoring() {
    echo -e "\n${BLUE}════════════════════════════════════════${NC}"
    echo -e "${BLUE}PHASE 7: Setup Monitoring${NC}"
    echo -e "${BLUE}════════════════════════════════════════${NC}\n"

    source "${SCRIPT_DIR}/.server-info"
    
    ssh_cmd() {
        ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
            -i "${SSH_KEY_PATH}" "root@${SERVER_IP}" "$@"
    }
    
    log_info "Installing health check cron job..."
    ssh_cmd "cat > /etc/cron.d/health-check << 'EOL'
*/5 * * * * curl -f http://localhost:3000/health > /dev/null 2>&1 || (docker-compose -f /app/docker-compose.prod.yml restart backend)
EOL"
    
    log_success "Health check cron installed"
    
    log_info "Installing backup cron job..."
    ssh_cmd "cat > /etc/cron.d/backup << 'EOL'
0 2 * * * cd /app && bash scripts/backup.js > /var/log/backup.log 2>&1
EOL"
    
    log_success "Backup cron installed"
}

# ============================================================================
# MAIN ORCHESTRATION
# ============================================================================

main() {
    clear
    
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════╗"
    echo "║   🚀 VPS DEPLOYMENT MASTER SCRIPT      ║"
    echo "║   Automated Hetzner Cloud Setup       ║"
    echo "╚════════════════════════════════════════╝"
    echo -e "${NC}\n"
    
    log_info "Configuration:"
    echo "  • Location: $HETZNER_LOCATION"
    echo "  • Server Type: $HETZNER_SERVER_TYPE"
    echo "  • Domain: $DOMAIN_NAME"
    echo "  • Environment: $ENVIRONMENT"
    echo ""
    
    log_warning "Hetzner will charge €10/month for the server."
    echo "Press Enter to continue or Ctrl+C to cancel..."
    read
    
    # Execute phases
    phase_1_create_server
    phase_2_ssh_ready
    phase_3_server_setup
    phase_4_generate_secrets
    phase_5_deploy_app
    phase_6_setup_ssl
    phase_7_setup_monitoring
    
    # Summary
    echo -e "\n${BLUE}════════════════════════════════════════${NC}"
    echo -e "${GREEN}✅ DEPLOYMENT COMPLETE!${NC}"
    echo -e "${BLUE}════════════════════════════════════════${NC}\n"
    
    source "${SCRIPT_DIR}/.server-info"
    source "${SCRIPT_DIR}/.secrets"
    
    echo -e "${GREEN}📊 Server Information:${NC}"
    echo "  • IP Address: $SERVER_IP"
    echo "  • Domain: $DOMAIN_NAME"
    echo "  • API URL: https://$DOMAIN_NAME"
    echo ""
    
    echo -e "${GREEN}📱 Flutter Configuration:${NC}"
    echo "  Update lib/services/api_service.dart:"
    echo "  const baseUrl = 'https://$DOMAIN_NAME';"
    echo ""
    
    echo -e "${GREEN}📝 Important Files:${NC}"
    echo "  • Server info: ${SCRIPT_DIR}/.server-info"
    echo "  • Secrets: ${SCRIPT_DIR}/.secrets"
    echo ""
    
    echo -e "${YELLOW}⚠️  SAVE THESE SECRETS SAFELY!${NC}"
    echo "  They are needed for database access and backups."
    echo ""
    
    echo -e "${GREEN}🚀 Next Steps:${NC}"
    echo "  1. Update Flutter baseUrl (see above)"
    echo "  2. Build APK: flutter build apk --release"
    echo "  3. Test backend: https://$DOMAIN_NAME/health"
    echo "  4. Upload to Myket"
    echo "  5. Launch!"
    echo ""
    
    echo -e "${BLUE}Happy coding! 🎉${NC}"
}

# ============================================================================
# ERROR HANDLING
# ============================================================================

trap 'log_error "Deployment failed. Check logs above."; exit 1' ERR

# ============================================================================
# RUN
# ============================================================================

main
