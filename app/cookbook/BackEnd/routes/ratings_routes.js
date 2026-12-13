const express = require('express');
const router = express.Router();
const Rating = require('../models/ratings_model');
const auth = require('../middleware/auth');

router.use(auth);

router.get('/', (req, res) => {
    res.status(400).json({ msg: 'Recipe ID is required' });
});

// Obter a classificação de um utilizador específico numa receita
router.get('/:recipeId/user/:userId', async (req, res) => {
    const { recipeId, userId } = req.params;
    if (isNaN(recipeId) || isNaN(userId)) {
        return res.status(400).json({ msg: 'Invalid recipe ID or user ID' });
    }
    if (Number(userId) !== req.user.userId && !req.user.isAdmin) {
        return res.status(403).json({ msg: 'Sem permissão' });
    }

    try {
        const rating = await Rating.getUserRating(Number(userId), recipeId);
        res.json({ avaliacao: rating });
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get user rating', error: err.message });
    }
});

// Obter média, total e lista de classificações de uma receita
router.get('/:recipeId', async (req, res) => {
    const { recipeId } = req.params;
    if (isNaN(recipeId)) {
        return res.status(400).json({ msg: 'Invalid recipe ID' });
    }

    try {
        const data = await Rating.getByRecipe(recipeId);
        res.json(data);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get recipe ratings', error: err.message });
    }
});

// Criar ou atualizar a classificação de uma receita (1 a 5)
router.post('/', async (req, res) => {
    const { ava_id_receita, ava_classificacao } = req.body;
    const score = Number(ava_classificacao);

    if (
        !ava_id_receita || isNaN(ava_id_receita) ||
        typeof ava_classificacao === 'boolean' ||
        !Number.isInteger(score) || score < 1 || score > 5
    ) {
        return res.status(400).json({
            msg: 'Valid ava_id_receita and integer ava_classificacao (1-5) are required'
        });
    }

    try {
        const rating = await Rating.upsert(req.user.userId, ava_id_receita, score);
        res.status(201).json(rating);
    } catch (err) {
        if (err.code === 'ER_NO_REFERENCED_ROW_2') {
            return res.status(400).json({ msg: 'User or recipe does not exist' });
        }
        res.status(500).json({ msg: 'Failed to save rating', error: err.message });
    }
});

// Remover a classificação de um utilizador numa receita
router.delete('/:recipeId/user/:userId', async (req, res) => {
    const { recipeId, userId } = req.params;
    if (isNaN(recipeId) || isNaN(userId)) {
        return res.status(400).json({ msg: 'Invalid recipe ID or user ID' });
    }
    if (Number(userId) !== req.user.userId && !req.user.isAdmin) {
        return res.status(403).json({ msg: 'Sem permissão' });
    }

    try {
        const removed = await Rating.remove(Number(userId), recipeId);
        if (!removed) {
            return res.status(404).json({ msg: 'Rating not found' });
        }
        res.json({ msg: 'Rating removed successfully' });
    } catch (err) {
        res.status(500).json({ msg: 'Failed to remove rating', error: err.message });
    }
});

module.exports = router;