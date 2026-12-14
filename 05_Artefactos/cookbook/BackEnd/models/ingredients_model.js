const pool = require('../config/db.js');

class Ingredient {
    static async getAll() {
        const [ingredients] = await pool.query(
            'SELECT ing_id_ingrediente AS id, ing_nome AS name FROM Ingrediente'
        );
        return ingredients;
    }

    static async getById(id) {
        const [rows] = await pool.query(
            'SELECT ing_id_ingrediente AS id, ing_nome AS name FROM Ingrediente WHERE ing_id_ingrediente = ?',
            [id]
        );
        return rows[0] || null;
    }

    static async create(name) {
        const [result] = await pool.query(
            'INSERT INTO Ingrediente (ing_nome) VALUES (?)',
            [name.trim()]
        );
        return { id: result.insertId, name: name.trim() };
    }

    static async update(id, name) {
        const [result] = await pool.query(
            'UPDATE Ingrediente SET ing_nome = ? WHERE ing_id_ingrediente = ?',
            [name.trim(), id]
        );
        if (result.affectedRows === 0) return null;
        return { id: Number(id), name: name.trim() };
    }
}

module.exports = Ingredient;