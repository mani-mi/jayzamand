/**
 * PM2 Ecosystem Configuration
 * 
 * استفاده:
 *   pm2 start ecosystem.config.js
 *   pm2 start ecosystem.config.js --env production
 *   pm2 logs hads-backend
 *   pm2 monit
 *   pm2 restart hads-backend
 *   pm2 reload hads-backend
 *   pm2 stop hads-backend
 *   pm2 delete hads-backend
 * 
 * Auto-startup:
 *   pm2 startup
 *   pm2 save
 */

module.exports = {
  apps: [
    {
      name: 'hads-backend',
      script: './server.js',
      instances: 'max', // تعداد CPU cores
      exec_mode: 'cluster',
      
      // Environment
      env: {
        NODE_ENV: 'development',
        PORT: 3000
      },
      env_production: {
        NODE_ENV: 'production',
        PORT: 3000
      },
      
      // Restart strategies
      autorestart: true,
      watch: false, // در production false باشد
      max_memory_restart: '1G',
      
      // Logging
      error_file: './logs/pm2-error.log',
      out_file: './logs/pm2-out.log',
      log_date_format: 'YYYY-MM-DD HH:mm:ss Z',
      merge_logs: true,
      
      // Advanced
      listen_timeout: 10000,
      kill_timeout: 5000,
      wait_ready: true,
      max_restarts: 10,
      min_uptime: '10s',
      
      // Monitoring
      instance_var: 'INSTANCE_ID',
      
      // Source control
      ignore_watch: [
        'node_modules',
        'logs',
        '.git',
        '*.log'
      ],
      
      // Cron restart (اختیاری - restart هر شب ساعت 3)
      // cron_restart: '0 3 * * *',
      
      // پیام‌های سفارشی
      post_update: ['npm install', 'echo "App updated"']
    }
  ],
  
  // Deployment configuration (اختیاری)
  deploy: {
    production: {
      user: 'deploy',
      host: 'your-server.com',
      ref: 'origin/main',
      repo: 'git@github.com:your-repo/hads-backend.git',
      path: '/var/www/hads-backend',
      'post-deploy': 'npm install && pm2 reload ecosystem.config.js --env production',
      env: {
        NODE_ENV: 'production'
      }
    }
  }
};
