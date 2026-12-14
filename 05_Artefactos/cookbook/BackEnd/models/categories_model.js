const pool = require('../config/db');

class Category {
    static async getAll() {
        const [categories] = await pool.query(
            'SELECT cat_id_categoria, cat_nome FROM Categoria ORDER BY cat_nome ASC'
        );
        return categories;
    }

    static async getById(id) {
        const [rows] = await pool.query(
            'SELECT cat_id_categoria, cat_nome FROM Categoria WHERE cat_id_categoria = ?',
            [id]
        );
        return rows[0] || null;
    }

    static async create(nome) {
        const cleanNome = nome.trim();
        const [result] = await pool.query(
            'INSERT INTO Categoria (cat_nome) VALUES (?)',
            [cleanNome]
        );
        return { cat_id_categoria: result.insertId, cat_nome: cleanNome };
    }

    static async update(id, nome) {
        const cleanNome = nome.trim();
        const [result] = await pool.query(
            'UPDATE Categoria SET cat_nome = ? WHERE cat_id_categoria = ?',
            [cleanNome, id]
        );
        if (result.affectedRows === 0) return null;
        return { cat_id_categoria: Number(id), cat_nome: cleanNome };
    }

    static async delete(id) {
        const [result] = await pool.query(
            'DELETE FROM Categoria WHERE cat_id_categoria = ?',
            [id]
        );
        return result.affectedRows > 0;
    }
}

module.exports = Category;