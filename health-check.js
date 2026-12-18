#!/usr/bin/env node

/**
 * Health Check Script
 * بررسی سلامت سرویس backend
 * 
 * استفاده:
 *   node scripts/health-check.js
 *   npm run health
 */

const http = require('http');

const HOST = process.env.HOST || 'localhost';
const PORT = process.env.PORT || 3000;
const TIMEOUT = 5000; // 5 seconds

console.log(`🔍 بررسی سلامت سرویس در ${HOST}:${PORT}...`);

const options = {
  hostname: HOST,
  port: PORT,
  path: '/health',
  method: 'GET',
  timeout: TIMEOUT
};

const req = http.request(options, (res) => {
  let data = '';

  res.on('data', (chunk) => {
    data += chunk;
  });

  res.on('end', () => {
    if (res.statusCode === 200) {
      try {
        const health = JSON.parse(data);
        console.log('✅ سرویس سالم است');
        console.log(`   Status: ${health.status}`);
        console.log(`   Uptime: ${Math.floor(health.uptime / 60)} دقیقه`);
        console.log(`   Timestamp: ${health.timestamp}`);
        process.exit(0);
      } catch (error) {
        console.error('❌ پاسخ نامعتبر:', data);
        process.exit(1);
      }
    } else {
      console.error(`❌ کد وضعیت نامعتبر: ${res.statusCode}`);
      console.error(`   پاسخ: ${data}`);
      process.exit(1);
    }
  });
});

req.on('error', (error) => {
  console.error('❌ خطا در اتصال به سرویس:');
  console.error(`   ${error.message}`);
  console.error('\n💡 بررسی کنید:');
  console.error('   - آیا سرویس در حال اجراست؟ (pm2 status)');
  console.error('   - آیا پورت صحیح است؟');
  console.error('   - آیا firewall اتصال را مسدود می‌کند؟');
  process.exit(1);
});

req.on('timeout', () => {
  console.error(`❌ Timeout: سرویس در ${TIMEOUT / 1000} ثانیه پاسخ نداد`);
  req.destroy();
  process.exit(1);
});

req.end();
