/**
 * Leaderboard Service Unit Tests
 * 
 * تست‌های واحد برای سرویس leaderboard
 * 
 * اجرا:
 *   npm test tests/unit/services/leaderboard.test.js
 */

// Setup
require('../../setup');

const leaderboardService = require('../../../services/leaderboard');
const { db } = require('../../../config/firebase');

// Mock helper
const mockQuerySnapshot = (docs) => ({
  empty: docs.length === 0,
  size: docs.length,
  docs: docs.map(doc => ({
    exists: true,
    data: () => doc,
    id: doc.userId || 'test-id'
  })),
  forEach: (callback) => {
    docs.forEach(doc => callback({
      exists: true,
      data: () => doc,
      id: doc.userId || 'test-id'
    }));
  }
});

describe('Leaderboard Service', () => {
  
  beforeEach(() => {
    jest.clearAllMocks();
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  describe('calculatePoints', () => {
    it('باید امتیاز پایه را برای 8 از 10 محاسبه کند', () => {
      const points = leaderboardService.calculatePoints(8, 10, 100);
      
      // Base: 8 * 100 = 800
      expect(points).toBeGreaterThanOrEqual(800);
      expect(points).toBeLessThan(900);
    });

    it('باید بونوس سرعت برای زمان کم اضافه کند', () => {
      const pointsFast = leaderboardService.calculatePoints(8, 10, 40); // سریع
      const pointsSlow = leaderboardService.calculatePoints(8, 10, 100); // کند
      
      expect(pointsFast).toBeGreaterThan(pointsSlow);
    });

    it('باید برای 0 صحیح، 0 امتیاز برگرداند', () => {
      const points = leaderboardService.calculatePoints(0, 10, 50);
      
      expect(points).toBe(0);
    });

    it('باید برای 10 از 10 بیشترین امتیاز را بدهد', () => {
      const pointsPerfectFast = leaderboardService.calculatePoints(10, 10, 50);
      const pointsPerfectSlow = leaderboardService.calculatePoints(10, 10, 100);
      const pointsPartial = leaderboardService.calculatePoints(8, 10, 50);
      
      expect(pointsPerfectFast).toBeGreaterThan(pointsPerfectSlow);
      expect(pointsPerfectFast).toBeGreaterThan(pointsPartial);
    });

    it('باید زمان منفی یا صفر را handle کند', () => {
      const points1 = leaderboardService.calculatePoints(8, 10, 0);
      const points2 = leaderboardService.calculatePoints(8, 10, -10);
      
      // نباید NaN یا Infinity باشد
      expect(points1).toBeGreaterThanOrEqual(0);
      expect(points2).toBeGreaterThanOrEqual(0);
      expect(Number.isFinite(points1)).toBe(true);
      expect(Number.isFinite(points2)).toBe(true);
    });
  });

  describe('anonymizeName', () => {
    it('باید نام را به فرمت "نام ن." تبدیل کند', () => {
      const result = leaderboardService.anonymizeName('علی رضایی');
      
      expect(result).toBe('علی ر.');
    });

    it('باید نام تک‌کلمه‌ای را مدیریت کند', () => {
      const result = leaderboardService.anonymizeName('علی');
      
      expect(result).toBe('علی');
    });

    it('باید نام خالی را مدیریت کند', () => {
      const result = leaderboardService.anonymizeName('');
      
      expect(result).toBe('');
    });

    it('باید نام با چند فاصله را handle کند', () => {
      const result = leaderboardService.anonymizeName('محمد   رضا   حسینی');
      
      expect(result).toBe('محمد ح.');
    });

    it('باید null یا undefined را handle کند', () => {
      const result1 = leaderboardService.anonymizeName(null);
      const result2 = leaderboardService.anonymizeName(undefined);
      
      expect(result1).toBe('');
      expect(result2).toBe('');
    });
  });

  describe('getLeaderboard', () => {
    it('باید لیست leaderboard با رتبه‌ها را برگرداند', async () => {
      const mockData = [
        { userId: 'user1', name: 'علی رضایی', totalPoints: 1000, bestTime: 30, gamesPlayed: 5 },
        { userId: 'user2', name: 'سارا محمدی', totalPoints: 900, bestTime: 35, gamesPlayed: 4 },
        { userId: 'user3', name: 'رضا کریمی', totalPoints: 800, bestTime: 40, gamesPlayed: 3 }
      ];

      // Mock Firestore query
      const mockGet = jest.fn().mockResolvedValue(mockQuerySnapshot(mockData));
      const mockLimit = jest.fn().mockReturnValue({ get: mockGet });
      const mockOrderBy = jest.fn().mockReturnValue({ limit: mockLimit });
      
      db.collection = jest.fn().mockReturnValue({
        where: jest.fn().mockReturnValue({
          orderBy: mockOrderBy
        })
      });

      const result = await leaderboardService.getLeaderboard('2024-12-03', 10);
      
      expect(result).toHaveLength(3);
      expect(result[0].rank).toBe(1);
      expect(result[0].userId).toBe('user1');
      expect(result[0].anonymizedName).toBe('علی ر.');
      expect(result[1].rank).toBe(2);
      expect(result[2].rank).toBe(3);
    });

    it('باید لیست خالی را مدیریت کند', async () => {
      const mockGet = jest.fn().mockResolvedValue(mockQuerySnapshot([]));
      const mockLimit = jest.fn().mockReturnValue({ get: mockGet });
      const mockOrderBy = jest.fn().mockReturnValue({ limit: mockLimit });
      
      db.collection = jest.fn().mockReturnValue({
        where: jest.fn().mockReturnValue({
          orderBy: mockOrderBy
        })
      });

      const result = await leaderboardService.getLeaderboard('2024-12-03', 10);
      
      expect(result).toHaveLength(0);
    });

    it('باید limit را اعمال کند', async () => {
      const mockData = Array(50).fill(null).map((_, i) => ({
        userId: `user${i}`,
        name: `کاربر ${i}`,
        totalPoints: 1000 - i * 10,
        bestTime: 30 + i,
        gamesPlayed: 5
      }));

      const mockGet = jest.fn().mockResolvedValue(mockQuerySnapshot(mockData));
      const mockLimit = jest.fn().mockReturnValue({ get: mockGet });
      const mockOrderBy = jest.fn().mockReturnValue({ limit: mockLimit });
      
      db.collection = jest.fn().mockReturnValue({
        where: jest.fn().mockReturnValue({
          orderBy: mockOrderBy
        })
      });

      await leaderboardService.getLeaderboard('2024-12-03', 20);
      
      // بررسی که limit فراخوانی شده
      expect(mockLimit).toHaveBeenCalledWith(20);
    });
  });

  describe('calculateRank', () => {
    it('باید رتبه را بر اساس totalPoints محاسبه کند', async () => {
      const mockData = [
        { userId: 'user1', totalPoints: 1000, bestTime: 30 },
        { userId: 'user2', totalPoints: 900, bestTime: 25 },
        { userId: 'user3', totalPoints: 800, bestTime: 20 }
      ];

      const mockGet = jest.fn().mockResolvedValue(mockQuerySnapshot(mockData));
      const mockLimit = jest.fn().mockReturnValue({ get: mockGet });
      const mockOrderBy = jest.fn().mockReturnValue({ limit: mockLimit });
      
      db.collection = jest.fn().mockReturnValue({
        where: jest.fn().mockReturnValue({
          orderBy: mockOrderBy
        })
      });

      const rank = await leaderboardService.calculateRank('user2', '2024-12-03');
      
      expect(rank).toBe(2);
    });

    it('باید رتبه را بر اساس bestTime در صورت برابری امتیاز محاسبه کند', async () => {
      const mockData = [
        { userId: 'user1', totalPoints: 1000, bestTime: 30 },
        { userId: 'user2', totalPoints: 1000, bestTime: 25 }, // زمان بهتر
        { userId: 'user3', totalPoints: 1000, bestTime: 35 }
      ];

      const mockGet = jest.fn().mockResolvedValue(mockQuerySnapshot(mockData));
      const mockLimit = jest.fn().mockReturnValue({ get: mockGet });
      const mockOrderBy = jest.fn().mockReturnValue({ limit: mockLimit });
      
      db.collection = jest.fn().mockReturnValue({
        where: jest.fn().mockReturnValue({
          orderBy: mockOrderBy
        })
      });

      const rank = await leaderboardService.calculateRank('user2', '2024-12-03');
      
      // user2 باید رتبه 1 باشد چون زمان بهتر دارد
      expect(rank).toBe(1);
    });

    it('باید null برگرداند اگر کاربر در leaderboard نباشد', async () => {
      const mockData = [
        { userId: 'user1', totalPoints: 1000, bestTime: 30 },
        { userId: 'user2', totalPoints: 900, bestTime: 35 }
      ];

      const mockGet = jest.fn().mockResolvedValue(mockQuerySnapshot(mockData));
      const mockLimit = jest.fn().mockReturnValue({ get: mockGet });
      const mockOrderBy = jest.fn().mockReturnValue({ limit: mockLimit });
      
      db.collection = jest.fn().mockReturnValue({
        where: jest.fn().mockReturnValue({
          orderBy: mockOrderBy
        })
      });

      const rank = await leaderboardService.calculateRank('user999', '2024-12-03');
      
      expect(rank).toBeNull();
    });
  });

  describe('getContextWindow', () => {
    it('باید کاربران بالا و پایین را برگرداند', async () => {
      const mockData = Array(10).fill(null).map((_, i) => ({
        userId: `user${i}`,
        name: `کاربر ${i}`,
        totalPoints: 1000 - i * 100,
        bestTime: 30 + i,
        gamesPlayed: 5
      }));

      const mockGet = jest.fn().mockResolvedValue(mockQuerySnapshot(mockData));
      const mockLimit = jest.fn().mockReturnValue({ get: mockGet });
      const mockOrderBy = jest.fn().mockReturnValue({ limit: mockLimit });
      
      db.collection = jest.fn().mockReturnValue({
        where: jest.fn().mockReturnValue({
          orderBy: mockOrderBy
        })
      });

      const result = await leaderboardService.getContextWindow('user5', '2024-12-03', 2);
      
      expect(result.above).toHaveLength(2); // user3, user4
      expect(result.below).toHaveLength(2); // user6, user7
      expect(result.above[0].userId).toBe('user3');
      expect(result.below[0].userId).toBe('user6');
    });

    it('باید در صورت نبودن کاربر null برگرداند', async () => {
      const mockGet = jest.fn().mockResolvedValue(mockQuerySnapshot([]));
      const mockLimit = jest.fn().mockReturnValue({ get: mockGet });
      const mockOrderBy = jest.fn().mockReturnValue({ limit: mockLimit });
      
      db.collection = jest.fn().mockReturnValue({
        where: jest.fn().mockReturnValue({
          orderBy: mockOrderBy
        })
      });

      const result = await leaderboardService.getContextWindow('user999', '2024-12-03', 2);
      
      expect(result).toBeNull();
    });
  });

  describe('getUserStats', () => {
    it('باید آمار کامل کاربر را برگرداند', async () => {
      const mockScores = [
        { correctAnswers: 8, totalQuestions: 10, points: 850, time: 45 },
        { correctAnswers: 9, totalQuestions: 10, points: 920, time: 50 },
        { correctAnswers: 7, totalQuestions: 10, points: 780, time: 55 }
      ];

      const mockGet = jest.fn().mockResolvedValue(mockQuerySnapshot(mockScores));
      const mockOrderBy = jest.fn().mockReturnValue({ get: mockGet });
      const mockWhere = jest.fn().mockReturnValue({ orderBy: mockOrderBy });
      
      db.collection = jest.fn().mockReturnValue({
        where: mockWhere
      });

      const stats = await leaderboardService.getUserStats('user123');
      
      expect(stats.gamesPlayed).toBe(3);
      expect(stats.totalPoints).toBe(2550); // 850 + 920 + 780
      expect(stats.averageAccuracy).toBeCloseTo(80, 0); // (8+9+7)/30 * 100
      expect(stats.bestTime).toBe(45);
      expect(stats.averageTime).toBeCloseTo(50, 0);
    });

    it('باید آمار خالی برگرداند برای کاربر بدون بازی', async () => {
      const mockGet = jest.fn().mockResolvedValue(mockQuerySnapshot([]));
      const mockOrderBy = jest.fn().mockReturnValue({ get: mockGet });
      const mockWhere = jest.fn().mockReturnValue({ orderBy: mockOrderBy });
      
      db.collection = jest.fn().mockReturnValue({
        where: mockWhere
      });

      const stats = await leaderboardService.getUserStats('user123');
      
      expect(stats.gamesPlayed).toBe(0);
      expect(stats.totalPoints).toBe(0);
      expect(stats.averageAccuracy).toBe(0);
      expect(stats.bestTime).toBe(0);
    });
  });

});
