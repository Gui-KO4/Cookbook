const express = require('express');
const router = express.Router();
const Step = require('../models/steps_model');

router.get('/', (req, res) => {
    res.status(400).json({ msg: 'Recipe ID is required' });
});

// Get all steps for a recipe (ordered)
router.get('/:recipeId', async (req, res) => {
    const { recipeId } = req.params;
    if (isNaN(recipeId)) {
        return res.status(400).json({ msg: 'Invalid recipe ID' });
    }

    try {
        const steps = await Step.getByRecipe(recipeId);
        res.json(steps);
    } catch (err) {
        res.status(500).json({ msg: 'Failed to get recipe steps', error: err.message });
    }
});

// Create a step for a recipe
router.post('/', async (req, res) => {
    const { pso_id_receita, pso_ordem, pso_instrucoes, pso_duracao_min } = req.body;

    if (
        !pso_id_receita || isNaN(pso_id_receita) ||
        pso_ordem === undefined || isNaN(pso_ordem) || Number(pso_ordem) <= 0 ||
        typeof pso_instrucoes !== 'string' || !pso_instrucoes.trim()
    ) {
        return res.status(400).json({
            msg: 'Valid pso_id_receita, pso_ordem (> 0), and pso_instrucoes are required'
        });
    }

    if (
        pso_duracao_min !== undefined &&
        pso_duracao_min !== null &&
        pso_duracao_min !== '' &&
        (isNaN(pso_duracao_min) || Number(pso_duracao_min) < 0)
    ) {
        return res.status(400).json({ msg: 'pso_duracao_min must be a number >= 0 or null' });
    }

    try {
        const insertId = await Step.create(req.body);
        const created = await Step.getById(insertId);
        res.status(201).json(created);
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') {
            return res.status(409).json({ msg: 'A step with this order already exists for this recipe' });
        }
        if (err.code === 'ER_NO_REFERENCED_ROW_2') {
            return res.status(400).json({ msg: 'Recipe (pso_id_receita) does not exist' });
        }
        res.status(500).json({ msg: 'Failed to create step', error: err.message });
    }
});

// Update a step
router.patch('/:stepId', async (req, res) => {
    const { stepId } = req.params;
    const { pso_ordem, pso_instrucoes, pso_duracao_min } = req.body;

    if (isNaN(stepId)) {
        return res.status(400).json({ msg: 'Invalid step ID' });
    }
    if (pso_ordem !== undefined && (isNaN(pso_ordem) || Number(pso_ordem) <= 0)) {
        return res.status(400).json({ msg: 'pso_ordem must be a number > 0' });
    }
    if (pso_instrucoes !== undefined && (typeof pso_instrucoes !== 'string' || !pso_instrucoes.trim())) {
        return res.status(400).json({ msg: 'pso_instrucoes must be a non-empty string' });
    }
    if (
        pso_duracao_min !== undefined &&
        pso_duracao_min !== null &&
        pso_duracao_min !== '' &&
        (isNaN(pso_duracao_min) || Number(pso_duracao_min) < 0)
    ) {
        return res.status(400).json({ msg: 'pso_duracao_min must be a number >= 0 or null' });
    }

    try {
        const updated = await Step.update(stepId, req.body);
        if (updated === null) {
            return res.status(400).json({ msg: 'No valid fields provided to update' });
        }
        if (!updated) {
            return res.status(404).json({ msg: 'Step not found' });
        }
        const step = await Step.getById(stepId);
        res.json(step);
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') {
            return res.status(409).json({ msg: 'A step with this order already exists for this recipe' });
        }
        res.status(500).json({ msg: 'Failed to update step', error: err.message });
    }
});

// Delete a step
router.delete('/:stepId', async (req, res) => {
    const { stepId } = req.params;
    if (isNaN(stepId)) {
        return res.status(400).json({ msg: 'Invalid step ID' });
    }

    try {
        const deleted = await Step.delete(stepId);
        if (!deleted) {
            return res.status(404).json({ msg: 'Step not found' });
        }
        res.json({ msg: 'Step deleted successfully' });
    } catch (err) {
        res.status(500).json({ msg: 'Failed to delete step', error: err.message });
    }
});

module.exports = router;