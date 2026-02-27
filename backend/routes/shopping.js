const express = require('express');
const router = express.Router();
const ShoppingItem = require('../models/ShoppingItem');
const Recipe = require('../models/Recipe');
const { protect } = require('../middleware/auth');

// ── GET /api/shopping ────────────────────────────────
router.get('/', protect, async (req, res, next) => {
  try {
    const items = await ShoppingItem.find({ userId: req.user._id }).sort({ createdAt: 1 });
    res.json({ success: true, items });
  } catch (error) {
    next(error);
  }
});

// ── POST /api/shopping ───────────────────────────────
// Add a single item
router.post('/', protect, async (req, res, next) => {
  try {
    const { name, quantity, unit, recipeId, recipeName } = req.body;
    const item = await ShoppingItem.create({
      userId: req.user._id,
      name,
      quantity: quantity || '',
      unit: unit || '',
      recipeId: recipeId || null,
      recipeName: recipeName || '',
    });
    res.status(201).json({ success: true, item });
  } catch (error) {
    next(error);
  }
});

// ── POST /api/shopping/from-recipe/:recipeId ─────────
// Add ALL ingredients from a recipe
router.post('/from-recipe/:recipeId', protect, async (req, res, next) => {
  try {
    const recipe = await Recipe.findById(req.params.recipeId);
    if (!recipe) {
      return res.status(404).json({ success: false, message: 'Recipe not found' });
    }

    const docs = recipe.ingredients.map((ing) => ({
      userId: req.user._id,
      name: ing.name,
      quantity: ing.quantity,
      unit: ing.unit,
      recipeId: recipe._id,
      recipeName: recipe.name,
      isChecked: false,
    }));

    const items = await ShoppingItem.insertMany(docs);
    res.status(201).json({ success: true, items, count: items.length });
  } catch (error) {
    next(error);
  }
});

// ── PUT /api/shopping/:id ────────────────────────────
// Toggle checked or update item
router.put('/:id', protect, async (req, res, next) => {
  try {
    const item = await ShoppingItem.findOneAndUpdate(
      { _id: req.params.id, userId: req.user._id },
      req.body,
      { new: true, runValidators: true }
    );
    if (!item) {
      return res.status(404).json({ success: false, message: 'Item not found' });
    }
    res.json({ success: true, item });
  } catch (error) {
    next(error);
  }
});

// ── DELETE /api/shopping/:id ─────────────────────────
router.delete('/:id', protect, async (req, res, next) => {
  try {
    await ShoppingItem.findOneAndDelete({ _id: req.params.id, userId: req.user._id });
    res.json({ success: true, message: 'Item deleted' });
  } catch (error) {
    next(error);
  }
});

// ── DELETE /api/shopping/clear/checked ───────────────
router.delete('/clear/checked', protect, async (req, res, next) => {
  try {
    const result = await ShoppingItem.deleteMany({ userId: req.user._id, isChecked: true });
    res.json({ success: true, deleted: result.deletedCount });
  } catch (error) {
    next(error);
  }
});

// ── DELETE /api/shopping/clear/all ───────────────────
router.delete('/clear/all', protect, async (req, res, next) => {
  try {
    const result = await ShoppingItem.deleteMany({ userId: req.user._id });
    res.json({ success: true, deleted: result.deletedCount });
  } catch (error) {
    next(error);
  }
});

module.exports = router;