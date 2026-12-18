/**
 * Myket Service Unit Tests
 * تست‌های واحد برای سرویس Myket IAP
 */

require('../../setup');
const myketService = require('../../../services/myket');
const axios = require('axios');

// Mock axios
jest.mock('axios');

describe('Myket Service', () => {
  
  beforeEach(() => {
    jest.clearAllMocks();
  });

  describe('verifyPurchase', () => {
    
    const validReceipt = {
      purchaseToken: 'valid-token-12345',
      productId: 'coins_50',
      orderId: 'order-123',
      packageName: 'com.hads.quiz'
    };

    it('باید خرید معتبر را verify کند', async () => {
      const mockResponse = {
        data: {
          success: true,
          purchaseState: 0, // Purchased
          consumptionState: 0, // Yet to be consumed
          orderId: 'order-123',
          productId: 'coins_50',
          purchaseTimeMillis: Date.now(),
          developerPayload: ''
        }
      };

      axios.post.mockResolvedValue(mockResponse);

      const result = await myketService.verifyPurchase(validReceipt);
      
      expect(result.isValid).toBe(true);
      expect(result.productId).toBe('coins_50');
      expect(result.orderId).toBe('order-123');
      expect(axios.post).toHaveBeenCalledWith(
        expect.stringContaining('developer.myket.ir'),
        expect.any(Object),
        expect.any(Object)
      );
    });

    it('باید خرید نامعتبر را رد کند', async () => {
      const mockResponse = {
        data: {
          success: false,
          error: 'Invalid purchase token'
        }
      };

      axios.post.mockResolvedValue(mockResponse);

      const result = await myketService.verifyPurchase(validReceipt);
      
      expect(result.isValid).toBe(false);
      expect(result.error).toBeDefined();
    });

    it('باید خرید مصرف شده را flag کند', async () => {
      const mockResponse = {
        data: {
          success: true,
          purchaseState: 0,
          consumptionState: 1, // Consumed
          orderId: 'order-123',
          productId: 'coins_50'
        }
      };

      axios.post.mockResolvedValue(mockResponse);

      const result = await myketService.verifyPurchase(validReceipt);
      
      expect(result.isValid).toBe(false);
      expect(result.error).toContain('consumed');
    });

    it('باید خرید لغو شده را رد کند', async () => {
      const mockResponse = {
        data: {
          success: true,
          purchaseState: 1, // Cancelled
          consumptionState: 0,
          orderId: 'order-123',
          productId: 'coins_50'
        }
      };

      axios.post.mockResolvedValue(mockResponse);

      const result = await myketService.verifyPurchase(validReceipt);
      
      expect(result.isValid).toBe(false);
      expect(result.error).toContain('cancelled');
    });

    it('باید package name را بررسی کند', async () => {
      const wrongPackage = {
        ...validReceipt,
        packageName: 'com.wrong.package'
      };

      const result = await myketService.verifyPurchase(wrongPackage);
      
      expect(result.isValid).toBe(false);
      expect(result.error).toContain('package');
    });

    it('باید با خطای شبکه مقابله کند', async () => {
      axios.post.mockRejectedValue(new Error('Network error'));

      const result = await myketService.verifyPurchase(validReceipt);
      
      expect(result.isValid).toBe(false);
      expect(result.error).toBeDefined();
    });

    it('باید با timeout مقابله کند', async () => {
      axios.post.mockRejectedValue({ code: 'ECONNABORTED', message: 'timeout' });

      const result = await myketService.verifyPurchase(validReceipt);
      
      expect(result.isValid).toBe(false);
      expect(result.error).toContain('timeout');
    });
  });

  describe('getCoinsForProduct', () => {
    
    it('باید تعداد کوین صحیح برای هر محصول را برگرداند', () => {
      expect(myketService.getCoinsForProduct('coins_50')).toBe(50);
      expect(myketService.getCoinsForProduct('coins_100')).toBe(100);
      expect(myketService.getCoinsForProduct('coins_200')).toBe(200);
    });

    it('باید 0 برگرداند برای محصول نامعتبر', () => {
      expect(myketService.getCoinsForProduct('invalid_product')).toBe(0);
      expect(myketService.getCoinsForProduct('')).toBe(0);
      expect(myketService.getCoinsForProduct(null)).toBe(0);
    });
  });

  describe('getPriceForProduct', () => {
    
    it('باید قیمت صحیح هر محصول را برگرداند', () => {
      expect(myketService.getPriceForProduct('coins_50')).toBe(225000);
      expect(myketService.getPriceForProduct('coins_100')).toBe(400000);
      expect(myketService.getPriceForProduct('coins_200')).toBe(600000);
    });

    it('باید 0 برگرداند برای محصول نامعتبر', () => {
      expect(myketService.getPriceForProduct('unknown')).toBe(0);
    });
  });

  describe('calculateRevenue', () => {
    
    it('باید درآمد کل را محاسبه کند', () => {
      const purchases = [
        { productId: 'coins_50', verified: true },
        { productId: 'coins_100', verified: true },
        { productId: 'coins_50', verified: true },
        { productId: 'coins_200', verified: false } // نباید شمرده شود
      ];

      const revenue = myketService.calculateRevenue(purchases);
      
      expect(revenue).toBe(850000); // 225k + 400k + 225k
    });

    it('باید با لیست خالی کار کند', () => {
      expect(myketService.calculateRevenue([])).toBe(0);
    });

    it('باید فقط خریدهای verify شده را شمارش کند', () => {
      const purchases = [
        { productId: 'coins_100', verified: false },
        { productId: 'coins_100', verified: false }
      ];

      expect(myketService.calculateRevenue(purchases)).toBe(0);
    });
  });

  describe('Mock Mode', () => {
    
    it('باید در development mode از mock استفاده کند', async () => {
      const originalEnv = process.env.NODE_ENV;
      process.env.NODE_ENV = 'development';
      process.env.MYKET_MOCK_MODE = 'true';

      // Clear module cache to reload with new env
      jest.resetModules();
      const myketServiceMock = require('../../../services/myket');

      const result = await myketServiceMock.verifyPurchase({
        purchaseToken: 'mock-token',
        productId: 'coins_50',
        packageName: 'com.hads.quiz'
      });
      
      expect(result.isValid).toBe(true);
      expect(result.productId).toBe('coins_50');
      expect(axios.post).not.toHaveBeenCalled(); // نباید API واقعی صدا زده شود

      process.env.NODE_ENV = originalEnv;
    });
  });
});
