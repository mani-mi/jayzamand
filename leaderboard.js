const { collections } = require('../config/firebase');

/**
 * Leaderboard Service
 * Manages daily rankings and score calculations
 */

class LeaderboardService {
  /**
   * Update user's daily leaderboard entry
   * @param {string} userId - User ID
   * @param {number} points - Points earned this game
   * @param {number} time - Time taken in seconds
   */
  async updateLeaderboard(userId, points, time) {
    try {
      const today = new Date().toISOString().split('T')[0];

      // Get or create today's leaderboard entry for this user
      const leaderboardQuery = await collections.dailyLeaderboard
        .where('userId', '==', userId)
        .where('date', '==', today)
        .limit(1)
        .get();

      if (leaderboardQuery.empty) {
        // Create new entry
        await collections.dailyLeaderboard.add({
          userId,
          date: today,
          totalPoints: points,
          bestTime: time,
          gamesPlayed: 1,
          lastUpdated: new Date().toISOString()
        });
      } else {
        // Update existing entry
        const doc = leaderboardQuery.docs[0];
        const data = doc.data();

        await collections.dailyLeaderboard.doc(doc.id).update({
          totalPoints: data.totalPoints + points,
          bestTime: Math.min(data.bestTime, time), // Keep best (fastest) time
          gamesPlayed: data.gamesPlayed + 1,
          lastUpdated: new Date().toISOString()
        });
      }

      // Return updated rank
      return await this.getUserRank(userId, today);
    } catch (error) {
      console.error('Update leaderboard error:', error);
      throw error;
    }
  }

  /**
   * Get user's current rank for a date
   * @param {string} userId - User ID
   * @param {string} date - Date in YYYY-MM-DD format
   */
  async getUserRank(userId, date) {
    try {
      // Get user's entry
      const userQuery = await collections.dailyLeaderboard
        .where('userId', '==', userId)
        .where('date', '==', date)
        .limit(1)
        .get();

      if (userQuery.empty) {
        return null;
      }

      const userData = userQuery.docs[0].data();

      // Count how many users have better scores
      // Better = more points OR (same points + faster time)
      const betterScoresSnapshot = await collections.dailyLeaderboard
        .where('date', '==', date)
        .where('totalPoints', '>', userData.totalPoints)
        .get();

      let rank = betterScoresSnapshot.size + 1;

      // Check for users with same points but faster time
      const samePointsSnapshot = await collections.dailyLeaderboard
        .where('date', '==', date)
        .where('totalPoints', '==', userData.totalPoints)
        .where('bestTime', '<', userData.bestTime)
        .get();

      rank += samePointsSnapshot.size;

      return {
        rank,
        totalPoints: userData.totalPoints,
        bestTime: userData.bestTime,
        gamesPlayed: userData.gamesPlayed
      };
    } catch (error) {
      console.error('Get user rank error:', error);
      throw error;
    }
  }

  /**
   * Get top N users for a date
   * @param {string} date - Date in YYYY-MM-DD format
   * @param {number} limit - Number of users to return
   */
  async getTopUsers(date, limit = 100) {
    try {
      const leaderboardSnapshot = await collections.dailyLeaderboard
        .where('date', '==', date)
        .orderBy('totalPoints', 'desc')
        .orderBy('bestTime', 'asc')
        .limit(limit)
        .get();

      const topUsers = await Promise.all(leaderboardSnapshot.docs.map(async (doc, index) => {
        const data = doc.data();
        
        // Get user name
        const userDoc = await collections.users.doc(data.userId).get();
        const userName = userDoc.exists ? userDoc.data().name : 'Unknown';

        return {
          rank: index + 1,
          userId: data.userId,
          name: userName,
          totalPoints: data.totalPoints,
          bestTime: data.bestTime,
          gamesPlayed: data.gamesPlayed
        };
      }));

      return topUsers;
    } catch (error) {
      console.error('Get top users error:', error);
      throw error;
    }
  }

  /**
   * Get leaderboard around a specific user
   * @param {string} userId - User ID
   * @param {string} date - Date in YYYY-MM-DD format
   * @param {number} range - Number of users above/below (default 5)
   */
  async getLeaderboardAroundUser(userId, date, range = 5) {
    try {
      const userRank = await this.getUserRank(userId, date);
      
      if (!userRank) {
        return { user: null, above: [], below: [] };
      }

      // Get all users for this date and sort
      const allUsersSnapshot = await collections.dailyLeaderboard
        .where('date', '==', date)
        .orderBy('totalPoints', 'desc')
        .orderBy('bestTime', 'asc')
        .get();

      const allUsers = await Promise.all(allUsersSnapshot.docs.map(async (doc, index) => {
        const data = doc.data();
        const userDoc = await collections.users.doc(data.userId).get();
        const userName = userDoc.exists ? userDoc.data().name : 'Unknown';

        return {
          rank: index + 1,
          userId: data.userId,
          name: userName,
          totalPoints: data.totalPoints,
          bestTime: data.bestTime,
          gamesPlayed: data.gamesPlayed
        };
      }));

      // Find user index
      const userIndex = allUsers.findIndex(u => u.userId === userId);
      
      if (userIndex === -1) {
        return { user: null, above: [], below: [] };
      }

      // Get range above and below
      const startIndex = Math.max(0, userIndex - range);
      const endIndex = Math.min(allUsers.length, userIndex + range + 1);

      return {
        user: allUsers[userIndex],
        above: allUsers.slice(startIndex, userIndex),
        below: allUsers.slice(userIndex + 1, endIndex)
      };
    } catch (error) {
      console.error('Get leaderboard around user error:', error);
      throw error;
    }
  }

  /**
   * Calculate points based on correct answers and time
   * @param {number} correctAnswers - Number of correct answers
   * @param {number} time - Time taken in seconds
   */
  calculatePoints(correctAnswers, time) {
    // Base points: 100 per correct answer
    let points = correctAnswers * 100;

    // Time bonus: faster = more points
    // Max bonus: 50 points per question (if answered in 1 second)
    // Min bonus: 0 points (if answered in 10 seconds or more)
    const timeBonus = correctAnswers * Math.max(0, 50 * (1 - time / (correctAnswers * 10)));
    
    points += Math.round(timeBonus);

    return points;
  }

  /**
   * Get statistics for a date
   * @param {string} date - Date in YYYY-MM-DD format
   */
  async getDateStatistics(date) {
    try {
      const leaderboardSnapshot = await collections.dailyLeaderboard
        .where('date', '==', date)
        .get();

      if (leaderboardSnapshot.empty) {
        return {
          totalPlayers: 0,
          totalGames: 0,
          avgPoints: 0,
          avgTime: 0,
          topScore: 0
        };
      }

      let totalGames = 0;
      let totalPoints = 0;
      let totalTime = 0;
      let topScore = 0;

      leaderboardSnapshot.forEach(doc => {
        const data = doc.data();
        totalGames += data.gamesPlayed;
        totalPoints += data.totalPoints;
        totalTime += data.bestTime;
        topScore = Math.max(topScore, data.totalPoints);
      });

      const totalPlayers = leaderboardSnapshot.size;

      return {
        totalPlayers,
        totalGames,
        avgPoints: Math.round(totalPoints / totalPlayers),
        avgTime: Math.round(totalTime / totalPlayers),
        topScore
      };
    } catch (error) {
      console.error('Get date statistics error:', error);
      throw error;
    }
  }
}

module.exports = new LeaderboardService();
