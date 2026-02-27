const express = require('express');
const router = express.Router();
const { body, validationResult } = require('express-validator');
const crypto = require('crypto');
const User = require('../models/User');
const { protect, generateToken } = require('../middleware/auth');
const { uploadAvatar } = require('../config/cloudinary');

// ── POST /api/auth/register ──────────────────────────
router.post(
  '/register',
  [
    body('name').trim().notEmpty().withMessage('Name is required'),
    body('email').isEmail().withMessage('Valid email is required').normalizeEmail(),
    body('password').isLength({ min: 6 }).withMessage('Password must be at least 6 characters'),
  ],
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ success: false, message: errors.array()[0].msg });
      }

      const { name, email, password } = req.body;

      const existingUser = await User.findOne({ email });
      if (existingUser) {
        return res.status(400).json({ success: false, message: 'Email already in use' });
      }

      const user = await User.create({ name, email, password });
      const token = generateToken(user._id);

      res.status(201).json({
        success: true,
        token,
        user: {
          id: user._id,
          name: user.name,
          email: user.email,
          avatarUrl: user.avatarUrl,
          favoriteRecipeIds: user.favoriteRecipeIds,
        },
      });
    } catch (error) {
      next(error);
    }
  }
);

// ── POST /api/auth/login ─────────────────────────────
router.post(
  '/login',
  [
    body('email').isEmail().withMessage('Valid email is required').normalizeEmail(),
    body('password').notEmpty().withMessage('Password is required'),
  ],
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ success: false, message: errors.array()[0].msg });
      }

      const { email, password } = req.body;

      const user = await User.findOne({ email }).select('+password');
      if (!user || !(await user.comparePassword(password))) {
        return res.status(401).json({ success: false, message: 'Invalid email or password' });
      }

      const token = generateToken(user._id);

      res.json({
        success: true,
        token,
        user: {
          id: user._id,
          name: user.name,
          email: user.email,
          avatarUrl: user.avatarUrl,
          favoriteRecipeIds: user.favoriteRecipeIds,
        },
      });
    } catch (error) {
      next(error);
    }
  }
);

// ── GET /api/auth/me ─────────────────────────────────
router.get('/me', protect, async (req, res) => {
  res.json({
    success: true,
    user: {
      id: req.user._id,
      name: req.user.name,
      email: req.user.email,
      avatarUrl: req.user.avatarUrl,
      favoriteRecipeIds: req.user.favoriteRecipeIds,
    },
  });
});

// ── PUT /api/auth/me ─────────────────────────────────
router.put('/me', protect, async (req, res, next) => {
  try {
    const { name } = req.body;
    const user = await User.findByIdAndUpdate(
      req.user._id,
      { name },
      { new: true, runValidators: true }
    );
    res.json({
      success: true,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        avatarUrl: user.avatarUrl,
        favoriteRecipeIds: user.favoriteRecipeIds,
      },
    });
  } catch (error) {
    next(error);
  }
});

// ── POST /api/auth/avatar ─────────────────────────────
router.post('/avatar', protect, uploadAvatar.single('avatar'), async (req, res, next) => {
  try {
    if (!req.file) {
      return res.status(400).json({ success: false, message: 'No image uploaded' });
    }
    const user = await User.findByIdAndUpdate(
      req.user._id,
      { avatarUrl: req.file.path },
      { new: true }
    );
    res.json({ success: true, avatarUrl: user.avatarUrl });
  } catch (error) {
    next(error);
  }
});

// ── POST /api/auth/forgot-password ───────────────────
router.post('/forgot-password', async (req, res, next) => {
  try {
    const { email } = req.body;
    const user = await User.findOne({ email });
    // Always return success to avoid email enumeration
    if (!user) {
      return res.json({ success: true, message: 'Reset email sent if account exists' });
    }

    const resetToken = crypto.randomBytes(32).toString('hex');
    user.passwordResetToken = crypto.createHash('sha256').update(resetToken).digest('hex');
    user.passwordResetExpires = Date.now() + 10 * 60 * 1000; // 10 minutes
    await user.save({ validateBeforeSave: false });

    // TODO: Send email with reset token
    // For now, return the token in development only
    if (process.env.NODE_ENV === 'development') {
      return res.json({ success: true, resetToken, message: 'Development: token returned directly' });
    }

    res.json({ success: true, message: 'Password reset email sent' });
  } catch (error) {
    next(error);
  }
});

// ── POST /api/auth/reset-password ────────────────────
router.post('/reset-password/:token', async (req, res, next) => {
  try {
    const hashedToken = crypto.createHash('sha256').update(req.params.token).digest('hex');
    const user = await User.findOne({
      passwordResetToken: hashedToken,
      passwordResetExpires: { $gt: Date.now() },
    });

    if (!user) {
      return res.status(400).json({ success: false, message: 'Invalid or expired reset token' });
    }

    user.password = req.body.password;
    user.passwordResetToken = undefined;
    user.passwordResetExpires = undefined;
    await user.save();

    const token = generateToken(user._id);
    res.json({ success: true, token });
  } catch (error) {
    next(error);
  }
});

// ── POST /api/auth/toggle-favorite ───────────────────
router.post('/toggle-favorite', protect, async (req, res, next) => {
  try {
    const { recipeId } = req.body;
    const user = await User.findById(req.user._id);
    const idx = user.favoriteRecipeIds.indexOf(recipeId);

    if (idx > -1) {
      user.favoriteRecipeIds.splice(idx, 1);
    } else {
      user.favoriteRecipeIds.push(recipeId);
    }

    await user.save();
    res.json({ success: true, favoriteRecipeIds: user.favoriteRecipeIds });
  } catch (error) {
    next(error);
  }
});

module.exports = router;