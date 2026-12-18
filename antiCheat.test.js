/**
 * Anti-Cheat Service Unit Tests
 * تست‌های واحد برای سرویس anti-cheat
 */

require('../../setup');
const antiCheatService = require('../../../services/antiCheat');
const { db } = require('../../../config/firebase');

describe('Anti-Cheat Service', () => {
  
  beforeEach(() => {
    jest.clearAllMocks();
  });

  describe('validateGameSubmission', () => {
    
    const validSubmission = {
      userId: 'user123',
      correctAnswers: 8,
      totalQuestions: 10,
      time: 60,
      answers: Array(10).fill({ time: 6 })
    };

    it('باید submission معتبر را قبول کند', async () => {
      // Mock Firestore queries
      const mockScoresToday = [];
      const mockScoresHour = [];
      const mockScoresAll = Array(50).fill({ correctAnswers: 7, totalQuestions: 10 });
      
      db.collection = jest.fn(() => ({
        where: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        get: jest.fn()
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot(mockScoresToday))
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot(mockScoresHour))
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot(mockScoresAll))
      }));

      const result = await antiCheatService.validateGameSubmission(validSubmission);
      
      expect(result.isValid).toBe(true);
      expect(result.cheatScore).toBeLessThan(50);
      expect(result.flags).toEqual([]);
    });

    it('باید زمان خیلی کوتاه را flag کند', async () => {
      const tooFast = { ...validSubmission, time: 15, answers: Array(10).fill({ time: 1.5 }) };
      
      db.collection = jest.fn(() => ({
        where: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        get: jest.fn().mockResolvedValue(global.mockFirestoreQuerySnapshot([]))
      }));

      const result = await antiCheatService.validateGameSubmission(tooFast);
      
      expect(result.isValid).toBe(false);
      expect(result.flags).toContain('UNREALISTIC_TIME');
      expect(result.cheatScore).toBeGreaterThan(60);
    });

    it('باید زمان خیلی طولانی را flag کند', async () => {
      const tooSlow = { ...validSubmission, time: 150, answers: Array(10).fill({ time: 15 }) };
      
      db.collection = jest.fn(() => ({
        where: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        get: jest.fn().mockResolvedValue(global.mockFirestoreQuerySnapshot([]))
      }));

      const result = await antiCheatService.validateGameSubmission(tooSlow);
      
      expect(result.flags).toContain('TIME_TOO_LONG');
      expect(result.cheatScore).toBeGreaterThan(0);
    });

    it('باید تعداد زیاد بازی روزانه را flag کند', async () => {
      const mockManyGames = Array(600).fill({ correctAnswers: 7, totalQuestions: 10 });
      
      db.collection = jest.fn(() => ({
        where: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        get: jest.fn()
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot(mockManyGames)) // today
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot([])) // hour
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot(mockManyGames)) // all
      }));

      const result = await antiCheatService.validateGameSubmission(validSubmission);
      
      expect(result.flags).toContain('TOO_MANY_GAMES_TODAY');
      expect(result.cheatScore).toBeGreaterThan(50);
    });

    it('باید دقت خیلی بالا را flag کند', async () => {
      const perfectGames = Array(20).fill({ correctAnswers: 10, totalQuestions: 10 });
      
      db.collection = jest.fn(() => ({
        where: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        get: jest.fn()
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot([])) // today
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot([])) // hour
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot(perfectGames)) // all
      }));

      const perfectSubmission = { ...validSubmission, correctAnswers: 10 };
      const result = await antiCheatService.validateGameSubmission(perfectSubmission);
      
      expect(result.flags).toContain('SUSPICIOUSLY_HIGH_ACCURACY');
    });

    it('باید submission سریع متوالی را flag کند', async () => {
      const recentGames = [
        { timestamp: { toDate: () => new Date(Date.now() - 1000) } }, // 1 ثانیه پیش
        { timestamp: { toDate: () => new Date(Date.now() - 2000) } }  // 2 ثانیه پیش
      ];
      
      db.collection = jest.fn(() => ({
        where: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        get: jest.fn()
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot(recentGames))
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot([]))
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot([]))
      }));

      const result = await antiCheatService.validateGameSubmission(validSubmission);
      
      expect(result.flags).toContain('RAPID_SUBMISSION');
    });

    it('باید pattern تکراری پاسخ‌ها را flag کند', async () => {
      // همه پاسخ‌ها یکسان
      const repeatingPattern = {
        ...validSubmission,
        answers: Array(10).fill({ selectedOption: 1, time: 6 })
      };
      
      db.collection = jest.fn(() => ({
        where: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        get: jest.fn().mockResolvedValue(global.mockFirestoreQuerySnapshot([]))
      }));

      const result = await antiCheatService.validateGameSubmission(repeatingPattern);
      
      expect(result.flags).toContain('PATTERN_DETECTED');
    });

    it('باید IP reuse را بررسی کند', async () => {
      const manyUsersOnIP = Array(15).fill({ userId: 'different-user' });
      
      const mockGet = jest.fn()
        .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot([])) // today games
        .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot([])) // hour games
        .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot([])) // all games
        .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot(manyUsersOnIP)); // IP users
      
      db.collection = jest.fn(() => ({
        where: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        get: mockGet
      }));

      const result = await antiCheatService.validateGameSubmission({
        ...validSubmission,
        ipAddress: '1.2.3.4'
      });
      
      expect(result.flags).toContain('IP_REUSE');
    });

    it('باید cheat score را درست محاسبه کند', async () => {
      // Multiple violations
      const badSubmission = {
        userId: 'cheater123',
        correctAnswers: 10,
        totalQuestions: 10,
        time: 20, // خیلی سریع
        answers: Array(10).fill({ time: 2, selectedOption: 1 }) // pattern + سریع
      };
      
      const perfectGames = Array(50).fill({ correctAnswers: 10, totalQuestions: 10 });
      
      db.collection = jest.fn(() => ({
        where: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        get: jest.fn()
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot([]))
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot([]))
          .mockResolvedValueOnce(global.mockFirestoreQuerySnapshot(perfectGames))
      }));

      const result = await antiCheatService.validateGameSubmission(badSubmission);
      
      expect(result.cheatScore).toBeGreaterThan(80);
      expect(result.isValid).toBe(false);
      expect(result.flags.length).toBeGreaterThan(2);
    });
  });

  describe('Edge Cases', () => {
    
    it('باید با داده‌های ناقص کار کند', async () => {
      const incompleteSubmission = {
        userId: 'user123',
        correctAnswers: 5,
        totalQuestions: 10
        // time و answers موجود نیست
      };
      
      db.collection = jest.fn(() => ({
        where: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        get: jest.fn().mockResolvedValue(global.mockFirestoreQuerySnapshot([]))
      }));

      const result = await antiCheatService.validateGameSubmission(incompleteSubmission);
      
      // نباید crash کند
      expect(result).toHaveProperty('isValid');
      expect(result).toHaveProperty('cheatScore');
    });

    it('باید با خطای Firestore مقابله کند', async () => {
      db.collection = jest.fn(() => ({
        where: jest.fn().mockReturnThis(),
        orderBy: jest.fn().mockReturnThis(),
        limit: jest.fn().mockReturnThis(),
        get: jest.fn().mockRejectedValue(new Error('Firestore error'))
      }));

      const result = await antiCheatService.validateGameSubmission({
        userId: 'user123',
        correctAnswers: 8,
        totalQuestions: 10,
        time: 60
      });
      
      // باید gracefully fail شود
      expect(result.isValid).toBe(true); // در صورت خطا، اجازه ادامه می‌دهیم
    });
  });
});
