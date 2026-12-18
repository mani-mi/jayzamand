const express = require('express');
const router = express.Router();
const Joi = require('joi');
const crypto = require('crypto');
const { collections } = require('../config/firebase');
const { generateToken, verifyToken } = require('../middleware/auth');
const { authLimiter } = require('../middleware/rateLimiter');

// Validation schemas
const registerSchema = Joi.object({
  phoneNumber: Joi.string().pattern(/^09[0-9]{9}$/).required(),
  name: Joi.string().min(2).max(50).required(),
  sheba: Joi.string().pattern(/^IR[0-9]{24}$/).required(),
  accountName: Joi.string().min(2).max(100).required()
});

const loginSchema = Joi.object({
  phoneNumber: Joi.string().pattern(/^09[0-9]{9}$/).required()
});

// Encrypt sensitive data (Sheba)
function encrypt(text) {
  const algorithm = 'aes-256-cbc';
  const key = Buffer.from(process.env.ENCRYPTION_KEY, 'hex');
  const iv = crypto.randomBytes(16);
  const cipher = crypto.createCipheriv(algorithm, key, iv);
  let encrypted = cipher.update(text, 'utf8', 'hex');
  encrypted += cipher.final('hex');
  return iv.toString('hex') + ':' + encrypted;
}

// Decrypt sensitive data
function decrypt(text) {
  const algorithm = 'aes-256-cbc';
  const key = Buffer.from(process.env.ENCRYPTION_KEY, 'hex');
  const parts = text.split(':');
  const iv = Buffer.from(parts[0], 'hex');
  const encrypted = parts[1];
  const decipher = crypto.createDecipheriv(algorithm, key, iv);
  let decrypted = decipher.update(encrypted, 'hex', 'utf8');
  decrypted += decipher.final('utf8');
  return decrypted;
}

// Register new user
router.post('/register', authLimiter, async (req, res) => {
  try {
    // Validate input
    const { error, value } = registerSchema.validate(req.body);
    if (error) {
      return res.status(400).json({ error: error.details[0].message });
    }

    const { phoneNumber, name, sheba, accountName } = value;

    // Check if user already exists
    const existingUser = await collections.users
      .where('phoneNumber', '==', phoneNumber)
      .limit(1)
      .get();

    if (!existingUser.empty) {
      return res.status(400).json({ error: 'Phone number already registered' });
    }

    // Encrypt sensitive data
    const encryptedSheba = encrypt(sheba);
    const encryptedAccountName = encrypt(accountName);

    // Create user
    const userId = crypto.randomBytes(16).toString('hex');
    const userData = {
      userId,
      phoneNumber,
      name,
      sheba: encryptedSheba,
      accountName: encryptedAccountName,
      coins: 0,
      freeStagesUsed: 0,
      isPurchaser: false,
      createdAt: new Date().toISOString(),
      lastActive: new Date().toISOString()
    };

    await collections.users.doc(userId).set(userData);

    // Generate token
    const token = generateToken(userId, phoneNumber);

    // Log audit
    await collections.audit.add({
      type: 'user_registered',
      userId,
      phoneNumber,
      timestamp: new Date().toISOString()
    });

    res.status(201).json({
      success: true,
      token,
      user: {
        userId,
        phoneNumber,
        name,
        coins: 0,
        freeStagesUsed: 0
      }
    });
  } catch (error) {
    console.error('Register error:', error);
    res.status(500).json({ error: 'Registration failed' });
  }
});

// Login existing user
router.post('/login', authLimiter, async (req, res) => {
  try {
    // Validate input
    const { error, value } = loginSchema.validate(req.body);
    if (error) {
      return res.status(400).json({ error: error.details[0].message });
    }

    const { phoneNumber } = value;

    // Find user
    const userSnapshot = await collections.users
      .where('phoneNumber', '==', phoneNumber)
      .limit(1)
      .get();

    if (userSnapshot.empty) {
      return res.status(404).json({ error: 'User not found' });
    }

    const userDoc = userSnapshot.docs[0];
    const userData = userDoc.data();

    // Update last active
    await collections.users.doc(userData.userId).update({
      lastActive: new Date().toISOString()
    });

    // Generate token
    const token = generateToken(userData.userId, phoneNumber);

    // Log audit
    await collections.audit.add({
      type: 'user_login',
      userId: userData.userId,
      phoneNumber,
      timestamp: new Date().toISOString()
    });

    res.json({
      success: true,
      token,
      user: {
        userId: userData.userId,
        phoneNumber: userData.phoneNumber,
        name: userData.name,
        coins: userData.coins || 0,
        freeStagesUsed: userData.freeStagesUsed || 0,
        isPurchaser: userData.isPurchaser || false
      }
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ error: 'Login failed' });
  }
});

// Get current user profile
router.get('/me', verifyToken, async (req, res) => {
  try {
    res.json({
      success: true,
      user: {
        userId: req.user.id,
        phoneNumber: req.user.phoneNumber,
        name: req.user.name,
        coins: req.user.coins || 0,
        freeStagesUsed: req.user.freeStagesUsed || 0,
        isPurchaser: req.user.isPurchaser || false
      }
    });
  } catch (error) {
    console.error('Get profile error:', error);
    res.status(500).json({ error: 'Failed to get profile' });
  }
});

// Update user profile (name, sheba)
router.put('/profile', verifyToken, async (req, res) => {
  try {
    const updates = {};
    
    if (req.body.name) {
      if (req.body.name.length < 2 || req.body.name.length > 50) {
        return res.status(400).json({ error: 'Invalid name length' });
      }
      updates.name = req.body.name;
    }

    if (req.body.sheba) {
      if (!/^IR[0-9]{24}$/.test(req.body.sheba)) {
        return res.status(400).json({ error: 'Invalid Sheba format' });
      }
      updates.sheba = encrypt(req.body.sheba);
    }

    if (req.body.accountName) {
      if (req.body.accountName.length < 2 || req.body.accountName.length > 100) {
        return res.status(400).json({ error: 'Invalid account name length' });
      }
      updates.accountName = encrypt(req.body.accountName);
    }

    if (Object.keys(updates).length === 0) {
      return res.status(400).json({ error: 'No updates provided' });
    }

    updates.updatedAt = new Date().toISOString();

    await collections.users.doc(req.user.id).update(updates);

    // Log audit
    await collections.audit.add({
      type: 'profile_updated',
      userId: req.user.id,
      updates: Object.keys(updates),
      timestamp: new Date().toISOString()
    });

    res.json({ success: true, message: 'Profile updated successfully' });
  } catch (error) {
    console.error('Update profile error:', error);
    res.status(500).json({ error: 'Failed to update profile' });
  }
});

module.exports = router;
