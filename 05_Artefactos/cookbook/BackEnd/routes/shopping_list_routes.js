const express = require('express');
const ShoppingList = require('../models/shopping_list_model');
const auth = require('../middleware/auth');

const router = express.Router();

router.use(auth);

const handleError = (res, err) => res.status(500).json({ error: err.message });

router.get('/:userId', async (req, res) => {
    const { userId } = req.params;
    if (isNaN(userId)) {
        return res.status(400).json({ error: 'Invalid user ID' });
    }
    if (Number(userId) !== req.user.userId && !req.user.isAdmin) {
        return res.status(403).json({ error: 'Sem permissão' });
    }

    try {
        res.json(await ShoppingList.getByUser(Number(userId)));
    } catch (err) {
        handleError(res, err);
    }
});

router.post('/', async (req, res) => {
    try {
        const { id_ingrediente, quantidade } = req.body;
        if (!id_ingrediente || !(quantidade > 0)) {
            return res.status(400).json({ error: 'Invalid payload' });
        }
        const result = await ShoppingList.addItem(req.user.userId, id_ingrediente, quantidade);
        res.status(201).json(result);
    } catch (err) {
        handleError(res, err);
    }
});

router.delete('/clear/:userId', async (req, res) => {
    const { userId } = req.params;
    if (isNaN(userId)) {
        return res.status(400).json({ error: 'Invalid user ID' });
    }
    if (Number(userId) !== req.user.userId && !req.user.isAdmin) {
        return res.status(403).json({ error: 'Sem permissão' });
    }

    try {
        res.json(await ShoppingList.clearList(Number(userId)));
    } catch (err) {
        handleError(res, err);
    }
});

router.patch('/:itemId', async (req, res) => {
    if (isNaN(req.params.itemId)) {
        return res.status(400).json({ error: 'Invalid item ID' });
    }

    try {
        const { quantidade, check_comprado } = req.body;
        const result = await ShoppingList.updateItem(req.params.itemId, { quantidade, check_comprado });

        if (!result) {
            return res.status(404).json({ error: 'Item not found' });
        }

        res.json(result);
    } catch (err) {
        handleError(res, err);
    }
});

router.delete('/:itemId', async (req, res) => {
    if (isNaN(req.params.itemId)) {
        return res.status(400).json({ error: 'Invalid item ID' });
    }

    try {
        const result = await ShoppingList.deleteItem(req.params.itemId);

        if (!result) {
            return res.status(404).json({ error: 'Item not found' });
        }

        res.json(result);
    } catch (err) {
        handleError(res, err);
    }
});

module.exports = router;