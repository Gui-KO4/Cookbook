const express = require('express');
const router = express.Router();
const Favorite = require('../models/favorites_model');
const auth = require('../middleware/auth');

router.use(auth);

router.get('/', (req, res) => {
    res.status(400).json({ msg: 'User ID is required' });
});

// Favorites by user, including average rating
router.get('/with-rating/:userId', async (req, res) => {
    const { userId } = req.params;
    if (isNaN(userId)) {
        return res.status(400).json({ msg: 'Invalid user ID' });
    }
    if (Number(userId) !== req.user.userId && !req.user.isAdmin) {
        return res.status(403).json({ msg: 'Sem permissão' });
    }

    try {
        const favorites = await Favorite.getByUserWithRating(Number(userId));
        res.json(favorites);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get favorites', error: err.message });
    }
});

// Get all favorite recipes for a user
router.get('/:userId', async (req, res) => {
    const { userId } = req.params;
    if (isNaN(userId)) {
        return res.status(400).json({ msg: 'Invalid user ID' });
    }
    if (Number(userId) !== req.user.userId && !req.user.isAdmin) {
        return res.status(403).json({ msg: 'Sem permissão' });
    }

    try {
        const favorites = await Favorite.getByUser(Number(userId));
        res.json(favorites);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get favorites', error: err.message });
    }
});

// Check if a specific recipe is favorited by a user
router.get('/:userId/:recipeId', async (req, res) => {
    const { userId, recipeId } = req.params;
    if (isNaN(userId) || isNaN(recipeId)) {
        return res.status(400).json({ msg: 'Invalid user ID or recipe ID' });
    }
    if (Number(userId) !== req.user.userId && !req.user.isAdmin) {
        return res.status(403).json({ msg: 'Sem permissão' });
    }

    try {
        const isFavorite = await Favorite.isFavorite(Number(userId), recipeId);
        res.json({ isFavorite });
    } catch (err) {
        res.status(500).json({ msg: 'Failed to check favorite', error: err.message });
    }
});

// Add recipe to favorites
router.post('/', async (req, res) => {
    const { fav_id_receita } = req.body;
    if (!fav_id_receita || isNaN(fav_id_receita)) {
        return res.status(400).json({ msg: 'Valid fav_id_receita is required' });
    }

    try {
        const favorite = await Favorite.add(req.user.userId, fav_id_receita);
        res.status(201).json(favorite);
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') {
            return res.status(409).json({ msg: 'Recipe is already in favorites' });
        }
        if (err.code === 'ER_NO_REFERENCED_ROW_2') {
            return res.status(400).json({ msg: 'User or recipe does not exist' });
        }
        res.status(500).json({ msg: 'Failed to add favorite', error: err.message });
    }
});

// Remove recipe from favorites
router.delete('/:userId/:recipeId', async (req, res) => {
    const { userId, recipeId } = req.params;
    if (isNaN(userId) || isNaN(recipeId)) {
        return res.status(400).json({ msg: 'Invalid user ID or recipe ID' });
    }
    if (Number(userId) !== req.user.userId && !req.user.isAdmin) {
        return res.status(403).json({ msg: 'Sem permissão' });
    }

    try {
        const removed = await Favorite.remove(Number(userId), recipeId);
        if (!removed) {
            return res.status(404).json({ msg: 'Favorite not found' });
        }
        res.json({ msg: 'Removed from favorites' });
    } catch (err) {
        res.status(500).json({ msg: 'Failed to remove favorite', error: err.message });
    }
});

module.exports = router;