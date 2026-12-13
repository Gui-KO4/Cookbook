const pool = require('../config/db');

class Step {
    static async getByRecipe(recipeId) {
        const [steps] = await pool.query(
            `SELECT pso_id_passo, pso_id_receita, pso_ordem, pso_instrucoes, pso_duracao_min
             FROM Passo
             WHERE pso_id_receita = ?
             ORDER BY pso_ordem ASC`,
            [recipeId]
        );
        return steps;
    }

    static async getById(stepId) {
        const [steps] = await pool.query(
            'SELECT * FROM Passo WHERE pso_id_passo = ?',
            [stepId]
        );
        return steps[0] || null;
    }

    static async create({
        pso_id_receita,
        pso_ordem,
        pso_instrucoes,
        pso_duracao_min = null
    }) {
        const cleanInstrucoes = pso_instrucoes.trim();
        const duration =
            pso_duracao_min !== undefined && pso_duracao_min !== ''
                ? pso_duracao_min
                : null;

        const [result] = await pool.query(
            `INSERT INTO Passo (pso_id_receita, pso_ordem, pso_instrucoes, pso_duracao_min)
             VALUES (?, ?, ?, ?)`,
            [pso_id_receita, pso_ordem, cleanInstrucoes, duration]
        );
        return result.insertId;
    }

    static async update(stepId, data) {
        const fields = [];
        const values = [];

        if (data.pso_ordem !== undefined) {
            fields.push('pso_ordem = ?');
            values.push(data.pso_ordem);
        }
        if (data.pso_instrucoes !== undefined) {
            fields.push('pso_instrucoes = ?');
            values.push(data.pso_instrucoes.trim());
        }
        if (data.pso_duracao_min !== undefined) {
            fields.push('pso_duracao_min = ?');
            values.push(data.pso_duracao_min === '' ? null : data.pso_duracao_min);
        }

        if (fields.length === 0) return null;

        values.push(stepId);
        const [result] = await pool.query(
            `UPDATE Passo SET ${fields.join(', ')} WHERE pso_id_passo = ?`,
            values
        );
        return result.affectedRows > 0;
    }

    static async delete(stepId) {
        const [result] = await pool.query(
            'DELETE FROM Passo WHERE pso_id_passo = ?',
            [stepId]
        );
        return result.affectedRows > 0;
    }
}

module.exports = Step;