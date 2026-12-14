const pool = require('../config/db.js');

class ShoppingList {
    static async getByUser(userId) {
        try {
            let [lists] = await pool.query(
                'SELECT lco_id_lista FROM ListaCompras WHERE lco_id_utilizador = ?',
                [userId]
            );
            let listId;

            if (lists.length === 0) {
                const [result] = await pool.query(
                    'INSERT INTO ListaCompras (lco_id_utilizador) VALUES (?)',
                    [userId]
                );
                listId = result.insertId;
            } else {
                listId = lists[0].lco_id_lista;
            }

            const [items] = await pool.query(`
                SELECT ci.cit_id_item AS id,
                       i.ing_nome AS name,
                       ci.cit_quantidade AS quantity,
                       ci.cit_check_comprado AS isChecked
                FROM ComprasItems ci
                JOIN Ingrediente i ON ci.cit_id_ingrediente = i.ing_id_ingrediente
                WHERE ci.cit_id_lista = ?
            `, [listId]);

            return items;
        } catch (err) {
            throw new Error('Failed to fetch shopping list: ' + err.message);
        }
    }

    static async getOrCreateListId(userId) {
        const [lists] = await pool.query(
            'SELECT lco_id_lista FROM ListaCompras WHERE lco_id_utilizador = ?',
            [userId]
        );
        if (lists.length > 0) return lists[0].lco_id_lista;

        const [result] = await pool.query(
            'INSERT INTO ListaCompras (lco_id_utilizador) VALUES (?)',
            [userId]
        );
        return result.insertId;
    }

    static async addItem(userId, ingredientId, quantity) {
        try {
            const listId = await this.getOrCreateListId(userId);

            const [existing] = await pool.query(
                'SELECT cit_id_item FROM ComprasItems WHERE cit_id_lista = ? AND cit_id_ingrediente = ?',
                [listId, ingredientId]
            );

            if (existing.length > 0) {
                await pool.query(
                    'UPDATE ComprasItems SET cit_quantidade = cit_quantidade + ?, cit_check_comprado = FALSE WHERE cit_id_item = ?',
                    [quantity, existing[0].cit_id_item]
                );
                return { id_item: existing[0].cit_id_item, message: 'Item quantity updated' };
            }

            const [result] = await pool.query(
                `INSERT INTO ComprasItems (cit_id_lista, cit_id_ingrediente, cit_quantidade, cit_check_comprado)
                VALUES (?, ?, ?, FALSE)`,
                [listId, ingredientId, quantity]
            );
            return { id_item: result.insertId, message: 'Item added' };
        } catch (err) {
            throw new Error('Failed to add shopping item: ' + err.message);
        }
    }

    static async updateItem(itemId, { quantidade, check_comprado }) {
        try {
            let fields = [];
            let values = [];

            if (quantidade !== undefined) {
                fields.push('cit_quantidade = ?');
                values.push(quantidade);
            }
            if (check_comprado !== undefined) {
                fields.push('cit_check_comprado = ?');
                values.push(check_comprado);
            }

            if (fields.length === 0) return { message: 'Nothing to update' };

            values.push(itemId);
            const [result] = await pool.query(
                `UPDATE ComprasItems SET ${fields.join(', ')} WHERE cit_id_item = ?`,
                values
            );

            if (result.affectedRows === 0) return null;

            return { message: 'Item updated successfully' };
        } catch (err) {
            throw new Error('Failed to update item: ' + err.message);
        }
    }

    static async deleteItem(itemId) {
        try {
            const [result] = await pool.query(
                'DELETE FROM ComprasItems WHERE cit_id_item = ?',
                [itemId]
            );

            if (result.affectedRows === 0) return null;

            return { message: 'Item deleted' };
        } catch (err) {
            throw new Error('Failed to delete item: ' + err.message);
        }
    }

    static async clearList(userId) {
        try {
            const [lists] = await pool.query(
                'SELECT lco_id_lista FROM ListaCompras WHERE lco_id_utilizador = ?',
                [userId]
            );
            if (lists.length === 0) return { message: 'No list found' };

            const listId = lists[0].lco_id_lista;

            await pool.query('DELETE FROM ComprasItems WHERE cit_id_lista = ?', [listId]);

            return { message: 'Shopping list cleared successfully' };
        } catch (err) {
            throw new Error('Failed to clear shopping list: ' + err.message);
        }
    }
}

module.exports = ShoppingList;