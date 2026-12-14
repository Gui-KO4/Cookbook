const pool = require('../config/db');

class RecipeIngredient {
    static async getByRecipe(recipeId) {
        const [rows] = await pool.query(
            `SELECT li.lst_id_receita,
                    li.lst_id_ingrediente,
                    i.ing_nome,
                    li.lst_quantidade,
                    li.lst_unidade,
                    li.lst_nota
             FROM ListaIngredientes li
             INNER JOIN Ingrediente i ON li.lst_id_ingrediente = i.ing_id_ingrediente
             WHERE li.lst_id_receita = ?
             ORDER BY i.ing_nome ASC`,
            [recipeId]
        );
        return rows;
    }

    static async add({
        lst_id_receita,
        lst_id_ingrediente,
        lst_quantidade,
        lst_unidade,
        lst_nota = null
    }) {
        const cleanUnidade = lst_unidade.trim();
        const cleanNota = typeof lst_nota === 'string' ? lst_nota.trim() || null : null;

        await pool.query(
            `INSERT INTO ListaIngredientes
            (lst_id_receita, lst_id_ingrediente, lst_quantidade, lst_unidade, lst_nota)
            VALUES (?, ?, ?, ?, ?)`,
            [lst_id_receita, lst_id_ingrediente, lst_quantidade, cleanUnidade, cleanNota]
        );

        return {
            lst_id_receita: Number(lst_id_receita),
            lst_id_ingrediente: Number(lst_id_ingrediente),
            lst_quantidade: Number(lst_quantidade),
            lst_unidade: cleanUnidade,
            lst_nota: cleanNota
        };
    }

    static async update(recipeId, ingredientId, data) {
        const fields = [];
        const values = [];

        if (data.lst_quantidade !== undefined) {
            fields.push('lst_quantidade = ?');
            values.push(data.lst_quantidade);
        }
        if (data.lst_unidade !== undefined) {
            fields.push('lst_unidade = ?');
            values.push(data.lst_unidade.trim());
        }
        if (data.lst_nota !== undefined) {
            fields.push('lst_nota = ?');
            values.push(typeof data.lst_nota === 'string' ? data.lst_nota.trim() || null : null);
        }

        if (fields.length === 0) return null;

        values.push(recipeId, ingredientId);
        const [result] = await pool.query(
            `UPDATE ListaIngredientes
             SET ${fields.join(', ')}
             WHERE lst_id_receita = ? AND lst_id_ingrediente = ?`,
            values
        );
        return result.affectedRows > 0;
    }

    static async remove(recipeId, ingredientId) {
        const [result] = await pool.query(
            'DELETE FROM ListaIngredientes WHERE lst_id_receita = ? AND lst_id_ingrediente = ?',
            [recipeId, ingredientId]
        );
        return result.affectedRows > 0;
    }
}

module.exports = RecipeIngredient;