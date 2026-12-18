const express = require('express');
const router = express.Router();
const Joi = require('joi');
const { collections } = require('../config/firebase');
const { verifyToken, optionalAuth } = require('../middleware/auth');

// Prize amounts
const PRIZES = {
  1: parseInt(process.env.PRIZE_FIRST) || 3000000,
  2: parseInt(process.env.PRIZE_SECOND) || 2000000,
  3: parseInt(process.env.PRIZE_THIRD) || 1000000
};

// Get today's top 3 (current leaders)
router.get('/current-leaders', optionalAuth, async (req, res) => {
  try {
    const today = new Date().toISOString().split('T')[0];

    const leaderboardSnapshot = await collections.dailyLeaderboard
      .where('date', '==', today)
      .orderBy('totalPoints', 'desc')
      .orderBy('bestTime', 'asc')
      .limit(3)
      .get();

    const leaders = await Promise.all(leaderboardSnapshot.docs.map(async (doc, index) => {
      const data = doc.data();
      
      // Get user info (name only for public display)
      const userDoc = await collections.users.doc(data.userId).get();
      const userName = userDoc.exists ? userDoc.data().name : 'Unknown';

      return {
        rank: index + 1,
        userId: data.userId,
        name: userName,
        totalPoints: data.totalPoints,
        bestTime: data.bestTime,
        gamesPlayed: data.gamesPlayed,
        prize: PRIZES[index + 1] || 0
      };
    }));

    res.json({
      success: true,
      date: today,
      leaders,
      prizes: PRIZES
    });
  } catch (error) {
    console.error('Get current leaders error:', error);
    res.status(500).json({ error: 'Failed to get current leaders' });
  }
});

// Get previous day's winners
router.get('/daily-winners', optionalAuth, async (req, res) => {
  try {
    const date = req.query.date; // YYYY-MM-DD format
    
    if (!date) {
      return res.status(400).json({ error: 'Date parameter required' });
    }

    // Validate date format
    if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) {
      return res.status(400).json({ error: 'Invalid date format. Use YYYY-MM-DD' });
    }

    const winnersSnapshot = await collections.winners
      .where('date', '==', date)
      .orderBy('rank', 'asc')
      .get();

    const winners = await Promise.all(winnersSnapshot.docs.map(async (doc) => {
      const data = doc.data();
      
      // Get user info
      const userDoc = await collections.users.doc(data.userId).get();
      const userName = userDoc.exists ? userDoc.data().name : 'Unknown';

      return {
        rank: data.rank,
        name: userName,
        totalPoints: data.totalPoints,
        bestTime: data.bestTime,
        gamesPlayed: data.gamesPlayed,
        prize: data.prizeAmount,
        paid: data.paid || false,
        paidAt: data.paidAt || null
      };
    }));

    res.json({
      success: true,
      date,
      winners
    });
  } catch (error) {
    console.error('Get daily winners error:', error);
    res.status(500).json({ error: 'Failed to get daily winners' });
  }
});

// Claim prize (for winners to request payment)
router.post('/claim', verifyToken, async (req, res) => {
  try {
    const userId = req.user.id;
    const date = req.body.date; // YYYY-MM-DD

    if (!date) {
      return res.status(400).json({ error: 'Date parameter required' });
    }

    // Check if user is a winner for that date
    const winnerSnapshot = await collections.winners
      .where('userId', '==', userId)
      .where('date', '==', date)
      .limit(1)
      .get();

    if (winnerSnapshot.empty) {
      return res.status(404).json({ error: 'You are not a winner for this date' });
    }

    const winnerDoc = winnerSnapshot.docs[0];
    const winnerData = winnerDoc.data();

    // Check if already claimed
    if (winnerData.claimed) {
      return res.json({
        success: true,
        message: 'Prize already claimed',
        status: winnerData.paid ? 'paid' : 'pending',
        rank: winnerData.rank,
        prizeAmount: winnerData.prizeAmount,
        claimedAt: winnerData.claimedAt,
        paidAt: winnerData.paidAt
      });
    }

    // Mark as claimed
    await collections.winners.doc(winnerDoc.id).update({
      claimed: true,
      claimedAt: new Date().toISOString()
    });

    // Log claim
    await collections.audit.add({
      type: 'prize_claimed',
      userId,
      date,
      rank: winnerData.rank,
      prizeAmount: winnerData.prizeAmount,
      timestamp: new Date().toISOString()
    });

    res.json({
      success: true,
      message: 'Prize claim registered successfully',
      rank: winnerData.rank,
      prizeAmount: winnerData.prizeAmount,
      note: 'Your prize will be transferred to your registered Sheba account within 48 hours after identity verification.'
    });
  } catch (error) {
    console.error('Claim prize error:', error);
    res.status(500).json({ error: 'Failed to claim prize' });
  }
});

// Check if I won today/any day
router.get('/my-wins', verifyToken, async (req, res) => {
  try {
    const userId = req.user.id;

    const winsSnapshot = await collections.winners
      .where('userId', '==', userId)
      .orderBy('date', 'desc')
      .limit(10)
      .get();

    const wins = winsSnapshot.docs.map(doc => {
      const data = doc.data();
      return {
        date: data.date,
        rank: data.rank,
        prizeAmount: data.prizeAmount,
        totalPoints: data.totalPoints,
        claimed: data.claimed || false,
        claimedAt: data.claimedAt,
        paid: data.paid || false,
        paidAt: data.paidAt
      };
    });

    res.json({
      success: true,
      wins,
      totalWins: wins.length
    });
  } catch (error) {
    console.error('Get my wins error:', error);
    res.status(500).json({ error: 'Failed to get wins' });
  }
});

// Get all winners history (public)
router.get('/history', optionalAuth, async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 30;
    const offset = parseInt(req.query.offset) || 0;

    const winnersSnapshot = await collections.winners
      .orderBy('date', 'desc')
      .limit(limit)
      .offset(offset)
      .get();

    const winners = await Promise.all(winnersSnapshot.docs.map(async (doc) => {
      const data = doc.data();
      
      // Get user name (anonymize for privacy)
      const userDoc = await collections.users.doc(data.userId).get();
      let displayName = 'User';
      
      if (userDoc.exists) {
        const fullName = userDoc.data().name;
        // Anonymize: "علی رضایی" -> "علی ر."
        const parts = fullName.split(' ');
        displayName = parts[0] + (parts.length > 1 ? ' ' + parts[1].charAt(0) + '.' : '');
      }

      return {
        date: data.date,
        rank: data.rank,
        name: displayName,
        prizeAmount: data.prizeAmount,
        paid: data.paid || false
      };
    }));

    res.json({
      success: true,
      winners
    });
  } catch (error) {
    console.error('Get winners history error:', error);
    res.status(500).json({ error: 'Failed to get winners history' });
  }
});

module.exports = router;
