const pool = require('../config/db');

class Category {
    static async getAll() {
        const [rows] = await pool.query(
            'SELECT cat_id_categoria, cat_nome FROM Categoria ORDER BY cat_nome'
        );
        return rows;
    }

    static async getLinks() {
        const [rows] = await pool.query(
            'SELECT rca_id_receita, rca_id_categoria FROM Receita_Categoria'
        );
        return rows;
    }
}

module.exports = Category;