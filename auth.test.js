/**
 * Auth Middleware Unit Tests
 */

require('../../setup');
const jwt = require('jsonwebtoken');
const { generateToken, verifyToken } = require('../../../middleware/auth');

describe('Auth Middleware', () => {
  
  describe('generateToken', () => {
    
    it('باید token معتبر تولید کند', () => {
      const userId = 'user123';
      const token = generateToken(userId);
      
      expect(token).toBeDefined();
      expect(typeof token).toBe('string');
      expect(token.split('.').length).toBe(3); // JWT format
    });

    it('باید userId را در token ذخیره کند', () => {
      const userId = 'test-user-456';
      const token = generateToken(userId);
      const decoded = jwt.verify(token, process.env.JWT_SECRET);
      
      expect(decoded.userId).toBe(userId);
    });

    it('باید expiration date داشته باشد', () => {
      const token = generateToken('user789');
      const decoded = jwt.verify(token, process.env.JWT_SECRET);
      
      expect(decoded.exp).toBeDefined();
      expect(decoded.exp).toBeGreaterThan(Date.now() / 1000);
    });
  });

  describe('verifyToken middleware', () => {
    
    it('باید token معتبر را accept کند', async () => {
      const userId = 'user123';
      const token = generateToken(userId);
      
      const req = {
        headers: {
          authorization: `Bearer ${token}`
        }
      };
      const res = {};
      const next = jest.fn();

      await verifyToken(req, res, next);
      
      expect(req.userId).toBe(userId);
      expect(next).toHaveBeenCalled();
    });

    it('باید بدون header رد کند', async () => {
      const req = { headers: {} };
      const res = {
        status: jest.fn().mockReturnThis(),
        json: jest.fn()
      };
      const next = jest.fn();

      await verifyToken(req, res, next);
      
      expect(res.status).toHaveBeenCalledWith(401);
      expect(next).not.toHaveBeenCalled();
    });

    it('باید token نامعتبر را رد کند', async () => {
      const req = {
        headers: {
          authorization: 'Bearer invalid-token-xyz'
        }
      };
      const res = {
        status: jest.fn().mockReturnThis(),
        json: jest.fn()
      };
      const next = jest.fn();

      await verifyToken(req, res, next);
      
      expect(res.status).toHaveBeenCalledWith(403);
      expect(next).not.toHaveBeenCalled();
    });

    it('باید token منقضی شده را رد کند', async () => {
      const expiredToken = jwt.sign(
        { userId: 'user123' },
        process.env.JWT_SECRET,
        { expiresIn: '0s' } // فوری منقضی می‌شود
      );
      
      // کمی صبر کنیم تا واقعاً expire شود
      await new Promise(resolve => setTimeout(resolve, 100));
      
      const req = {
        headers: {
          authorization: `Bearer ${expiredToken}`
        }
      };
      const res = {
        status: jest.fn().mockReturnThis(),
        json: jest.fn()
      };
      const next = jest.fn();

      await verifyToken(req, res, next);
      
      expect(res.status).toHaveBeenCalledWith(403);
    });
  });
});
