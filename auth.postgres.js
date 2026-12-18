const express = require('express');
const router = express.Router();
const Joi = require('joi');
const crypto = require('crypto');
const pool = require('../config/database');
const { generateToken } = require('../middleware/auth');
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

// Encrypt sensitive data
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
    const { error, value } = registerSchema.validate(req.body);
    if (error) {
      return res.status(400).json({ error: error.details[0].message });
    }

    const { phoneNumber, name, sheba, accountName } = value;

    // Check if user exists
    const existingUser = await pool.query(
      'SELECT id FROM users WHERE phone_number = $1',
      [phoneNumber]
    );

    if (existingUser.rows.length > 0) {
      return res.status(409).json({ error: 'User already registered' });
    }

    // Encrypt sensitive data
    const shebaEncrypted = encrypt(sheba);
    const accountNameEncrypted = encrypt(accountName);

    // Create user
    const result = await pool.query(
      `INSERT INTO users (phone_number, name, sheba_encrypted, account_name_encrypted)
       VALUES ($1, $2, $3, $4)
       RETURNING id, phone_number, name`,
      [phoneNumber, name, shebaEncrypted, accountNameEncrypted]
    );

    const user = result.rows[0];
    const token = generateToken(user.id, user.phone_number);

    // Log audit
    await pool.query(
      'INSERT INTO audit_logs (user_id, action, details) VALUES ($1, $2, $3)',
      [user.id, 'user_registered', JSON.stringify({ phoneNumber })]
    );

    res.status(201).json({
      message: 'User registered successfully',
      user: {
        id: user.id,
        phoneNumber: user.phone_number,
        name: user.name
      },
      token
    });
  } catch (error) {
    console.error('Register error:', error);
    res.status(500).json({ error: 'Registration failed' });
  }
});

// Login user
router.post('/login', authLimiter, async (req, res) => {
  try {
    const { error, value } = loginSchema.validate(req.body);
    if (error) {
      return res.status(400).json({ error: error.details[0].message });
    }

    const { phoneNumber } = value;

    // Find user
    const result = await pool.query(
      'SELECT id, phone_number, name FROM users WHERE phone_number = $1',
      [phoneNumber]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    const user = result.rows[0];
    const token = generateToken(user.id, user.phone_number);

    res.json({
      message: 'Login successful',
      user: {
        id: user.id,
        phoneNumber: user.phone_number,
        name: user.name
      },
      token
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ error: 'Login failed' });
  }
});

// Get user profile
router.get('/me', async (req, res) => {
  try {
    if (!req.user) {
      return res.status(401).json({ error: 'Unauthorized' });
    }

    const result = await pool.query(
      `SELECT id, phone_number, name, balance, coins, total_points, rank, verified
       FROM users WHERE id = $1`,
      [req.user.id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json(result.rows[0]);
  } catch (error) {
    console.error('Get profile error:', error);
    res.status(500).json({ error: 'Failed to fetch profile' });
  }
});

// Update profile
router.put('/profile', async (req, res) => {
  try {
    if (!req.user) {
      return res.status(401).json({ error: 'Unauthorized' });
    }

    const { name } = req.body;

    if (!name || name.length < 2) {
      return res.status(400).json({ error: 'Invalid name' });
    }

    const result = await pool.query(
      'UPDATE users SET name = $1, updated_at = CURRENT_TIMESTAMP WHERE id = $2 RETURNING *',
      [name, req.user.id]
    );

    res.json(result.rows[0]);
  } catch (error) {
    console.error('Update profile error:', error);
    res.status(500).json({ error: 'Profile update failed' });
  }
});

module.exports = router;
