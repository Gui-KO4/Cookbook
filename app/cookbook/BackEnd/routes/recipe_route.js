const express = require('express');
const router = express.Router();
const Recipe = require('../models/recipe_models');
const auth = require('../middleware/auth');

router.use(auth);

router.get('/', async (req, res) => {
    if (!req.user.isAdmin) {
        return res.status(403).json({ msg: 'Apenas administradores' });
    }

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

// Get all recipes by user ID with average rating
router.get('/user/:userId/with-rating', async (req, res) => {
    const userId = req.params.userId;
    if (isNaN(userId)) {
        return res.status(400).json({ msg: 'Invalid user ID' });
    }

    try {
        let recipes = await Recipe.getAllByUserWithRating(userId);
        if (Number(userId) !== req.user.userId && !req.user.isAdmin) {
            recipes = recipes.filter((r) => r.rec_visibilidade === 'Publico');
        }
        if (recipes.length === 0) {
            return res.status(404).json({ msg: 'No recipes found for this user' });
        }
        res.json(recipes);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get user recipes with rating', error: err.message });
    }
});

// Get all recipes by user ID (only public recipes if viewing another user)
router.get('/user/:userId', async (req, res) => {
    const userId = req.params.userId;
    if (isNaN(userId)) {
        return res.status(400).json({ msg: 'Invalid user ID' });
    }

    try {
        let recipes = await Recipe.getAllByUser(userId);
        if (Number(userId) !== req.user.userId && !req.user.isAdmin) {
            recipes = recipes.filter((r) => r.rec_visibilidade === 'Publico');
        }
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
        if (
            recipe.rec_visibilidade === 'Privado' &&
            recipe.rec_id_autor !== req.user.userId &&
            !req.user.isAdmin
        ) {
            return res.status(403).json({ msg: 'Esta receita é privada' });
        }
        res.json(recipe);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get recipe', error: err.message });
    }
});

// Create recipe
router.post('/', async (req, res) => {
    const { rec_titulo, rec_tempo_preparacao } = req.body;
    if (!rec_titulo || rec_tempo_preparacao === undefined) {
        return res.status(400).json({ msg: 'rec_titulo and rec_tempo_preparacao are required' });
    }

    try {
        const insertId = await Recipe.create({
            ...req.body,
            rec_id_autor: req.user.userId
        });
        const created = await Recipe.getById(insertId);
        res.status(201).json(created);
    } catch (err) {
        if (err.code === 'ER_NO_REFERENCED_ROW_2') {
            return res.status(400).json({ msg: 'Author (rec_id_autor) does not exist' });
        }
        res.status(500).json({ msg: 'Failed to create recipe', error: err.message });
    }
});

// Update recipe (author or admin only)
router.patch('/:id', async (req, res) => {
    const recipeId = req.params.id;
    if (isNaN(recipeId)) {
        return res.status(400).json({ msg: 'Invalid recipe ID' });
    }

    try {
        const existing = await Recipe.getById(recipeId);
        if (!existing) {
            return res.status(404).json({ msg: 'Recipe not found' });
        }
        if (existing.rec_id_autor !== req.user.userId && !req.user.isAdmin) {
            return res.status(403).json({ msg: 'Sem permissão para editar esta receita' });
        }

        const updated = await Recipe.update(recipeId, req.body);
        if (updated === null) {
            return res.status(400).json({ msg: 'No valid fields provided to update' });
        }
        const recipe = await Recipe.getById(recipeId);
        res.json(recipe);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to update recipe', error: err.message });
    }
});

// Delete recipe (author or admin only)
router.delete('/:id', async (req, res) => {
    const recipeId = req.params.id;
    if (isNaN(recipeId)) {
        return res.status(400).json({ msg: 'Invalid recipe ID' });
    }

    try {
        const existing = await Recipe.getById(recipeId);
        if (!existing) {
            return res.status(404).json({ msg: 'Recipe not found' });
        }
        if (existing.rec_id_autor !== req.user.userId && !req.user.isAdmin) {
            return res.status(403).json({ msg: 'Sem permissão para eliminar esta receita' });
        }

        await Recipe.delete(recipeId);
        res.json({ msg: 'Recipe deleted successfully' });
    } catch (err) {
        res.status(500).json({ msg: 'Failed to delete recipe', error: err.message });
    }
});

module.exports = router;