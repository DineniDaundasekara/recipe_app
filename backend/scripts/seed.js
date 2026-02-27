/**
 * FlavourFlow — MongoDB Seed Script
 * Usage: node scripts/seed.js
 */
const path = require('path');
require('dotenv').config({ path: path.resolve(__dirname, '..', '.env') });
const mongoose = require('mongoose');
const Recipe = require('../models/Recipe');
const User = require('../models/User');

const connectDB = async () => {
  const uri = process.env.MONGODB_URI || process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/flavourflow';
  if (!uri || typeof uri !== 'string') {
    throw new Error('MongoDB URI is not defined or invalid');
  }
  await mongoose.connect(uri);
  console.log('✅ Connected to MongoDB\n');
};

const adminUser = {
  name: 'FlavourFlow Chef',
  email: 'chef@flavourflow.com',
  password: 'chef123456',
};

const sampleRecipes = [
  {
    name: 'Classic Avocado Toast',
    description: 'Simple, nutritious and incredibly satisfying breakfast ready in 10 minutes.',
    category: 'Breakfast',
    cuisineType: 'American',
    imageUrl: 'https://images.unsplash.com/photo-1541519227354-08fa5d50c820?w=800',
    prepTime: 5, cookTime: 5, servings: 2, difficulty: 'Easy',
    dietaryTags: ['Vegan', 'Vegetarian'],
    ingredients: [
      { name: 'Sourdough bread', quantity: '2', unit: 'slices' },
      { name: 'Ripe avocado', quantity: '1', unit: '' },
      { name: 'Lemon juice', quantity: '1', unit: 'tsp' },
      { name: 'Red pepper flakes', quantity: '0.5', unit: 'tsp' },
      { name: 'Salt', quantity: '1', unit: 'pinch' },
      { name: 'Cherry tomatoes', quantity: '6', unit: '' },
    ],
    steps: [
      'Toast the sourdough bread slices until golden and crispy.',
      'Halve the avocado, remove the pit, and scoop the flesh into a bowl.',
      'Mash the avocado with a fork, adding lemon juice and salt to taste.',
      'Spread the avocado mixture generously on each toast slice.',
      'Top with halved cherry tomatoes and red pepper flakes.',
    ],
    nutrition: { calories: 280, protein: 8, carbs: 32, fat: 14, fiber: 7 },
    rating: 4.5, reviewCount: 24,
  },
  {
    name: 'Creamy Tuscan Garlic Pasta',
    description: 'Restaurant-quality pasta with sun-dried tomatoes, spinach and a rich garlic cream sauce.',
    category: 'Dinner',
    cuisineType: 'Italian',
    imageUrl: 'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?w=800',
    prepTime: 10, cookTime: 20, servings: 4, difficulty: 'Medium',
    dietaryTags: ['Vegetarian'],
    ingredients: [
      { name: 'Penne pasta', quantity: '400', unit: 'g' },
      { name: 'Heavy cream', quantity: '300', unit: 'ml' },
      { name: 'Sun-dried tomatoes', quantity: '100', unit: 'g' },
      { name: 'Baby spinach', quantity: '150', unit: 'g' },
      { name: 'Garlic cloves', quantity: '4', unit: '' },
      { name: 'Parmesan cheese', quantity: '80', unit: 'g' },
      { name: 'Olive oil', quantity: '2', unit: 'tbsp' },
    ],
    steps: [
      'Cook pasta in salted boiling water until al dente. Reserve 1 cup pasta water.',
      'Heat olive oil, sauté minced garlic for 1 minute until fragrant.',
      'Add sun-dried tomatoes and cook 2 minutes.',
      'Pour in heavy cream, simmer 5 minutes until thickened.',
      'Add spinach, stir until wilted.',
      'Toss in cooked pasta and half the parmesan.',
      'Serve topped with remaining parmesan.',
    ],
    nutrition: { calories: 620, protein: 18, carbs: 72, fat: 28, fiber: 4 },
    rating: 4.8, reviewCount: 51,
  },
  {
    name: 'Greek Salad Bowl',
    description: 'A vibrant Mediterranean salad packed with fresh vegetables and tangy feta.',
    category: 'Lunch',
    cuisineType: 'Mediterranean',
    imageUrl: 'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=800',
    prepTime: 15, cookTime: 0, servings: 2, difficulty: 'Easy',
    dietaryTags: ['Vegetarian', 'Gluten-Free'],
    ingredients: [
      { name: 'Cucumber', quantity: '1', unit: '' },
      { name: 'Cherry tomatoes', quantity: '200', unit: 'g' },
      { name: 'Red onion', quantity: '0.5', unit: '' },
      { name: 'Kalamata olives', quantity: '60', unit: 'g' },
      { name: 'Feta cheese', quantity: '120', unit: 'g' },
      { name: 'Olive oil', quantity: '3', unit: 'tbsp' },
      { name: 'Dried oregano', quantity: '1', unit: 'tsp' },
    ],
    steps: [
      'Dice cucumber and halve cherry tomatoes.',
      'Thinly slice the red onion.',
      'Combine all vegetables in a bowl with olives.',
      'Crumble feta cheese over the top.',
      'Whisk olive oil, lemon juice, oregano and drizzle over salad.',
    ],
    nutrition: { calories: 320, protein: 11, carbs: 14, fat: 26, fiber: 3 },
    rating: 4.3, reviewCount: 18,
  },
  {
    name: 'Chocolate Lava Cake',
    description: 'Decadent molten chocolate cakes with a gooey center.',
    category: 'Desserts',
    cuisineType: 'French',
    imageUrl: 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=800',
    prepTime: 15, cookTime: 12, servings: 4, difficulty: 'Medium',
    dietaryTags: ['Vegetarian'],
    ingredients: [
      { name: 'Dark chocolate 70%', quantity: '200', unit: 'g' },
      { name: 'Unsalted butter', quantity: '100', unit: 'g' },
      { name: 'Eggs', quantity: '3', unit: '' },
      { name: 'Egg yolks', quantity: '3', unit: '' },
      { name: 'Caster sugar', quantity: '90', unit: 'g' },
      { name: 'Plain flour', quantity: '40', unit: 'g' },
    ],
    steps: [
      'Preheat oven to 200°C. Grease 4 ramekins with cocoa powder.',
      'Melt chocolate and butter together.',
      'Whisk eggs, yolks, and sugar until pale.',
      'Fold chocolate into egg mix. Sift in flour.',
      'Pour into ramekins. Refrigerate 30 minutes.',
      'Bake 10-12 min. Invert onto plates immediately.',
    ],
    nutrition: { calories: 480, protein: 9, carbs: 44, fat: 30, fiber: 3 },
    rating: 4.9, reviewCount: 67,
  },
  {
    name: 'Spicy Chicken Tacos',
    description: 'Smoky spiced chicken in warm tortillas with fresh slaw.',
    category: 'Dinner',
    cuisineType: 'Mexican',
    imageUrl: 'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?w=800',
    prepTime: 20, cookTime: 15, servings: 4, difficulty: 'Easy',
    dietaryTags: ['Gluten-Free'],
    ingredients: [
      { name: 'Chicken thighs', quantity: '600', unit: 'g' },
      { name: 'Corn tortillas', quantity: '8', unit: '' },
      { name: 'Smoked paprika', quantity: '2', unit: 'tsp' },
      { name: 'Cumin', quantity: '1', unit: 'tsp' },
      { name: 'Lime', quantity: '2', unit: '' },
      { name: 'Red cabbage', quantity: '200', unit: 'g' },
      { name: 'Sour cream', quantity: '100', unit: 'ml' },
      { name: 'Avocado', quantity: '1', unit: '' },
    ],
    steps: [
      'Mix paprika, cumin, salt and lime juice. Coat chicken.',
      'Cook chicken 6-7 mins per side. Rest then slice.',
      'Toss shredded cabbage with sour cream and lime for slaw.',
      'Warm tortillas in a dry pan.',
      'Assemble with chicken, slaw, avocado, cilantro.',
    ],
    nutrition: { calories: 410, protein: 38, carbs: 28, fat: 16, fiber: 5 },
    rating: 4.6, reviewCount: 39,
  },
  {
    name: 'No-Bake Energy Balls',
    description: 'Wholesome oat and peanut butter balls — perfect on-the-go snack.',
    category: 'Snacks',
    cuisineType: 'American',
    imageUrl: 'https://images.unsplash.com/photo-1604329760661-e71dc83f8f26?w=800',
    prepTime: 15, cookTime: 0, servings: 12, difficulty: 'Easy',
    dietaryTags: ['Vegan', 'Vegetarian', 'Gluten-Free'],
    ingredients: [
      { name: 'Rolled oats', quantity: '200', unit: 'g' },
      { name: 'Peanut butter', quantity: '120', unit: 'g' },
      { name: 'Honey', quantity: '60', unit: 'ml' },
      { name: 'Dark chocolate chips', quantity: '60', unit: 'g' },
      { name: 'Chia seeds', quantity: '2', unit: 'tbsp' },
    ],
    steps: [
      'Combine all ingredients in a bowl.',
      'Refrigerate mixture 30 minutes.',
      'Roll into 12 balls.',
      'Store in fridge up to 1 week.',
    ],
    nutrition: { calories: 180, protein: 5, carbs: 22, fat: 8, fiber: 2 },
    rating: 4.4, reviewCount: 22,
  },
  {
    name: 'Blueberry Pancakes',
    description: 'Fluffy golden pancakes bursting with fresh blueberries.',
    category: 'Breakfast',
    cuisineType: 'American',
    imageUrl: 'https://images.unsplash.com/photo-1528207776546-365bb710ee93?w=800',
    prepTime: 10, cookTime: 20, servings: 4, difficulty: 'Easy',
    dietaryTags: ['Vegetarian'],
    ingredients: [
      { name: 'All-purpose flour', quantity: '200', unit: 'g' },
      { name: 'Milk', quantity: '250', unit: 'ml' },
      { name: 'Egg', quantity: '1', unit: '' },
      { name: 'Baking powder', quantity: '2', unit: 'tsp' },
      { name: 'Sugar', quantity: '2', unit: 'tbsp' },
      { name: 'Butter', quantity: '30', unit: 'g' },
      { name: 'Fresh blueberries', quantity: '150', unit: 'g' },
    ],
    steps: [
      'Whisk dry ingredients: flour, baking powder, sugar, salt.',
      'Mix wet ingredients: milk, egg, melted butter.',
      'Combine wet + dry. Fold in blueberries.',
      'Cook ¼-cup portions on buttered non-stick pan until bubbles form, flip.',
      'Serve with maple syrup.',
    ],
    nutrition: { calories: 310, protein: 9, carbs: 52, fat: 8, fiber: 2 },
    rating: 4.7, reviewCount: 33,
  },
];

async function seed() {
  try {
    await connectDB();

    // Clear existing data
    await Recipe.deleteMany({});
    await User.deleteMany({ email: adminUser.email });
    console.log('🗑️  Cleared existing seed data\n');

    // Create admin user
    const user = await User.create(adminUser);
    console.log(`👤 Created admin user: ${user.email}\n`);

    // Create recipes
    for (const recipeData of sampleRecipes) {
      const recipe = await Recipe.create({
        ...recipeData,
        authorId: user._id,
        authorName: user.name,
      });
      console.log(`  ✅ ${recipe.name} (${recipe.category})`);
    }

    console.log(`\n✨ Seeded ${sampleRecipes.length} recipes successfully!`);
    console.log('\n📝 Admin Login:');
    console.log(`   Email:    ${adminUser.email}`);
    console.log(`   Password: ${adminUser.password}`);

    process.exit(0);
  } catch (err) {
    console.error('❌ Seed error:', err.message);
    process.exit(1);
  }
}

seed();