const express = require('express');
const router = express.Router();
const RecipeCategory = require('../models/recipe_categories_model');
const Recipe = require('../models/recipe_models');
const auth = require('../middleware/auth');

router.use(auth);

router.get('/', (req, res) => {
    res.status(400).json({ msg: 'Use /recipe/:recipeId or /category/:categoryId' });
});

// Get all categories for a recipe
router.get('/recipe/:recipeId', async (req, res) => {
    const { recipeId } = req.params;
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

        const categories = await RecipeCategory.getByRecipe(recipeId);
        res.json(categories);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get recipe categories', error: err.message });
    }
});

// Get all public recipes for a category
router.get('/category/:categoryId', async (req, res) => {
    const { categoryId } = req.params;
    if (isNaN(categoryId)) {
        return res.status(400).json({ msg: 'Invalid category ID' });
    }

    try {
        const recipes = await RecipeCategory.getPublicRecipesByCategory(categoryId);
        res.json(recipes);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get recipes for category', error: err.message });
    }
});

// Assign a category to a recipe (author or admin only)
router.post('/', async (req, res) => {
    const { rca_id_receita, rca_id_categoria } = req.body;
    if (
        !rca_id_receita || isNaN(rca_id_receita) ||
        !rca_id_categoria || isNaN(rca_id_categoria)
    ) {
        return res.status(400).json({
            msg: 'Valid rca_id_receita and rca_id_categoria are required'
        });
    }

    try {
        const recipe = await Recipe.getById(rca_id_receita);
        if (!recipe) {
            return res.status(404).json({ msg: 'Recipe not found' });
        }
        if (recipe.rec_id_autor !== req.user.userId && !req.user.isAdmin) {
            return res.status(403).json({ msg: 'Sem permissão para alterar esta receita' });
        }

        const created = await RecipeCategory.add(rca_id_receita, rca_id_categoria);
        res.status(201).json(created);
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') {
            return res.status(409).json({ msg: 'Category is already assigned to this recipe' });
        }
        if (err.code === 'ER_NO_REFERENCED_ROW_2') {
            return res.status(400).json({ msg: 'Recipe or category does not exist' });
        }
        res.status(500).json({ msg: 'Failed to assign category to recipe', error: err.message });
    }
});

// Remove a category from a recipe (author or admin only)
router.delete('/:recipeId/:categoryId', async (req, res) => {
    const { recipeId, categoryId } = req.params;
    if (isNaN(recipeId) || isNaN(categoryId)) {
        return res.status(400).json({ msg: 'Invalid recipe ID or category ID' });
    }

    try {
        const recipe = await Recipe.getById(recipeId);
        if (!recipe) {
            return res.status(404).json({ msg: 'Recipe not found' });
        }
        if (recipe.rec_id_autor !== req.user.userId && !req.user.isAdmin) {
            return res.status(403).json({ msg: 'Sem permissão para alterar esta receita' });
        }

        const removed = await RecipeCategory.remove(recipeId, categoryId);
        if (!removed) {
            return res.status(404).json({ msg: 'Recipe category link not found' });
        }
        res.json({ msg: 'Category removed from recipe' });
    } catch (err) {
        res.status(500).json({ msg: 'Failed to remove category from recipe', error: err.message });
    }
});

module.exports = router;