#!/usr/bin/env node

/**
 * Firestore Backup Script
 * پشتیبان‌گیری از Firestore collections
 */

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

require('dotenv').config();

if (!admin.apps.length) {
  const serviceAccount = require(process.env.FIREBASE_SERVICE_ACCOUNT_PATH || '../serviceAccountKey.json');
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount)
  });
}

const db = admin.firestore();

const COLLECTIONS = ['users', 'scores', 'daily_leaderboard', 'winners', 'purchases', 'leaderboard_history', 'audit_log'];
const BACKUP_DIR = path.join(__dirname, '..', 'backups');
const timestamp = new Date().toISOString().replace(/[:.]/g, '-');
const backupPath = path.join(BACKUP_DIR, `backup-${timestamp}`);

if (!fs.existsSync(BACKUP_DIR)) fs.mkdirSync(BACKUP_DIR, { recursive: true });
fs.mkdirSync(backupPath, { recursive: true });

console.log(`📦 شروع پشتیبان‌گیری...`);
console.log(`📁 مسیر: ${backupPath}\n`);

async function backupCollection(collectionName) {
  try {
    console.log(`⏳ ${collectionName}...`);
    const snapshot = await db.collection(collectionName).get();
    const documents = [];
    snapshot.forEach(doc => documents.push({ id: doc.id, ...doc.data() }));
    fs.writeFileSync(path.join(backupPath, `${collectionName}.json`), JSON.stringify(documents, null, 2));
    console.log(`✅ ${collectionName}: ${documents.length} سند\n`);
    return { collection: collectionName, count: documents.length };
  } catch (error) {
    console.error(`❌ ${collectionName}: ${error.message}`);
    return { collection: collectionName, count: 0, error: error.message };
  }
}

async function backup() {
  const startTime = Date.now();
  const results = [];
  for (const collection of COLLECTIONS) results.push(await backupCollection(collection));
  
  const metadata = {
    timestamp: new Date().toISOString(),
    duration: Date.now() - startTime,
    collections: results,
    totalDocuments: results.reduce((sum, r) => sum + r.count, 0)
  };
  
  fs.writeFileSync(path.join(backupPath, 'metadata.json'), JSON.stringify(metadata, null, 2));
  console.log(`\n✅ پشتیبان‌گیری با موفقیت انجام شد\n`);
  process.exit(0);
}

backup().catch(error => {
  console.error('❌ خطا:', error);
  process.exit(1);
});
