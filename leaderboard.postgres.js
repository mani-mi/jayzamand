const pool = require('../config/database');
const redis = require('../config/redis');

class LeaderboardService {
  /**
   * Update leaderboard for user (daily)
   */
  async updateLeaderboard(userId, points, time) {
    try {
      const today = new Date().toISOString().split('T')[0];

      // Check if entry exists for today
      const existing = await pool.query(
        `SELECT id FROM daily_entries 
         WHERE user_id = $1 AND date = $2`,
        [userId, today]
      );

      if (existing.rows.length > 0) {
        // Update existing entry
        await pool.query(
          `UPDATE daily_entries 
           SET total_points = total_points + $1,
               total_time = total_time + $2,
               games_played = games_played + 1
           WHERE user_id = $3 AND date = $4`,
          [points, time, userId, today]
        );
      } else {
        // Create new entry
        await pool.query(
          `INSERT INTO daily_entries (user_id, date, total_points, total_time, games_played)
           VALUES ($1, $2, $3, $4, 1)`,
          [userId, today, points, time]
        );
      }

      // Invalidate cache
      await redis.del(`leaderboard:${today}`);
    } catch (error) {
      console.error('Update leaderboard error:', error);
      throw error;
    }
  }

  /**
   * Get daily leaderboard (top 100)
   */
  async getDailyLeaderboard(date = null) {
    try {
      date = date || new Date().toISOString().split('T')[0];

      // Try cache first
      const cached = await redis.get(`leaderboard:${date}`);
      if (cached) {
        return JSON.parse(cached);
      }

      // Get from database
      const result = await pool.query(
        `SELECT 
           u.id, u.phone_number, u.name, 
           de.total_points, de.total_time, de.games_played,
           ROW_NUMBER() OVER (ORDER BY de.total_points DESC, de.total_time ASC) as rank
         FROM daily_entries de
         JOIN users u ON u.id = de.user_id
         WHERE de.date = $1
         ORDER BY de.total_points DESC, de.total_time ASC
         LIMIT 100`,
        [date]
      );

      const leaderboard = result.rows.map(row => ({
        rank: row.rank,
        userId: row.id,
        name: row.name,
        points: row.total_points,
        time: row.total_time,
        gamesPlayed: row.games_played
      }));

      // Cache for 1 hour
      await redis.setEx(`leaderboard:${date}`, 3600, JSON.stringify(leaderboard));

      return leaderboard;
    } catch (error) {
      console.error('Get leaderboard error:', error);
      throw error;
    }
  }

  /**
   * Get user rank for today
   */
  async getUserRank(userId, date = null) {
    try {
      date = date || new Date().toISOString().split('T')[0];

      const result = await pool.query(
        `SELECT rank FROM (
           SELECT user_id,
                  ROW_NUMBER() OVER (ORDER BY total_points DESC, total_time ASC) as rank
           FROM daily_entries
           WHERE date = $1
         ) ranked
         WHERE user_id = $2`,
        [date, userId]
      );

      return result.rows[0]?.rank || null;
    } catch (error) {
      console.error('Get user rank error:', error);
      throw error;
    }
  }

  /**
   * Reset leaderboard (daily at 00:00)
   */
  async resetDailyLeaderboard() {
    try {
      const yesterday = new Date();
      yesterday.setDate(yesterday.getDate() - 1);
      const yesterdayStr = yesterday.toISOString().split('T')[0];

      // Get yesterday's winners
      const winners = await pool.query(
        `SELECT user_id, total_points, rank FROM (
           SELECT user_id, total_points,
                  ROW_NUMBER() OVER (ORDER BY total_points DESC, total_time ASC) as rank
           FROM daily_entries
           WHERE date = $1
         ) ranked
         WHERE rank <= 3
         ORDER BY rank ASC`,
        [yesterdayStr]
      );

      // Create prize claims for winners
      const prizes = [
        process.env.PRIZE_1ST_TOMAN || 3000000,
        process.env.PRIZE_2ND_TOMAN || 2000000,
        process.env.PRIZE_3RD_TOMAN || 1000000
      ];

      for (let i = 0; i < winners.rows.length; i++) {
        const winner = winners.rows[i];
        const prize = prizes[i] || 0;

        if (prize > 0) {
          await pool.query(
            `INSERT INTO prize_claims (user_id, prize_amount, rank, date)
             VALUES ($1, $2, $3, $4)`,
            [winner.user_id, prize, winner.rank, yesterdayStr]
          );

          // Add to user balance
          await pool.query(
            'UPDATE users SET balance = balance + $1 WHERE id = $2',
            [prize, winner.user_id]
          );
        }
      }

      console.log(`✅ Daily leaderboard reset. Winners: ${winners.rows.length}`);
      return winners.rows;
    } catch (error) {
      console.error('Reset leaderboard error:', error);
      throw error;
    }
  }

  /**
   * Get all-time top users
   */
  async getTopUsers(limit = 10) {
    try {
      const result = await pool.query(
        `SELECT id, name, total_points, rank
         FROM users
         WHERE total_points > 0
         ORDER BY total_points DESC
         LIMIT $1`,
        [limit]
      );

      return result.rows;
    } catch (error) {
      console.error('Get top users error:', error);
      throw error;
    }
  }
}

module.exports = new LeaderboardService();
