const express = require('express');
const router = express.Router();
const bcrypt = require('bcrypt');
const { collections } = require('../config/firebase');
const { generateToken } = require('../middleware/auth');
const dailyReset = require('../jobs/dailyReset');

// Simple admin authentication middleware
async function adminAuth(req, res, next) {
  try {
    const authHeader = req.headers.authorization;
    
    if (!authHeader || !authHeader.startsWith('Basic ')) {
      return res.status(401).json({ error: 'Admin authentication required' });
    }

    const base64Credentials = authHeader.substring(6);
    const credentials = Buffer.from(base64Credentials, 'base64').toString('utf8');
    const [username, password] = credentials.split(':');

    if (username !== process.env.ADMIN_USERNAME) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    // Compare password with hash
    const isValid = await bcrypt.compare(password, process.env.ADMIN_PASSWORD_HASH);
    
    if (!isValid) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    next();
  } catch (error) {
    console.error('Admin auth error:', error);
    res.status(401).json({ error: 'Authentication failed' });
  }
}

// Get dashboard statistics
router.get('/stats', adminAuth, async (req, res) => {
  try {
    const today = new Date().toISOString().split('T')[0];

    // Total users
    const usersSnapshot = await collections.users.get();
    const totalUsers = usersSnapshot.size;

    // Active users (played in last 7 days)
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7);
    const activeUsersSnapshot = await collections.users
      .where('lastActive', '>=', sevenDaysAgo.toISOString())
      .get();
    const activeUsers = activeUsersSnapshot.size;

    // Total games played
    const scoresSnapshot = await collections.scores.get();
    const totalGames = scoresSnapshot.size;

    // Games today
    const todayGamesSnapshot = await collections.scores
      .where('date', '==', today)
      .get();
    const gamesToday = todayGamesSnapshot.size;

    // Total purchases
    const purchasesSnapshot = await collections.purchases.get();
    const totalPurchases = purchasesSnapshot.size;

    // Total revenue
    let totalRevenue = 0;
    purchasesSnapshot.forEach(doc => {
      totalRevenue += doc.data().price || 0;
    });

    // Purchasers count
    const purchasersSnapshot = await collections.users
      .where('isPurchaser', '==', true)
      .get();
    const totalPurchasers = purchasersSnapshot.size;

    // Total winners
    const winnersSnapshot = await collections.winners.get();
    const totalWinners = winnersSnapshot.size;

    // Pending prize claims
    const pendingClaimsSnapshot = await collections.winners
      .where('claimed', '==', true)
      .where('paid', '==', false)
      .get();
    const pendingClaims = pendingClaimsSnapshot.size;

    // Total prizes paid
    let totalPrizesPaid = 0;
    const paidWinnersSnapshot = await collections.winners
      .where('paid', '==', true)
      .get();
    paidWinnersSnapshot.forEach(doc => {
      totalPrizesPaid += doc.data().prizeAmount || 0;
    });

    res.json({
      success: true,
      stats: {
        users: {
          total: totalUsers,
          active: activeUsers,
          purchasers: totalPurchasers
        },
        games: {
          total: totalGames,
          today: gamesToday
        },
        revenue: {
          totalPurchases,
          totalRevenue,
          averagePerPurchaser: totalPurchasers > 0 ? Math.round(totalRevenue / totalPurchasers) : 0
        },
        prizes: {
          totalWinners,
          pendingClaims,
          totalPrizesPaid
        }
      }
    });
  } catch (error) {
    console.error('Get admin stats error:', error);
    res.status(500).json({ error: 'Failed to get statistics' });
  }
});

// Get all users (paginated)
router.get('/users', adminAuth, async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 50;
    const offset = parseInt(req.query.offset) || 0;

    const usersSnapshot = await collections.users
      .orderBy('createdAt', 'desc')
      .limit(limit)
      .offset(offset)
      .get();

    const users = usersSnapshot.docs.map(doc => {
      const data = doc.data();
      return {
        userId: data.userId,
        phoneNumber: data.phoneNumber,
        name: data.name,
        coins: data.coins || 0,
        isPurchaser: data.isPurchaser || false,
        createdAt: data.createdAt,
        lastActive: data.lastActive
      };
    });

    res.json({
      success: true,
      users,
      count: users.length
    });
  } catch (error) {
    console.error('Get users error:', error);
    res.status(500).json({ error: 'Failed to get users' });
  }
});

// Get user details (including encrypted Sheba)
router.get('/users/:userId', adminAuth, async (req, res) => {
  try {
    const userId = req.params.userId;

    const userDoc = await collections.users.doc(userId).get();
    
    if (!userDoc.exists) {
      return res.status(404).json({ error: 'User not found' });
    }

    const userData = userDoc.data();

    // Get user's wins
    const winsSnapshot = await collections.winners
      .where('userId', '==', userId)
      .get();

    const wins = winsSnapshot.docs.map(doc => doc.data());

    // Get purchase history
    const purchasesSnapshot = await collections.purchases
      .where('userId', '==', userId)
      .get();

    const purchases = purchasesSnapshot.docs.map(doc => doc.data());

    res.json({
      success: true,
      user: userData,
      wins,
      purchases
    });
  } catch (error) {
    console.error('Get user details error:', error);
    res.status(500).json({ error: 'Failed to get user details' });
  }
});

// Get pending prize claims
router.get('/pending-claims', adminAuth, async (req, res) => {
  try {
    const pendingSnapshot = await collections.winners
      .where('claimed', '==', true)
      .where('paid', '==', false)
      .orderBy('claimedAt', 'asc')
      .get();

    const claims = await Promise.all(pendingSnapshot.docs.map(async (doc) => {
      const data = doc.data();
      
      // Get user details (including Sheba for payment)
      const userDoc = await collections.users.doc(data.userId).get();
      const userData = userDoc.data();

      return {
        winnerId: doc.id,
        userId: data.userId,
        date: data.date,
        rank: data.rank,
        prizeAmount: data.prizeAmount,
        claimedAt: data.claimedAt,
        user: {
          name: userData.name,
          phoneNumber: userData.phoneNumber,
          sheba: userData.sheba, // Encrypted
          accountName: userData.accountName // Encrypted
        }
      };
    }));

    res.json({
      success: true,
      claims
    });
  } catch (error) {
    console.error('Get pending claims error:', error);
    res.status(500).json({ error: 'Failed to get pending claims' });
  }
});

// Mark prize as paid
router.post('/mark-paid', adminAuth, async (req, res) => {
  try {
    const { winnerId, transactionId } = req.body;

    if (!winnerId) {
      return res.status(400).json({ error: 'Winner ID required' });
    }

    const winnerRef = collections.winners.doc(winnerId);
    const winnerDoc = await winnerRef.get();

    if (!winnerDoc.exists) {
      return res.status(404).json({ error: 'Winner not found' });
    }

    await winnerRef.update({
      paid: true,
      paidAt: new Date().toISOString(),
      transactionId: transactionId || null
    });

    // Log payment
    await collections.audit.add({
      type: 'prize_paid',
      winnerId,
      transactionId,
      timestamp: new Date().toISOString()
    });

    res.json({
      success: true,
      message: 'Prize marked as paid'
    });
  } catch (error) {
    console.error('Mark paid error:', error);
    res.status(500).json({ error: 'Failed to mark as paid' });
  }
});

// Manual daily reset
router.post('/reset-daily', adminAuth, async (req, res) => {
  try {
    console.log('Admin triggered manual daily reset');
    
    await dailyReset.execute();

    res.json({
      success: true,
      message: 'Daily reset completed successfully'
    });
  } catch (error) {
    console.error('Manual reset error:', error);
    res.status(500).json({ error: 'Failed to reset daily leaderboard' });
  }
});

// Get audit logs
router.get('/audit-logs', adminAuth, async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 100;
    const type = req.query.type; // Filter by type

    let query = collections.audit.orderBy('timestamp', 'desc').limit(limit);

    if (type) {
      query = collections.audit
        .where('type', '==', type)
        .orderBy('timestamp', 'desc')
        .limit(limit);
    }

    const logsSnapshot = await query.get();

    const logs = logsSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data()
    }));

    res.json({
      success: true,
      logs
    });
  } catch (error) {
    console.error('Get audit logs error:', error);
    res.status(500).json({ error: 'Failed to get audit logs' });
  }
});

// Get revenue report
router.get('/revenue-report', adminAuth, async (req, res) => {
  try {
    const startDate = req.query.startDate; // YYYY-MM-DD
    const endDate = req.query.endDate; // YYYY-MM-DD

    let query = collections.purchases.orderBy('verifiedAt', 'desc');

    if (startDate) {
      query = query.where('verifiedAt', '>=', startDate);
    }
    if (endDate) {
      query = query.where('verifiedAt', '<=', endDate + 'T23:59:59.999Z');
    }

    const purchasesSnapshot = await query.get();

    const report = {
      totalPurchases: purchasesSnapshot.size,
      totalRevenue: 0,
      byProduct: {
        coins_50: { count: 0, revenue: 0 },
        coins_100: { count: 0, revenue: 0 },
        coins_200: { count: 0, revenue: 0 }
      }
    };

    purchasesSnapshot.forEach(doc => {
      const data = doc.data();
      report.totalRevenue += data.price || 0;
      
      if (report.byProduct[data.productId]) {
        report.byProduct[data.productId].count++;
        report.byProduct[data.productId].revenue += data.price || 0;
      }
    });

    res.json({
      success: true,
      report,
      period: { startDate, endDate }
    });
  } catch (error) {
    console.error('Get revenue report error:', error);
    res.status(500).json({ error: 'Failed to get revenue report' });
  }
});

module.exports = router;
