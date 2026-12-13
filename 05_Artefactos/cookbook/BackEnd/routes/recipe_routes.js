const express = require('express');
const router = express.Router();
const Recipe = require('../models/recipe_models');

router.get('/', async (req, res) => {
    try {
        const recipes = await Recipe.getAll();
        res.json(recipes);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get recipes', error: err.message });
    }
});

// Get all public recipes
router.get('/public', async (req, res) => {
    try {
        const recipes = await Recipe.getAllPublic();
        if (recipes.length === 0) {
            return res.status(404).json({ msg: 'No public recipes found' });
        }
        res.json(recipes);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get public recipes', error: err.message });
    }
});

// Get all public recipes with author username
router.get('/public/with-username', async (req, res) => {
    try {
        const recipes = await Recipe.getAllPublicWithUsername();
        if (recipes.length === 0) {
            return res.status(404).json({ msg: 'No public recipes found' });
        }
        res.json(recipes);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get public recipes with username', error: err.message });
    }
});

// Check if userId is provided
router.get('/user', (req, res) => {
    res.status(400).json({ msg: 'User ID is required' });
});

// Get count of new recipes from the last 7 days
router.get('/new/count', async (req, res) => {
    try {
        const count = await Recipe.getNewRecipesCount();
        res.json({ AmountOfNewRecipes: count });
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get new recipes count', error: err.message });
    }
});

// Get all recipes by user ID
router.get('/user/:userId', async (req, res) => {
    const userId = req.params.userId;
    if (isNaN(userId)) {
        return res.status(400).json({ msg: 'Invalid user ID' });
    }

    try {
        const recipes = await Recipe.getAllByUser(userId);
        if (recipes.length === 0) {
            return res.status(404).json({ msg: 'No recipes found for this user' });
        }
        res.json(recipes);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get user recipes', error: err.message });
    }
});
// Recipes by user, including average rating
router.get('/user/:userId/with-rating', async (req, res) => {
    const userId = req.params.userId;
    if (isNaN(userId)) {
        return res.status(400).json({ msg: 'Invalid user ID' });
    }

    try {
        const recipes = await Recipe.getAllByUserWithRating(userId);
        if (recipes.length === 0) {
            return res.status(404).json({ msg: 'No recipes found for this user' });
        }
        res.json(recipes);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get user recipes', error: err.message });
    }
});
// Get recipe by ID
router.get('/:id', async (req, res) => {
    const recipeId = req.params.id;
    if (isNaN(recipeId)) {
        return res.status(400).json({ msg: 'Invalid recipe ID' });
    }

    try {
        const recipe = await Recipe.getById(recipeId);
        if (!recipe) {
            return res.status(404).json({ msg: 'Recipe not found' });
        }
        res.json(recipe);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get recipe', error: err.message });
    }
});

// Create recipe
router.post('/', async (req, res) => {
    const { rec_id_autor, rec_titulo, rec_tempo_preparacao } = req.body;
    if (!rec_id_autor || !rec_titulo || rec_tempo_preparacao === undefined) {
        return res.status(400).json({ msg: 'rec_id_autor, rec_titulo, and rec_tempo_preparacao are required' });
    }

    try {
        const insertId = await Recipe.create(req.body);
        const created = await Recipe.getById(insertId);
        res.status(201).json(created);
    } catch (err) {
        if (err.code === 'ER_NO_REFERENCED_ROW_2') {
            return res.status(400).json({ msg: 'Author (rec_id_autor) does not exist' });
        }
        res.status(500).json({ msg: 'Failed to create recipe', error: err.message });
    }
});

// Update recipe
router.patch('/:id', async (req, res) => {
    const recipeId = req.params.id;
    if (isNaN(recipeId)) {
        return res.status(400).json({ msg: 'Invalid recipe ID' });
    }

    try {
        const updated = await Recipe.update(recipeId, req.body);
        if (updated === null) {
            return res.status(400).json({ msg: 'No valid fields provided to update' });
        }
        if (!updated) {
            return res.status(404).json({ msg: 'Recipe not found' });
        }
        const recipe = await Recipe.getById(recipeId);
        res.json(recipe);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to update recipe', error: err.message });
    }
});

// Delete recipe
router.delete('/:id', async (req, res) => {
    const recipeId = req.params.id;
    if (isNaN(recipeId)) {
        return res.status(400).json({ msg: 'Invalid recipe ID' });
    }

    try {
        const deleted = await Recipe.delete(recipeId);
        if (!deleted) {
            return res.status(404).json({ msg: 'Recipe not found' });
        }
        res.json({ msg: 'Recipe deleted successfully' });
    } catch (err) {
        res.status(500).json({ msg: 'Failed to delete recipe', error: err.message });
    }
});

module.exports = router;