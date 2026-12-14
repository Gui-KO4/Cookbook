const express = require('express');
const router = express.Router();
const Ingredient = require('../models/ingredients_model');
const auth = require('../middleware/auth');

router.use(auth);

// Get all ingredients
router.get('/', async (req, res) => {
    try {
        const ingredients = await Ingredient.getAll();
        res.json(ingredients);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// Get ingredient by ID
router.get('/:id', async (req, res) => {
    const id = req.params.id;
    if (isNaN(id)) {
        return res.status(400).json({ msg: 'Invalid ingredient ID' });
    }

    try {
        const ingredient = await Ingredient.getById(id);
        if (!ingredient) {
            return res.status(404).json({ msg: 'Ingredient not found' });
        }
        res.json(ingredient);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// Create ingredient
router.post('/', async (req, res) => {
    const { name } = req.body;
    if (!name || !name.trim()) {
        return res.status(400).json({ msg: 'Ingredient name is required' });
    }

    try {
        const created = await Ingredient.create(name);
        res.status(201).json(created);
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') {
            return res.status(409).json({ msg: 'Ingredient already exists' });
        }
        res.status(500).json({ error: err.message });
    }
});

// Update ingredient (admin only)
router.patch('/:id', async (req, res) => {
    if (!req.user.isAdmin) {
        return res.status(403).json({ msg: 'Apenas administradores podem editar ingredientes' });
    }

    const id = req.params.id;
    const { name } = req.body;

    if (isNaN(id)) {
        return res.status(400).json({ msg: 'Invalid ingredient ID' });
    }
    if (!name || !name.trim()) {
        return res.status(400).json({ msg: 'Ingredient name is required' });
    }

    try {
        const updated = await Ingredient.update(id, name);
        if (!updated) {
            return res.status(404).json({ msg: 'Ingredient not found' });
        }
        res.json(updated);
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') {
            return res.status(409).json({ msg: 'Ingredient name already exists' });
        }
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;