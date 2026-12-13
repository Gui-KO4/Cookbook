const pool = require('../config/db');

class Rating {
    static async getByRecipe(recipeId) {
        const [[summary]] = await pool.query(
            `SELECT
                ROUND(AVG(ava_classificacao), 1) AS media,
                COUNT(*) AS total
             FROM Avaliacoes
             WHERE ava_id_receita = ?`,
            [recipeId]
        );

        const [ratings] = await pool.query(
            `SELECT a.ava_id_avaliacao,
                    a.ava_id_utilizador,
                    u.uti_username,
                    a.ava_id_receita,
                    a.ava_classificacao,
                    a.ava_data
             FROM Avaliacoes a
             INNER JOIN Utilizador u ON a.ava_id_utilizador = u.uti_id_utilizador
             WHERE a.ava_id_receita = ?
             ORDER BY a.ava_data DESC`,
            [recipeId]
        );

        return {
            media: summary.media !== null ? Number(summary.media) : 0,
            total: Number(summary.total) || 0,
            avaliacoes: ratings
        };
    }

    static async getUserRating(userId, recipeId) {
        const [rows] = await pool.query(
            `SELECT ava_id_avaliacao,
                    ava_id_utilizador,
                    ava_id_receita,
                    ava_classificacao,
                    ava_data
             FROM Avaliacoes
             WHERE ava_id_utilizador = ? AND ava_id_receita = ?`,
            [userId, recipeId]
        );
        return rows[0] || null;
    }

    static async upsert(userId, recipeId, classificacao) {
        await pool.query(
            `INSERT INTO Avaliacoes (ava_id_utilizador, ava_id_receita, ava_classificacao)
             VALUES (?, ?, ?)
             ON DUPLICATE KEY UPDATE
                ava_classificacao = VALUES(ava_classificacao),
                ava_data = CURRENT_TIMESTAMP`,
            [userId, recipeId, classificacao]
        );
        return this.getUserRating(userId, recipeId);
    }

    static async remove(userId, recipeId) {
        const [result] = await pool.query(
            'DELETE FROM Avaliacoes WHERE ava_id_utilizador = ? AND ava_id_receita = ?',
            [userId, recipeId]
        );
        return result.affectedRows > 0;
    }
}

module.exports = Rating;