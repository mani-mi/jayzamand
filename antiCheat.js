const { collections } = require('../config/firebase');

/**
 * Anti-Cheat Service
 * Detects suspicious behavior and validates game submissions
 */

class AntiCheatService {
  constructor() {
    // Configuration
    this.config = {
      minTimePerImage: 0.5, // Minimum 0.5 seconds per image (too fast = suspicious)
      maxTimePerImage: 12, // Maximum 12 seconds per image (over 10s timeout + buffer)
      maxGamesPerDay: 500, // Maximum games a user can play in one day
      maxGamesPerHour: 100, // Maximum games per hour
      minTimeBetweenGames: 1, // Minimum 1 second between game submissions
      suspiciousAccuracyThreshold: 0.95, // 95%+ accuracy is suspicious if consistent
      ipReuseThreshold: 10 // Max users from same IP in one day
    };
  }

  /**
   * Validate a game submission
   * @param {Object} gameData - Game submission data
   * @returns {Object} - { valid: boolean, reason?: string, severity?: string }
   */
  async validateSubmission(gameData) {
    const { userId, correctAnswers, totalQuestions, time, imageIds, ip, deviceId } = gameData;

    // 1. Check time validity
    const timeCheck = this.validateTime(time, totalQuestions);
    if (!timeCheck.valid) {
      await this.logSuspiciousActivity(userId, 'invalid_time', timeCheck.reason, 'high');
      return timeCheck;
    }

    // 2. Check daily game limit
    const dailyLimitCheck = await this.checkDailyLimit(userId);
    if (!dailyLimitCheck.valid) {
      await this.logSuspiciousActivity(userId, 'daily_limit_exceeded', dailyLimitCheck.reason, 'medium');
      return dailyLimitCheck;
    }

    // 3. Check hourly game limit
    const hourlyLimitCheck = await this.checkHourlyLimit(userId);
    if (!hourlyLimitCheck.valid) {
      await this.logSuspiciousActivity(userId, 'hourly_limit_exceeded', hourlyLimitCheck.reason, 'medium');
      return hourlyLimitCheck;
    }

    // 4. Check rapid submission
    const rapidCheck = await this.checkRapidSubmission(userId);
    if (!rapidCheck.valid) {
      await this.logSuspiciousActivity(userId, 'rapid_submission', rapidCheck.reason, 'low');
      return rapidCheck;
    }

    // 5. Check accuracy pattern
    const accuracyCheck = await this.checkAccuracyPattern(userId, correctAnswers, totalQuestions);
    if (!accuracyCheck.valid) {
      await this.logSuspiciousActivity(userId, 'suspicious_accuracy', accuracyCheck.reason, 'medium');
    }

    // 6. Check IP reuse
    if (ip) {
      const ipCheck = await this.checkIPReuse(ip, userId);
      if (!ipCheck.valid) {
        await this.logSuspiciousActivity(userId, 'ip_reuse', ipCheck.reason, 'low');
      }
    }

    // 7. Check for impossible answer patterns
    if (imageIds && imageIds.length > 0) {
      const patternCheck = await this.checkAnswerPattern(userId, imageIds, correctAnswers);
      if (!patternCheck.valid) {
        await this.logSuspiciousActivity(userId, 'suspicious_pattern', patternCheck.reason, 'high');
        return patternCheck;
      }
    }

    return { valid: true };
  }

  /**
   * Validate game time
   */
  validateTime(time, totalQuestions) {
    const minTime = totalQuestions * this.config.minTimePerImage;
    const maxTime = totalQuestions * this.config.maxTimePerImage;

    if (time < minTime) {
      return {
        valid: false,
        reason: `Game completed too quickly (${time}s for ${totalQuestions} questions)`,
        severity: 'high'
      };
    }

    if (time > maxTime) {
      return {
        valid: false,
        reason: `Game took too long (${time}s for ${totalQuestions} questions)`,
        severity: 'low'
      };
    }

    return { valid: true };
  }

  /**
   * Check daily game limit
   */
  async checkDailyLimit(userId) {
    try {
      const today = new Date().toISOString().split('T')[0];

      const todayScoresSnapshot = await collections.scores
        .where('userId', '==', userId)
        .where('date', '==', today)
        .get();

      if (todayScoresSnapshot.size >= this.config.maxGamesPerDay) {
        return {
          valid: false,
          reason: `Exceeded daily game limit (${todayScoresSnapshot.size}/${this.config.maxGamesPerDay})`,
          severity: 'medium'
        };
      }

      return { valid: true };
    } catch (error) {
      console.error('Check daily limit error:', error);
      return { valid: true }; // Don't block on error
    }
  }

  /**
   * Check hourly game limit
   */
  async checkHourlyLimit(userId) {
    try {
      const oneHourAgo = new Date();
      oneHourAgo.setHours(oneHourAgo.getHours() - 1);

      const recentScoresSnapshot = await collections.scores
        .where('userId', '==', userId)
        .where('submittedAt', '>=', oneHourAgo.toISOString())
        .get();

      if (recentScoresSnapshot.size >= this.config.maxGamesPerHour) {
        return {
          valid: false,
          reason: `Exceeded hourly game limit (${recentScoresSnapshot.size}/${this.config.maxGamesPerHour})`,
          severity: 'medium'
        };
      }

      return { valid: true };
    } catch (error) {
      console.error('Check hourly limit error:', error);
      return { valid: true };
    }
  }

  /**
   * Check for rapid submission (games submitted too quickly)
   */
  async checkRapidSubmission(userId) {
    try {
      const minTimestamp = new Date();
      minTimestamp.setSeconds(minTimestamp.getSeconds() - this.config.minTimeBetweenGames);

      const recentScoresSnapshot = await collections.scores
        .where('userId', '==', userId)
        .where('submittedAt', '>=', minTimestamp.toISOString())
        .limit(1)
        .get();

      if (!recentScoresSnapshot.empty) {
        return {
          valid: false,
          reason: 'Games submitted too rapidly',
          severity: 'low'
        };
      }

      return { valid: true };
    } catch (error) {
      console.error('Check rapid submission error:', error);
      return { valid: true };
    }
  }

  /**
   * Check accuracy pattern (consistently high accuracy is suspicious)
   */
  async checkAccuracyPattern(userId, correctAnswers, totalQuestions) {
    try {
      const accuracy = correctAnswers / totalQuestions;

      // Get user's last 10 games
      const recentScoresSnapshot = await collections.scores
        .where('userId', '==', userId)
        .orderBy('submittedAt', 'desc')
        .limit(10)
        .get();

      if (recentScoresSnapshot.size < 5) {
        return { valid: true }; // Not enough data
      }

      let highAccuracyCount = 0;
      recentScoresSnapshot.forEach(doc => {
        const data = doc.data();
        const gameAccuracy = data.correctAnswers / data.totalQuestions;
        if (gameAccuracy >= this.config.suspiciousAccuracyThreshold) {
          highAccuracyCount++;
        }
      });

      // If 80%+ of recent games have 95%+ accuracy, flag as suspicious
      if (highAccuracyCount / recentScoresSnapshot.size >= 0.8) {
        return {
          valid: false,
          reason: `Suspiciously consistent high accuracy (${highAccuracyCount}/${recentScoresSnapshot.size} games above 95%)`,
          severity: 'medium'
        };
      }

      return { valid: true };
    } catch (error) {
      console.error('Check accuracy pattern error:', error);
      return { valid: true };
    }
  }

  /**
   * Check IP address reuse
   */
  async checkIPReuse(ip, userId) {
    try {
      const today = new Date().toISOString().split('T')[0];

      // Get all scores from this IP today
      const ipScoresSnapshot = await collections.scores
        .where('ip', '==', ip)
        .where('date', '==', today)
        .get();

      // Count unique users
      const uniqueUsers = new Set();
      ipScoresSnapshot.forEach(doc => {
        uniqueUsers.add(doc.data().userId);
      });

      if (uniqueUsers.size > this.config.ipReuseThreshold) {
        return {
          valid: false,
          reason: `IP address used by ${uniqueUsers.size} different users today`,
          severity: 'low'
        };
      }

      return { valid: true };
    } catch (error) {
      console.error('Check IP reuse error:', error);
      return { valid: true };
    }
  }

  /**
   * Check answer patterns (e.g., always getting same images correct)
   */
  async checkAnswerPattern(userId, imageIds, correctAnswers) {
    try {
      // Get user's history with these specific images
      const imageHistory = {};

      for (const imageId of imageIds) {
        const historySnapshot = await collections.scores
          .where('userId', '==', userId)
          .where('imageIds', 'array-contains', imageId)
          .limit(5)
          .get();

        if (!historySnapshot.empty) {
          imageHistory[imageId] = historySnapshot.size;
        }
      }

      // If user has seen these exact images many times before, it's suspicious
      const seenBefore = Object.keys(imageHistory).length;
      if (seenBefore > imageIds.length * 0.8 && correctAnswers === imageIds.length) {
        return {
          valid: false,
          reason: 'Suspicious answer pattern detected',
          severity: 'high'
        };
      }

      return { valid: true };
    } catch (error) {
      console.error('Check answer pattern error:', error);
      return { valid: true };
    }
  }

  /**
   * Log suspicious activity
   */
  async logSuspiciousActivity(userId, type, reason, severity) {
    try {
      await collections.audit.add({
        type: 'anti_cheat',
        userId,
        cheatType: type,
        reason,
        severity,
        timestamp: new Date().toISOString()
      });
    } catch (error) {
      console.error('Log suspicious activity error:', error);
    }
  }

  /**
   * Get user's cheat score (0-100, higher = more suspicious)
   */
  async getUserCheatScore(userId) {
    try {
      const thirtyDaysAgo = new Date();
      thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

      const suspiciousActivitiesSnapshot = await collections.audit
        .where('type', '==', 'anti_cheat')
        .where('userId', '==', userId)
        .where('timestamp', '>=', thirtyDaysAgo.toISOString())
        .get();

      let score = 0;

      suspiciousActivitiesSnapshot.forEach(doc => {
        const data = doc.data();
        switch (data.severity) {
          case 'high':
            score += 30;
            break;
          case 'medium':
            score += 15;
            break;
          case 'low':
            score += 5;
            break;
        }
      });

      return Math.min(100, score);
    } catch (error) {
      console.error('Get user cheat score error:', error);
      return 0;
    }
  }

  /**
   * Check if user is banned
   */
  async isUserBanned(userId) {
    try {
      const userDoc = await collections.users.doc(userId).get();
      
      if (!userDoc.exists) {
        return false;
      }

      return userDoc.data().banned === true;
    } catch (error) {
      console.error('Check if user banned error:', error);
      return false;
    }
  }
}

module.exports = new AntiCheatService();
