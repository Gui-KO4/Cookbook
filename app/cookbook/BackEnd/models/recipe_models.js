const pool = require('../config/db');

class Recipe {
    static async getAll() {
        const [recipes] = await pool.query('SELECT * FROM Receitas');
        return recipes;
    }

    static async getAllPublic() {
        const [recipes] = await pool.query("SELECT * FROM Receitas WHERE rec_visibilidade = 'Publico'");
        return recipes;
    }

    static async getAllByUser(userId) {
        const [recipes] = await pool.query('SELECT * FROM Receitas WHERE rec_id_autor = ?', [userId]);
        return recipes;
    }

    static async getNewRecipesCount() {
        const [result] = await pool.query('SELECT COUNT(*) AS AmountOfNewRecipes FROM vw_receitas_ultima_semana');
        return result[0].AmountOfNewRecipes;
    }

    static async getById(recipeId) {
        const [recipes] = await pool.query(
            'SELECT * FROM vw_receitas_com_autor WHERE rec_id_receita = ?',
            [recipeId]
        );
        return recipes[0] || null;
    }

    static async getAllPublicWithUsername() {
        const [recipes] = await pool.query("SELECT * FROM vw_receitas_com_autor WHERE rec_visibilidade = 'Publico'");
        return recipes;
    }

    static async create({
        rec_id_autor,
        rec_titulo,
        rec_descricao = null,
        rec_tempo_preparacao,
        rec_tempo_forno = 0,
        rec_dificuldade = 'Medio',
        rec_visibilidade = 'Publico',
        rec_foto = null
    }) {
        const [result] = await pool.query(
            `INSERT INTO Receitas 
            (rec_id_autor, rec_titulo, rec_descricao, rec_tempo_preparacao, rec_tempo_forno, rec_dificuldade, rec_visibilidade, rec_foto) 
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
            [rec_id_autor, rec_titulo, rec_descricao, rec_tempo_preparacao, rec_tempo_forno, rec_dificuldade, rec_visibilidade, rec_foto]
        );
        return result.insertId;
    }

    static async update(recipeId, data) {
        const allowedFields = [
            'rec_titulo',
            'rec_descricao',
            'rec_tempo_preparacao',
            'rec_tempo_forno',
            'rec_dificuldade',
            'rec_visibilidade',
            'rec_foto'
        ];

        const fields = [];
        const values = [];

        for (const key of allowedFields) {
            if (data[key] !== undefined) {
                fields.push(`${key} = ?`);
                values.push(data[key]);
            }
        }

        if (fields.length === 0) return null;

        values.push(recipeId);
        const [result] = await pool.query(
            `UPDATE Receitas SET ${fields.join(', ')} WHERE rec_id_receita = ?`,
            values
        );
        return result.affectedRows > 0;
    }

    static async delete(recipeId) {
        const [result] = await pool.query('DELETE FROM Receitas WHERE rec_id_receita = ?', [recipeId]);
        return result.affectedRows > 0;
    }

    static async getAllByUserWithRating(userId) {
        const [recipes] = await pool.query(
            `SELECT r.*,
                COALESCE(
                    (SELECT ROUND(AVG(a.ava_classificacao), 1)
                     FROM Avaliacoes a
                     WHERE a.ava_id_receita = r.rec_id_receita),
                    0
                ) AS media
             FROM vw_receitas_com_autor r
             WHERE r.rec_id_autor = ?
             ORDER BY r.rec_data_criacao DESC`,
            [userId]
        );
        return recipes;
    }
}

module.exports = Recipe;