const express = require('express');
const router = express.Router();
const Joi = require('joi');
const { collections } = require('../config/firebase');
const { verifyToken } = require('../middleware/auth');
const { purchaseLimiter } = require('../middleware/rateLimiter');
const myketService = require('../services/myket');

// Validation schema
const verifyPurchaseSchema = Joi.object({
  purchaseToken: Joi.string().required(),
  productId: Joi.string().valid('coins_50', 'coins_100', 'coins_200').required(),
  orderId: Joi.string().required()
});

// Coin packages
const COIN_PACKAGES = {
  'coins_50': { coins: 50, price: 225000, name: 'بسته ۵۰ سکه' },
  'coins_100': { coins: 100, price: 400000, name: 'بسته ۱۰۰ سکه' },
  'coins_200': { coins: 200, price: 600000, name: 'بسته ۲۰۰ سکه' }
};

// Verify and process purchase
router.post('/verify-purchase', verifyToken, purchaseLimiter, async (req, res) => {
  try {
    // Validate input
    const { error, value } = verifyPurchaseSchema.validate(req.body);
    if (error) {
      return res.status(400).json({ error: error.details[0].message });
    }

    const { purchaseToken, productId, orderId } = value;
    const userId = req.user.id;

    // Check if purchase already processed
    const existingPurchase = await collections.purchases
      .where('orderId', '==', orderId)
      .where('userId', '==', userId)
      .limit(1)
      .get();

    if (!existingPurchase.empty) {
      console.warn(`Duplicate purchase attempt: ${orderId} by user ${userId}`);
      return res.status(400).json({ error: 'Purchase already processed' });
    }

    // Verify purchase with Myket
    const verificationResult = await myketService.verifyPurchase(
      purchaseToken,
      productId
    );

    if (!verificationResult.valid) {
      console.warn(`Invalid purchase: ${orderId} - ${verificationResult.reason}`);
      
      // Log failed verification
      await collections.audit.add({
        type: 'purchase_verification_failed',
        userId,
        orderId,
        productId,
        reason: verificationResult.reason,
        timestamp: new Date().toISOString()
      });

      return res.status(400).json({ 
        error: 'Purchase verification failed',
        reason: verificationResult.reason 
      });
    }

    // Get coin package details
    const package = COIN_PACKAGES[productId];
    if (!package) {
      return res.status(400).json({ error: 'Invalid product ID' });
    }

    // Start transaction to add coins and record purchase
    const userRef = collections.users.doc(userId);
    
    await collections.db.runTransaction(async (transaction) => {
      const userDoc = await transaction.get(userRef);
      
      if (!userDoc.exists) {
        throw new Error('User not found');
      }

      const currentCoins = userDoc.data().coins || 0;
      const newCoins = currentCoins + package.coins;

      // Update user coins and mark as purchaser
      transaction.update(userRef, {
        coins: newCoins,
        isPurchaser: true,
        lastPurchaseAt: new Date().toISOString()
      });

      // Record purchase
      const purchaseDoc = {
        userId,
        orderId,
        productId,
        purchaseToken,
        packageName: package.name,
        coinsAdded: package.coins,
        price: package.price,
        verifiedAt: new Date().toISOString(),
        myketData: verificationResult.data
      };

      transaction.set(collections.purchases.doc(orderId), purchaseDoc);
    });

    // Log successful purchase
    await collections.audit.add({
      type: 'purchase_completed',
      userId,
      orderId,
      productId,
      coinsAdded: package.coins,
      timestamp: new Date().toISOString()
    });

    // Get updated balance
    const updatedUser = await collections.users.doc(userId).get();
    const newBalance = updatedUser.data().coins;

    res.json({
      success: true,
      message: 'Purchase verified successfully',
      coinsAdded: package.coins,
      newBalance,
      package: {
        name: package.name,
        coins: package.coins
      }
    });
  } catch (error) {
    console.error('Verify purchase error:', error);
    res.status(500).json({ error: 'Failed to verify purchase' });
  }
});

// Get user's coin balance
router.get('/balance', verifyToken, async (req, res) => {
  try {
    const userId = req.user.id;
    
    const userDoc = await collections.users.doc(userId).get();
    
    if (!userDoc.exists) {
      return res.status(404).json({ error: 'User not found' });
    }

    const userData = userDoc.data();

    res.json({
      success: true,
      balance: userData.coins || 0,
      freeStagesUsed: userData.freeStagesUsed || 0,
      isPurchaser: userData.isPurchaser || false
    });
  } catch (error) {
    console.error('Get balance error:', error);
    res.status(500).json({ error: 'Failed to get balance' });
  }
});

// Deduct coins (called when user starts a game)
router.post('/deduct-coins', verifyToken, async (req, res) => {
  try {
    const userId = req.user.id;
    const amount = req.body.amount || 5; // Default penalty: 5 coins

    if (amount < 0 || amount > 100) {
      return res.status(400).json({ error: 'Invalid coin amount' });
    }

    const userRef = collections.users.doc(userId);

    await collections.db.runTransaction(async (transaction) => {
      const userDoc = await transaction.get(userRef);
      
      if (!userDoc.exists) {
        throw new Error('User not found');
      }

      const currentCoins = userDoc.data().coins || 0;
      
      if (currentCoins < amount) {
        throw new Error('Insufficient coins');
      }

      const newCoins = currentCoins - amount;

      transaction.update(userRef, {
        coins: newCoins
      });
    });

    // Log coin deduction
    await collections.audit.add({
      type: 'coins_deducted',
      userId,
      amount,
      timestamp: new Date().toISOString()
    });

    // Get updated balance
    const updatedUser = await collections.users.doc(userId).get();
    const newBalance = updatedUser.data().coins;

    res.json({
      success: true,
      message: 'Coins deducted successfully',
      amountDeducted: amount,
      newBalance
    });
  } catch (error) {
    if (error.message === 'Insufficient coins') {
      return res.status(400).json({ error: 'Insufficient coins' });
    }
    console.error('Deduct coins error:', error);
    res.status(500).json({ error: 'Failed to deduct coins' });
  }
});

// Get purchase history
router.get('/purchases', verifyToken, async (req, res) => {
  try {
    const userId = req.user.id;
    
    const purchasesSnapshot = await collections.purchases
      .where('userId', '==', userId)
      .orderBy('verifiedAt', 'desc')
      .limit(50)
      .get();

    const purchases = purchasesSnapshot.docs.map(doc => {
      const data = doc.data();
      return {
        orderId: data.orderId,
        packageName: data.packageName,
        coinsAdded: data.coinsAdded,
        price: data.price,
        date: data.verifiedAt
      };
    });

    res.json({
      success: true,
      purchases
    });
  } catch (error) {
    console.error('Get purchases error:', error);
    res.status(500).json({ error: 'Failed to get purchase history' });
  }
});

module.exports = router;
