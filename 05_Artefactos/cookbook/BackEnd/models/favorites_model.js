const pool = require('../config/db');

class Favorite {
    static async getByUser(userId) {
        const [favorites] = await pool.query(
            `SELECT v.*, f.fav_data_added
             FROM Favoritos f
             INNER JOIN vw_receitas_com_autor v ON f.fav_id_receita = v.rec_id_receita
             WHERE f.fav_id_utilizador = ?
             ORDER BY f.fav_data_added DESC`,
            [userId]
        );
        return favorites;
    }

    static async isFavorite(userId, recipeId) {
        const [rows] = await pool.query(
            'SELECT 1 FROM Favoritos WHERE fav_id_utilizador = ? AND fav_id_receita = ?',
            [userId, recipeId]
        );
        return rows.length > 0;
    }

    static async add(userId, recipeId) {
        await pool.query(
            'INSERT INTO Favoritos (fav_id_utilizador, fav_id_receita) VALUES (?, ?)',
            [userId, recipeId]
        );
        return { fav_id_utilizador: Number(userId), fav_id_receita: Number(recipeId) };
    }

    static async remove(userId, recipeId) {
        const [result] = await pool.query(
            'DELETE FROM Favoritos WHERE fav_id_utilizador = ? AND fav_id_receita = ?',
            [userId, recipeId]
        );
        return result.affectedRows > 0;
    }

    static async getByUserWithRating(userId) {
        const [favorites] = await pool.query(
            `SELECT v.*, f.fav_data_added,
                COALESCE(
                    (SELECT ROUND(AVG(a.ava_classificacao), 1)
                     FROM Avaliacoes a
                     WHERE a.ava_id_receita = v.rec_id_receita),
                    0
                ) AS media
             FROM Favoritos f
             INNER JOIN vw_receitas_com_autor v ON f.fav_id_receita = v.rec_id_receita
             WHERE f.fav_id_utilizador = ?
             ORDER BY f.fav_data_added DESC`,
            [userId]
        );
        return favorites;
    }
}

module.exports = Favorite;