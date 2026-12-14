const express = require('express');
const router = express.Router();
const RecipeIngredient = require('../models/recipe_ingredients_model');
const Recipe = require('../models/recipe_models');
const auth = require('../middleware/auth');

router.use(auth);

router.get('/', (req, res) => {
    res.status(400).json({ msg: 'Recipe ID is required' });
});

// Get all ingredients for a recipe
router.get('/:recipeId', async (req, res) => {
    const { recipeId } = req.params;
    if (isNaN(recipeId)) {
        return res.status(400).json({ msg: 'Invalid recipe ID' });
    }

    try {
        const ingredients = await RecipeIngredient.getByRecipe(recipeId);
        res.json(ingredients);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get recipe ingredients', error: err.message });
    }
});

// Add an ingredient to a recipe (author or admin only)
router.post('/', async (req, res) => {
    const { lst_id_receita, lst_id_ingrediente, lst_quantidade, lst_unidade, lst_nota } = req.body;

    if (
        !lst_id_receita || isNaN(lst_id_receita) ||
        !lst_id_ingrediente || isNaN(lst_id_ingrediente) ||
        lst_quantidade === undefined || isNaN(lst_quantidade) || Number(lst_quantidade) <= 0 ||
        typeof lst_unidade !== 'string' || !lst_unidade.trim()
    ) {
        return res.status(400).json({
            msg: 'Valid lst_id_receita, lst_id_ingrediente, lst_quantidade (> 0), and lst_unidade are required'
        });
    }

    try {
        const recipe = await Recipe.getById(lst_id_receita);
        if (!recipe) {
            return res.status(404).json({ msg: 'Recipe not found' });
        }
        if (recipe.rec_id_autor !== req.user.userId && !req.user.isAdmin) {
            return res.status(403).json({ msg: 'Sem permissão para alterar esta receita' });
        }

        const created = await RecipeIngredient.add({
            lst_id_receita,
            lst_id_ingrediente,
            lst_quantidade,
            lst_unidade,
            lst_nota
        });
        res.status(201).json(created);
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') {
            return res.status(409).json({ msg: 'Ingredient is already in this recipe' });
        }
        if (err.code === 'ER_NO_REFERENCED_ROW_2') {
            return res.status(400).json({ msg: 'Recipe or ingredient does not exist' });
        }
        res.status(500).json({ msg: 'Failed to add recipe ingredient', error: err.message });
    }
});

// Update quantity, unit, or note of an ingredient in a recipe (author or admin only)
router.patch('/:recipeId/:ingredientId', async (req, res) => {
    const { recipeId, ingredientId } = req.params;
    const { lst_quantidade, lst_unidade } = req.body;

    if (isNaN(recipeId) || isNaN(ingredientId)) {
        return res.status(400).json({ msg: 'Invalid recipe ID or ingredient ID' });
    }
    if (lst_quantidade !== undefined && (isNaN(lst_quantidade) || Number(lst_quantidade) <= 0)) {
        return res.status(400).json({ msg: 'lst_quantidade must be a number greater than 0' });
    }
    if (lst_unidade !== undefined && (typeof lst_unidade !== 'string' || !lst_unidade.trim())) {
        return res.status(400).json({ msg: 'lst_unidade must be a non-empty string' });
    }

    try {
        const recipe = await Recipe.getById(recipeId);
        if (!recipe) {
            return res.status(404).json({ msg: 'Recipe not found' });
        }
        if (recipe.rec_id_autor !== req.user.userId && !req.user.isAdmin) {
            return res.status(403).json({ msg: 'Sem permissão para alterar esta receita' });
        }

        const updated = await RecipeIngredient.update(recipeId, ingredientId, req.body);
        if (updated === null) {
            return res.status(400).json({ msg: 'No valid fields provided to update' });
        }
        if (!updated) {
            return res.status(404).json({ msg: 'Recipe ingredient not found' });
        }
        res.json({ msg: 'Recipe ingredient updated successfully' });
    } catch (err) {
        res.status(500).json({ msg: 'Failed to update recipe ingredient', error: err.message });
    }
});

// Remove an ingredient from a recipe (author or admin only)
router.delete('/:recipeId/:ingredientId', async (req, res) => {
    const { recipeId, ingredientId } = req.params;
    if (isNaN(recipeId) || isNaN(ingredientId)) {
        return res.status(400).json({ msg: 'Invalid recipe ID or ingredient ID' });
    }

    try {
        const recipe = await Recipe.getById(recipeId);
        if (!recipe) {
            return res.status(404).json({ msg: 'Recipe not found' });
        }
        if (recipe.rec_id_autor !== req.user.userId && !req.user.isAdmin) {
            return res.status(403).json({ msg: 'Sem permissão para alterar esta receita' });
        }

        const removed = await RecipeIngredient.remove(recipeId, ingredientId);
        if (!removed) {
            return res.status(404).json({ msg: 'Recipe ingredient not found' });
        }
        res.json({ msg: 'Ingredient removed from recipe' });
    } catch (err) {
        res.status(500).json({ msg: 'Failed to remove recipe ingredient', error: err.message });
    }
});

module.exports = router;