const express = require('express');
const router = express.Router();
const pool = require('../config/database');
const redis = require('../config/redis');
const { verifyToken } = require('../middleware/auth');
const { gameLimiter } = require('../middleware/rateLimiter');
const antiCheat = require('../services/antiCheat');
const leaderboardService = require('../services/leaderboard');

// Get today's questions
router.get('/questions', async (req, res) => {
  try {
    // Try to get from Redis cache
    const cached = await redis.get('daily_questions');
    if (cached) {
      return res.json(JSON.parse(cached));
    }

    // Fallback: return questions from database or file
    const questions = require('../data/questions.json');
    
    // Cache for 1 hour
    await redis.setEx('daily_questions', 3600, JSON.stringify(questions));

    res.json(questions);
  } catch (error) {
    console.error('Get questions error:', error);
    res.status(500).json({ error: 'Failed to fetch questions' });
  }
});

// Submit game score
router.post('/submit-score', verifyToken, gameLimiter, async (req, res) => {
  try {
    const { score, time, stage, imageId, hintsUsed } = req.body;
    const userId = req.user.id;

    // Validate input
    if (!score || !time || !imageId) {
      return res.status(400).json({ error: 'Missing required fields' });
    }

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
      
      // Log cheat attempt
      await pool.query(
        `INSERT INTO cheat_reports (user_id, reason, score_data, severity)
         VALUES ($1, $2, $3, $4)`,
        [userId, cheatCheck.reason, JSON.stringify({ score, time, imageId }), 'medium']
      );

      return res.status(400).json({ 
        error: 'Invalid game submission',
        reason: cheatCheck.reason 
      });
    }

    // Calculate points
    const basePoints = score * 10;
    const timeBonus = Math.max(0, 100 - Math.floor(time / 100));
    const totalPoints = basePoints + timeBonus;

    // Save score to database
    const scoreResult = await pool.query(
      `INSERT INTO game_scores 
       (user_id, score, time, stage, image_id, hints_used, points, date)
       VALUES ($1, $2, $3, $4, $5, $6, $7, CURRENT_DATE)
       RETURNING *`,
      [userId, score, time, stage, imageId, hintsUsed || 0, totalPoints]
    );

    // Update daily leaderboard
    await leaderboardService.updateLeaderboard(userId, totalPoints, time);

    // Update user total points
    await pool.query(
      `UPDATE users SET total_points = total_points + $1 
       WHERE id = $2`,
      [totalPoints, userId]
    );

    res.json({
      message: 'Score submitted successfully',
      score: scoreResult.rows[0],
      points: totalPoints
    });
  } catch (error) {
    console.error('Submit score error:', error);
    res.status(500).json({ error: 'Failed to submit score' });
  }
});

// Get user scores
router.get('/scores/:userId', verifyToken, async (req, res) => {
  try {
    const { userId } = req.params;
    const limit = req.query.limit || 10;
    const offset = req.query.offset || 0;

    const result = await pool.query(
      `SELECT * FROM game_scores 
       WHERE user_id = $1
       ORDER BY created_at DESC
       LIMIT $2 OFFSET $3`,
      [userId, limit, offset]
    );

    res.json(result.rows);
  } catch (error) {
    console.error('Get scores error:', error);
    res.status(500).json({ error: 'Failed to fetch scores' });
  }
});

// Get daily stats
router.get('/daily-stats', verifyToken, async (req, res) => {
  try {
    const userId = req.user.id;
    const today = new Date().toISOString().split('T')[0];

    const result = await pool.query(
      `SELECT * FROM daily_entries 
       WHERE user_id = $1 AND date = $2`,
      [userId, today]
    );

    res.json(result.rows[0] || null);
  } catch (error) {
    console.error('Get daily stats error:', error);
    res.status(500).json({ error: 'Failed to fetch daily stats' });
  }
});

module.exports = router;
