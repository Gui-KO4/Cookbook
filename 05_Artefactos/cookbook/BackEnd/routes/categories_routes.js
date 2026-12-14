const express = require('express');
const router = express.Router();
const Category = require('../models/categories_model');
const auth = require('../middleware/auth');

router.use(auth);

// Get all categories
router.get('/', async (req, res) => {
    try {
        const categories = await Category.getAll();
        res.json(categories);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get categories', error: err.message });
    }
});

// Get category by ID
router.get('/:id', async (req, res) => {
    const { id } = req.params;
    if (isNaN(id)) {
        return res.status(400).json({ msg: 'Invalid category ID' });
    }

    try {
        const category = await Category.getById(id);
        if (!category) {
            return res.status(404).json({ msg: 'Category not found' });
        }
        res.json(category);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get category', error: err.message });
    }
});

// Create category (admin only)
router.post('/', async (req, res) => {
    if (!req.user.isAdmin) {
        return res.status(403).json({ msg: 'Apenas administradores podem criar categorias' });
    }

    const { cat_nome } = req.body;
    if (typeof cat_nome !== 'string' || !cat_nome.trim()) {
        return res.status(400).json({ msg: 'Valid cat_nome is required' });
    }

    try {
        const created = await Category.create(cat_nome);
        res.status(201).json(created);
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') {
            return res.status(409).json({ msg: 'Category already exists' });
        }
        res.status(500).json({ msg: 'Failed to create category', error: err.message });
    }
});

// Update category (admin only)
router.patch('/:id', async (req, res) => {
    if (!req.user.isAdmin) {
        return res.status(403).json({ msg: 'Apenas administradores podem editar categorias' });
    }

    const { id } = req.params;
    const { cat_nome } = req.body;

    if (isNaN(id)) {
        return res.status(400).json({ msg: 'Invalid category ID' });
    }
    if (typeof cat_nome !== 'string' || !cat_nome.trim()) {
        return res.status(400).json({ msg: 'Valid cat_nome is required' });
    }

    try {
        const updated = await Category.update(id, cat_nome);
        if (!updated) {
            return res.status(404).json({ msg: 'Category not found' });
        }
        res.json(updated);
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') {
            return res.status(409).json({ msg: 'Category name already exists' });
        }
        res.status(500).json({ msg: 'Failed to update category', error: err.message });
    }
});

// Delete category (admin only)
router.delete('/:id', async (req, res) => {
    if (!req.user.isAdmin) {
        return res.status(403).json({ msg: 'Apenas administradores podem eliminar categorias' });
    }

    const { id } = req.params;
    if (isNaN(id)) {
        return res.status(400).json({ msg: 'Invalid category ID' });
    }

    try {
        const deleted = await Category.delete(id);
        if (!deleted) {
            return res.status(404).json({ msg: 'Category not found' });
        }
        res.json({ msg: 'Category deleted successfully' });
    } catch (err) {
        res.status(500).json({ msg: 'Failed to delete category', error: err.message });
    }
});

module.exports = router;