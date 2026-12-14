const express = require('express');
const router = express.Router();
const Step = require('../models/steps_model');
const Recipe = require('../models/recipe_models');
const auth = require('../middleware/auth');

router.use(auth);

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

// Create a step for a recipe (author or admin only)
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
        const recipe = await Recipe.getById(pso_id_receita);
        if (!recipe) {
            return res.status(404).json({ msg: 'Recipe not found' });
        }
        if (recipe.rec_id_autor !== req.user.userId && !req.user.isAdmin) {
            return res.status(403).json({ msg: 'Sem permissão para alterar esta receita' });
        }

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

// Update a step (author or admin only)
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
        const existingStep = await Step.getById(stepId);
        if (!existingStep) {
            return res.status(404).json({ msg: 'Step not found' });
        }

        const recipe = await Recipe.getById(existingStep.pso_id_receita);
        if (!recipe || (recipe.rec_id_autor !== req.user.userId && !req.user.isAdmin)) {
            return res.status(403).json({ msg: 'Sem permissão para alterar esta receita' });
        }

        const updated = await Step.update(stepId, req.body);
        if (updated === null) {
            return res.status(400).json({ msg: 'No valid fields provided to update' });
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

// Delete a step (author or admin only)
router.delete('/:stepId', async (req, res) => {
    const { stepId } = req.params;
    if (isNaN(stepId)) {
        return res.status(400).json({ msg: 'Invalid step ID' });
    }

    try {
        const existingStep = await Step.getById(stepId);
        if (!existingStep) {
            return res.status(404).json({ msg: 'Step not found' });
        }

        const recipe = await Recipe.getById(existingStep.pso_id_receita);
        if (!recipe || (recipe.rec_id_autor !== req.user.userId && !req.user.isAdmin)) {
            return res.status(403).json({ msg: 'Sem permissão para alterar esta receita' });
        }

        await Step.delete(stepId);
        res.json({ msg: 'Step deleted successfully' });
    } catch (err) {
        res.status(500).json({ msg: 'Failed to delete step', error: err.message });
    }
});

module.exports = router;