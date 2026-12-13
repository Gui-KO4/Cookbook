const express = require('express');
const router = express.Router();
const Category = require('../models/category_model');

router.get('/', async (req, res) => {
    try {
        res.json(await Category.getAll());
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get categories', error: err.message });
    }
});

router.get('/links', async (req, res) => {
    try {
        res.json(await Category.getLinks());
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get category links', error: err.message });
    }
});

module.exports = router;