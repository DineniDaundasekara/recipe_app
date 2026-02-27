const express = require('express');
const router = express.Router();
const Recipe = require('../models/Recipe');
const { protect } = require('../middleware/auth');
const { uploadRecipeImage, deleteImage } = require('../config/cloudinary');

// ── GET /api/recipes ─────────────────────────────────
// Query params: category, cuisineType, difficulty, search, dietaryTags
router.get('/', protect, async (req, res, next) => {
  try {
    const { category, cuisineType, difficulty, search, dietaryTags, limit = 50, page = 1 } = req.query;

    const filter = {};

    if (category) filter.category = category;
    if (cuisineType) filter.cuisineType = cuisineType;
    if (difficulty) filter.difficulty = difficulty;
    if (dietaryTags) {
      const tags = dietaryTags.split(',').map((t) => t.trim());
      filter.dietaryTags = { $all: tags };
    }
    if (search) {
      filter.$or = [
        { name: { $regex: search, $options: 'i' } },
        { description: { $regex: search, $options: 'i' } },
        { cuisineType: { $regex: search, $options: 'i' } },
      ];
    }

    const skip = (Number(page) - 1) * Number(limit);
    const total = await Recipe.countDocuments(filter);

    const recipes = await Recipe.find(filter)
      .select('-comments')  // Don't include comments in list view
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(Number(limit));

    res.json({
      success: true,
      total,
      page: Number(page),
      pages: Math.ceil(total / Number(limit)),
      recipes,
    });
  } catch (error) {
    next(error);
  }
});

// ── GET /api/recipes/:id ─────────────────────────────
router.get('/:id', protect, async (req, res, next) => {
  try {
    const recipe = await Recipe.findById(req.params.id);
    if (!recipe) {
      return res.status(404).json({ success: false, message: 'Recipe not found' });
    }
    res.json({ success: true, recipe });
  } catch (error) {
    next(error);
  }
});

// ── POST /api/recipes ────────────────────────────────
// Create a recipe (with optional image upload)
router.post('/', protect, uploadRecipeImage.single('image'), async (req, res, next) => {
  try {
    const body = typeof req.body.data === 'string' ? JSON.parse(req.body.data) : req.body;

    const recipe = await Recipe.create({
      ...body,
      imageUrl: req.file ? req.file.path : (body.imageUrl || ''),
      authorId: req.user._id,
      authorName: req.user.name,
    });

    res.status(201).json({ success: true, recipe });
  } catch (error) {
    next(error);
  }
});

// ── PUT /api/recipes/:id ─────────────────────────────
router.put('/:id', protect, uploadRecipeImage.single('image'), async (req, res, next) => {
  try {
    const recipe = await Recipe.findById(req.params.id);
    if (!recipe) {
      return res.status(404).json({ success: false, message: 'Recipe not found' });
    }
    if (recipe.authorId.toString() !== req.user._id.toString()) {
      return res.status(403).json({ success: false, message: 'Not authorized' });
    }

    const body = typeof req.body.data === 'string' ? JSON.parse(req.body.data) : req.body;

    // If new image uploaded, delete old one from Cloudinary
    if (req.file && recipe.imageUrl) {
      await deleteImage(recipe.imageUrl);
    }

    const updated = await Recipe.findByIdAndUpdate(
      req.params.id,
      {
        ...body,
        ...(req.file && { imageUrl: req.file.path }),
      },
      { new: true, runValidators: true }
    );

    res.json({ success: true, recipe: updated });
  } catch (error) {
    next(error);
  }
});

// ── DELETE /api/recipes/:id ──────────────────────────
router.delete('/:id', protect, async (req, res, next) => {
  try {
    const recipe = await Recipe.findById(req.params.id);
    if (!recipe) {
      return res.status(404).json({ success: false, message: 'Recipe not found' });
    }
    if (recipe.authorId.toString() !== req.user._id.toString()) {
      return res.status(403).json({ success: false, message: 'Not authorized' });
    }

    if (recipe.imageUrl) await deleteImage(recipe.imageUrl);
    await recipe.deleteOne();

    res.json({ success: true, message: 'Recipe deleted' });
  } catch (error) {
    next(error);
  }
});

// ── POST /api/recipes/:id/comments ───────────────────
router.post('/:id/comments', protect, async (req, res, next) => {
  try {
    const { text, rating } = req.body;
    if (!text || !rating) {
      return res.status(400).json({ success: false, message: 'Text and rating are required' });
    }

    const recipe = await Recipe.findById(req.params.id);
    if (!recipe) {
      return res.status(404).json({ success: false, message: 'Recipe not found' });
    }

    // Add comment
    recipe.comments.push({
      userId: req.user._id,
      userName: req.user.name,
      userAvatar: req.user.avatarUrl,
      text,
      rating: Number(rating),
    });

    // Recalculate average rating
    const total = recipe.comments.reduce((sum, c) => sum + c.rating, 0);
    recipe.rating = total / recipe.comments.length;
    recipe.reviewCount = recipe.comments.length;

    await recipe.save();

    res.status(201).json({
      success: true,
      comment: recipe.comments[recipe.comments.length - 1],
      rating: recipe.rating,
      reviewCount: recipe.reviewCount,
    });
  } catch (error) {
    next(error);
  }
});

// ── GET /api/recipes/:id/comments ────────────────────
router.get('/:id/comments', protect, async (req, res, next) => {
  try {
    const recipe = await Recipe.findById(req.params.id).select('comments');
    if (!recipe) {
      return res.status(404).json({ success: false, message: 'Recipe not found' });
    }
    res.json({ success: true, comments: recipe.comments.reverse() });
  } catch (error) {
    next(error);
  }
});

module.exports = router;