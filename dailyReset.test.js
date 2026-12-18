/**
 * Daily Reset Job Unit Tests
 */

require('../../setup');
const { executeDailyReset } = require('../../../jobs/dailyReset');
const { db, FieldValue } = require('../../../config/firebase');

describe('Daily Reset Job', () => {
  
  beforeEach(() => {
    jest.clearAllMocks();
  });

  describe('executeDailyReset', () => {
    
    it('باید top 3 را به winners منتقل کند', async () => {
      // Mock leaderboard با 5 کاربر
      const mockLeaderboard = [
        { id: 'user1', userId: 'u1', name: 'کاربر یک', totalPoints: 1000, bestTime: 50 },
        { id: 'user2', userId: 'u2', name: 'کاربر دو', totalPoints: 900, bestTime: 55 },
        { id: 'user3', userId: 'u3', name: 'کاربر سه', totalPoints: 800, bestTime: 60 },
        { id: 'user4', userId: 'u4', name: 'کاربر چهار', totalPoints: 700, bestTime: 65 },
        { id: 'user5', userId: 'u5', name: 'کاربر پنج', totalPoints: 600, bestTime: 70 }
      ];

      const mockAdd = jest.fn().mockResolvedValue({ id: 'mock-winner-id' });
      const mockDelete = jest.fn().mockResolvedValue({});
      
      db.collection = jest.fn((collectionName) => {
        if (collectionName === 'daily_leaderboard') {
          return {
            orderBy: jest.fn().mockReturnThis(),
            limit: jest.fn().mockReturnThis(),
            get: jest.fn().mockResolvedValue(global.mockFirestoreQuerySnapshot(mockLeaderboard))
          };
        }
        if (collectionName === 'winners') {
          return { add: mockAdd };
        }
        if (collectionName === 'leaderboard_history') {
          return { add: jest.fn().mockResolvedValue({}) };
        }
        if (collectionName === 'audit_log') {
          return { add: jest.fn().mockResolvedValue({}) };
        }
        return {
          doc: jest.fn(() => ({ delete: mockDelete }))
        };
      });

      await executeDailyReset();
      
      // باید 3 بار winner اضافه شود
      expect(mockAdd).toHaveBeenCalledTimes(3);
      
      // بررسی جوایز
      const firstWinner = mockAdd.mock.calls[0][0];
      expect(firstWinner.rank).toBe(1);
      expect(firstWinner.prizeAmount).toBe(3000000);
      expect(firstWinner.userId).toBe('u1');
      
      const secondWinner = mockAdd.mock.calls[1][0];
      expect(secondWinner.rank).toBe(2);
      expect(secondWinner.prizeAmount).toBe(2000000);
      
      const thirdWinner = mockAdd.mock.calls[2][0];
      expect(thirdWinner.rank).toBe(3);
      expect(thirdWinner.prizeAmount).toBe(1000000);
    });

    it('باید با leaderboard خالی کار کند', async () => {
      db.collection = jest.fn(() => ({
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        get: jest.fn().mockResolvedValue(global.mockFirestoreQuerySnapshot([]))
      }));

      // نباید crash کند
      await expect(executeDailyReset()).resolves.not.toThrow();
    });

    it('باید تمام entries را از daily_leaderboard پاک کند', async () => {
      const mockLeaderboard = Array(10).fill(null).map((_, i) => ({
        id: `user${i}`,
        userId: `u${i}`,
        totalPoints: 1000 - i * 10
      }));

      const mockDelete = jest.fn().mockResolvedValue({});
      
      db.collection = jest.fn((collectionName) => {
        if (collectionName === 'daily_leaderboard') {
          return {
            orderBy: jest.fn().mockReturnThis(),
            limit: jest.fn().mockReturnThis(),
            get: jest.fn().mockResolvedValue(global.mockFirestoreQuerySnapshot(mockLeaderboard)),
            doc: jest.fn(() => ({ delete: mockDelete }))
          };
        }
        return {
          add: jest.fn().mockResolvedValue({}),
          doc: jest.fn(() => ({ delete: mockDelete }))
        };
      });

      await executeDailyReset();
      
      // باید همه 10 entry حذف شوند
      expect(mockDelete).toHaveBeenCalledTimes(10);
    });
  });
});
