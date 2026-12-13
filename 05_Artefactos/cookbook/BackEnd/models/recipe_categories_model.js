const pool = require('../config/db');

class RecipeCategory {
    static async getByRecipe(recipeId) {
        const [rows] = await pool.query(
            `SELECT rc.rca_id_receita,
                    rc.rca_id_categoria,
                    c.cat_nome
             FROM Receita_Categoria rc
             INNER JOIN Categoria c ON rc.rca_id_categoria = c.cat_id_categoria
             WHERE rc.rca_id_receita = ?
             ORDER BY c.cat_nome ASC`,
            [recipeId]
        );
        return rows;
    }

    static async getPublicRecipesByCategory(categoryId) {
        const [rows] = await pool.query(
            `SELECT v.*
             FROM Receita_Categoria rc
             INNER JOIN vw_receitas_com_autor v ON rc.rca_id_receita = v.rec_id_receita
             WHERE rc.rca_id_categoria = ? AND v.rec_visibilidade = 'Publico'
             ORDER BY v.rec_data_criacao DESC`,
            [categoryId]
        );
        return rows;
    }

    static async add(recipeId, categoryId) {
        await pool.query(
            'INSERT INTO Receita_Categoria (rca_id_receita, rca_id_categoria) VALUES (?, ?)',
            [recipeId, categoryId]
        );
        return {
            rca_id_receita: Number(recipeId),
            rca_id_categoria: Number(categoryId)
        };
    }

    static async remove(recipeId, categoryId) {
        const [result] = await pool.query(
            'DELETE FROM Receita_Categoria WHERE rca_id_receita = ? AND rca_id_categoria = ?',
            [recipeId, categoryId]
        );
        return result.affectedRows > 0;
    }
}

module.exports = RecipeCategory;