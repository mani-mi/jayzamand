const express = require('express');
const router = express.Router();
const Joi = require('joi');
const { collections } = require('../config/firebase');
const { verifyToken, optionalAuth } = require('../middleware/auth');
const { gameLimiter } = require('../middleware/rateLimiter');
const antiCheat = require('../services/antiCheat');
const leaderboardService = require('../services/leaderboard');

// Validation schema
const submitScoreSchema = Joi.object({
  score: Joi.number().integer().min(0).max(1000).required(),
  time: Joi.number().integer().min(10).max(10000).required(), // milliseconds
  stage: Joi.number().integer().min(1).max(10).required(),
  imageId: Joi.string().required(),
  hintsUsed: Joi.number().integer().min(0).max(2).required()
});

// Submit game score
router.post('/submit-score', verifyToken, gameLimiter, async (req, res) => {
  try {
    // Validate input
    const { error, value } = submitScoreSchema.validate(req.body);
    if (error) {
      return res.status(400).json({ error: error.details[0].message });
    }

    const { score, time, stage, imageId, hintsUsed } = value;
    const userId = req.user.id;

    // Anti-cheat validation
    const cheatCheck = await antiCheat.validateScore({
      userId,
      score,
      time,
      stage,
      imageId,
      hintsUsed
    });

    if (!cheatCheck.valid) {
      console.warn(`Cheat detected for user ${userId}: ${cheatCheck.reason}`);
      
      // Log suspicious activity
      await collections.audit.add({
        type: 'cheat_detected',
        userId,
        reason: cheatCheck.reason,
        data: { score, time, stage, imageId },
        timestamp: new Date().toISOString()
      });

      return res.status(400).json({ 
        error: 'Invalid game submission',
        reason: cheatCheck.reason 
      });
    }

    // Calculate points (higher score + faster time = more points)
    const basePoints = score * 10;
    const timeBonus = Math.max(0, 100 - Math.floor(time / 100));
    const totalPoints = basePoints + timeBonus;

    // Save score
    const scoreDoc = {
      userId,
      score,
      time,
      stage,
      imageId,
      hintsUsed,
      points: totalPoints,
      timestamp: new Date().toISOString(),
      date: new Date().toISOString().split('T')[0] // YYYY-MM-DD
    };

    await collections.scores.add(scoreDoc);

    // Update daily leaderboard
    await leaderboardService.updateLeaderboard(userId, totalPoints, time);

    // Get updated rank
    const rank = await leaderboardService.getUserRank(userId);

    // Log success
    await collections.audit.add({
      type: 'score_submitted',
      userId,
      points: totalPoints,
      stage,
      timestamp: new Date().toISOString()
    });

    res.json({
      success: true,
      points: totalPoints,
      rank: rank.rank,
      totalPlayers: rank.totalPlayers,
      message: 'Score submitted successfully'
    });
  } catch (error) {
    console.error('Submit score error:', error);
    res.status(500).json({ error: 'Failed to submit score' });
  }
});

// Get daily leaderboard
router.get('/leaderboard', optionalAuth, async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 100;
    const offset = parseInt(req.query.offset) || 0;

    const leaderboard = await leaderboardService.getDailyLeaderboard(limit, offset);

    // Get current user's rank if authenticated
    let myRank = null;
    if (req.user) {
      myRank = await leaderboardService.getUserRank(req.user.id);
    }

    res.json({
      success: true,
      leaderboard,
      myRank,
      date: new Date().toISOString().split('T')[0]
    });
  } catch (error) {
    console.error('Get leaderboard error:', error);
    res.status(500).json({ error: 'Failed to get leaderboard' });
  }
});

// Get my rank
router.get('/my-rank', verifyToken, async (req, res) => {
  try {
    const rank = await leaderboardService.getUserRank(req.user.id);

    res.json({
      success: true,
      ...rank
    });
  } catch (error) {
    console.error('Get rank error:', error);
    res.status(500).json({ error: 'Failed to get rank' });
  }
});

// Get my game history
router.get('/my-history', verifyToken, async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 20;
    
    const scoresSnapshot = await collections.scores
      .where('userId', '==', req.user.id)
      .orderBy('timestamp', 'desc')
      .limit(limit)
      .get();

    const history = scoresSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data()
    }));

    res.json({
      success: true,
      history
    });
  } catch (error) {
    console.error('Get history error:', error);
    res.status(500).json({ error: 'Failed to get history' });
  }
});

// Get game statistics
router.get('/stats', verifyToken, async (req, res) => {
  try {
    const userId = req.user.id;

    // Get total games played
    const scoresSnapshot = await collections.scores
      .where('userId', '==', userId)
      .get();

    const totalGames = scoresSnapshot.size;
    
    // Calculate average score and time
    let totalScore = 0;
    let totalTime = 0;
    let totalPoints = 0;

    scoresSnapshot.forEach(doc => {
      const data = doc.data();
      totalScore += data.score || 0;
      totalTime += data.time || 0;
      totalPoints += data.points || 0;
    });

    const avgScore = totalGames > 0 ? Math.round(totalScore / totalGames) : 0;
    const avgTime = totalGames > 0 ? Math.round(totalTime / totalGames) : 0;

    // Get best score
    const bestScoreSnapshot = await collections.scores
      .where('userId', '==', userId)
      .orderBy('points', 'desc')
      .limit(1)
      .get();

    const bestScore = bestScoreSnapshot.empty ? 0 : bestScoreSnapshot.docs[0].data().points;

    // Get current rank
    const rank = await leaderboardService.getUserRank(userId);

    res.json({
      success: true,
      stats: {
        totalGames,
        totalPoints,
        avgScore,
        avgTime,
        bestScore,
        currentRank: rank.rank,
        totalPlayers: rank.totalPlayers
      }
    });
  } catch (error) {
    console.error('Get stats error:', error);
    res.status(500).json({ error: 'Failed to get statistics' });
  }
});

module.exports = router;
