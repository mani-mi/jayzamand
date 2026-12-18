const axios = require('axios');

/**
 * Myket IAP Verification Service
 * Verifies in-app purchases with Myket store
 */

class MyketService {
  constructor() {
    this.apiUrl = process.env.MYKET_API_URL || 'https://developer.myket.ir/api';
    this.apiKey = process.env.MYKET_API_KEY;
    this.packageName = process.env.MYKET_PACKAGE_NAME || 'com.hads.quiz';
    
    // Product configuration
    this.products = {
      coins_50: {
        coins: 50,
        price: 225000,
        sku: 'coins_50'
      },
      coins_100: {
        coins: 100,
        price: 400000,
        sku: 'coins_100'
      },
      coins_200: {
        coins: 200,
        price: 600000,
        sku: 'coins_200'
      }
    };
  }

  /**
   * Verify purchase with Myket API
   * @param {string} purchaseToken - Purchase token from Myket
   * @param {string} productId - Product SKU (coins_50, coins_100, coins_200)
   * @returns {Object} - Verification result
   */
  async verifyPurchase(purchaseToken, productId) {
    try {
      if (!this.apiKey) {
        console.warn('MYKET_API_KEY not configured - using mock verification for development');
        return this.mockVerification(purchaseToken, productId);
      }

      // Myket verification endpoint
      const url = `${this.apiUrl}/applications/${this.packageName}/purchases/products/${productId}/tokens/${purchaseToken}`;

      const response = await axios.get(url, {
        headers: {
          'Authorization': `Bearer ${this.apiKey}`,
          'Content-Type': 'application/json'
        },
        timeout: 10000
      });

      const data = response.data;

      // Check if purchase is valid
      if (data.purchaseState !== 0) {
        return {
          valid: false,
          reason: 'Purchase not completed or cancelled',
          purchaseState: data.purchaseState
        };
      }

      // Check if already consumed
      if (data.consumptionState === 1) {
        return {
          valid: false,
          reason: 'Purchase already consumed',
          orderId: data.orderId
        };
      }

      return {
        valid: true,
        orderId: data.orderId,
        purchaseTime: data.purchaseTime,
        productId: data.productId,
        developerPayload: data.developerPayload
      };

    } catch (error) {
      console.error('Myket verification error:', error.response?.data || error.message);
      
      if (error.response?.status === 404) {
        return {
          valid: false,
          reason: 'Purchase not found'
        };
      }

      if (error.response?.status === 401) {
        return {
          valid: false,
          reason: 'Invalid Myket API credentials'
        };
      }

      throw new Error('Failed to verify purchase with Myket');
    }
  }

  /**
   * Consume purchase (mark as used)
   * @param {string} purchaseToken - Purchase token
   * @param {string} productId - Product SKU
   */
  async consumePurchase(purchaseToken, productId) {
    try {
      if (!this.apiKey) {
        console.warn('MYKET_API_KEY not configured - skipping consume for development');
        return { success: true };
      }

      const url = `${this.apiUrl}/applications/${this.packageName}/purchases/products/${productId}/tokens/${purchaseToken}`;

      await axios.post(url, {}, {
        headers: {
          'Authorization': `Bearer ${this.apiKey}`,
          'Content-Type': 'application/json'
        },
        timeout: 10000
      });

      return { success: true };

    } catch (error) {
      console.error('Myket consume error:', error.response?.data || error.message);
      throw new Error('Failed to consume purchase');
    }
  }

  /**
   * Get product details
   * @param {string} productId - Product SKU
   */
  getProduct(productId) {
    return this.products[productId] || null;
  }

  /**
   * Validate product ID
   * @param {string} productId - Product SKU
   */
  isValidProduct(productId) {
    return productId in this.products;
  }

  /**
   * Mock verification for development/testing
   */
  mockVerification(purchaseToken, productId) {
    console.log(`[DEV] Mock verification: token=${purchaseToken}, product=${productId}`);
    
    if (!this.isValidProduct(productId)) {
      return {
        valid: false,
        reason: 'Invalid product ID'
      };
    }

    // Simulate successful verification
    return {
      valid: true,
      orderId: `MOCK_${Date.now()}`,
      purchaseTime: Date.now(),
      productId: productId,
      developerPayload: 'mock_payload',
      mock: true
    };
  }

  /**
   * Check if purchase token was already used
   * @param {Object} db - Firestore collections
   * @param {string} purchaseToken - Purchase token
   */
  async isPurchaseTokenUsed(db, purchaseToken) {
    try {
      const purchaseSnapshot = await db.purchases
        .where('purchaseToken', '==', purchaseToken)
        .limit(1)
        .get();

      return !purchaseSnapshot.empty;
    } catch (error) {
      console.error('Check purchase token error:', error);
      return false;
    }
  }

  /**
   * Validate purchase data from client
   * @param {Object} purchaseData - Purchase data from client
   */
  validatePurchaseData(purchaseData) {
    const { purchaseToken, productId, orderId } = purchaseData;

    if (!purchaseToken || typeof purchaseToken !== 'string') {
      return {
        valid: false,
        reason: 'Invalid purchase token'
      };
    }

    if (!productId || !this.isValidProduct(productId)) {
      return {
        valid: false,
        reason: 'Invalid product ID'
      };
    }

    if (!orderId || typeof orderId !== 'string') {
      return {
        valid: false,
        reason: 'Invalid order ID'
      };
    }

    return { valid: true };
  }

  /**
   * Get all products list
   */
  getAllProducts() {
    return Object.entries(this.products).map(([id, product]) => ({
      id,
      ...product
    }));
  }

  /**
   * Calculate total revenue from purchases
   * @param {Array} purchases - Array of purchase records
   */
  calculateRevenue(purchases) {
    return purchases.reduce((total, purchase) => {
      const product = this.getProduct(purchase.productId);
      return total + (product?.price || 0);
    }, 0);
  }
}

module.exports = new MyketService();
