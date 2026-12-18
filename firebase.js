const admin = require('firebase-admin');
const path = require('path');

// Initialize Firebase Admin SDK
const serviceAccountPath = process.env.FIREBASE_SERVICE_ACCOUNT_PATH || './serviceAccountKey.json';

try {
  const serviceAccount = require(path.resolve(serviceAccountPath));
  
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
    projectId: process.env.FIREBASE_PROJECT_ID
  });

  console.log('✅ Firebase Admin initialized successfully');
} catch (error) {
  console.error('❌ Firebase Admin initialization failed:', error.message);
  process.exit(1);
}

const db = admin.firestore();
const auth = admin.auth();

// Firestore collections
const collections = {
  users: db.collection('users'),
  scores: db.collection('scores'),
  leaderboard: db.collection('leaderboard'),
  dailyLeaderboard: db.collection('daily_leaderboard'),
  leaderboardHistory: db.collection('leaderboard_history'),
  winners: db.collection('winners'),
  purchases: db.collection('purchases'),
  audit: db.collection('audit_log')
};

module.exports = {
  admin,
  db,
  auth,
  collections
};
