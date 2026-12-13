const bcrypt = require('bcryptjs');
const pool = require('../config/db.js');
const saltRounds = 11;

class User {
    constructor(id, username, password, email, foto = null, bio = null) {
        this.id = id;
        this.username = username;
        this.password = password;
        this.email = email;
        this.foto = foto;
        this.bio = bio;
    }

    async register() {
        const cleanUsername = typeof this.username === 'string' ? this.username.trim() : '';
        const cleanEmail = typeof this.email === 'string' ? this.email.trim() : '';
        const cleanFoto = typeof this.foto === 'string' ? this.foto.trim() || null : null;
        const cleanBio = typeof this.bio === 'string' ? this.bio.trim() || null : null;

        if (!cleanUsername || !this.password || !cleanEmail) {
            return {
                status: 400,
                result: { msg: 'Por favor escreva um username, palavra-passe e email' }
            };
        }

        try {
            const hashedPassword = await bcrypt.hash(this.password, saltRounds);
            const [result] = await pool.query(
                `INSERT INTO Utilizador (uti_username, uti_email, uti_password_hash, uti_foto, uti_bio)
                 VALUES (?, ?, ?, ?, ?)`,
                [cleanUsername, cleanEmail, hashedPassword, cleanFoto, cleanBio]
            );
            return {
                status: 201,
                result: {
                    msg: 'User registado com sucesso',
                    uti_id_utilizador: result.insertId
                }
            };
        } catch (err) {
            if (err.code === 'ER_DUP_ENTRY') {
                return { status: 409, result: { msg: 'O username ou email já existe' } };
            }
            console.error(err);
            return { status: 500, result: { msg: 'Erro ao registar utilizador', error: err.message } };
        }
    }

    async login() {
        const cleanUsername = typeof this.username === 'string' ? this.username.trim() : '';

        if (!cleanUsername || !this.password) {
            return {
                status: 400,
                result: { msg: 'Por favor escreva um username e palavra-passe válidos' }
            };
        }

        try {
            const [dbutilizador] = await pool.query(
                `SELECT uti_id_utilizador,
                        uti_username,
                        uti_email,
                        uti_password_hash,
                        uti_foto,
                        uti_bio,
                        uti_admin_check,
                        uti_data_registo
                 FROM Utilizador
                 WHERE uti_username = ?`,
                [cleanUsername]
            );

            if (!dbutilizador.length) {
                return { status: 404, result: { msg: 'User não encontrado' } };
            }

            const user = dbutilizador[0];
            const match = await bcrypt.compare(this.password, user.uti_password_hash);

            if (match) {
                return {
                    status: 200,
                    result: {
                        msg: 'Login feito com sucesso',
                        user: {
                            uti_id_utilizador: user.uti_id_utilizador,
                            uti_username: user.uti_username,
                            uti_email: user.uti_email,
                            uti_foto: user.uti_foto,
                            uti_bio: user.uti_bio,
                            uti_admin_check: Boolean(user.uti_admin_check),
                            uti_data_registo: user.uti_data_registo
                        }
                    }
                };
            }

            return { status: 401, result: { msg: 'Palavra-passe inválida' } };
        } catch (err) {
            console.error(err);
            return { status: 500, result: { msg: 'Erro ao fazer login', error: err.message } };
        }
    }

    static async checkExistence(username, email) {
        try {
            const [dbutilizador] = await pool.query(
                'SELECT uti_id_utilizador FROM Utilizador WHERE uti_username = ? OR uti_email = ?',
                [username, email]
            );
            return dbutilizador.length > 0;
        } catch (err) {
            console.error('Error checking user existence:', err);
            throw err;
        }
    }

    static async findProfile(id) {
        const [rows] = await pool.query(
            `SELECT uti_id_utilizador, uti_username, uti_foto, uti_bio
             FROM Utilizador
             WHERE uti_id_utilizador = ?`,
            [id]
        );
        return rows[0];
    }
    static async updateBio(id, bio) {
    const [result] = await pool.query(
        'UPDATE Utilizador SET uti_bio = ? WHERE uti_id_utilizador = ?',
        [bio, id]
    );
    return result.affectedRows > 0;
}
static async findFavorites(id) {
    const [rows] = await pool.query(
        `SELECT r.*
         FROM Receitas r
         INNER JOIN Favoritos f ON f.fav_id_receita = r.rec_id_receita
         WHERE f.fav_id_utilizador = ?
           AND (r.rec_visibilidade = 'Publico' OR r.rec_id_autor = f.fav_id_utilizador)
         ORDER BY f.fav_data_added DESC`,
        [id]
    );
    return rows;
}
static async findPublicRecipes(id) {
    const [rows] = await pool.query(
        `SELECT * FROM Receitas
         WHERE rec_id_autor = ? AND rec_visibilidade = 'Publico'
         ORDER BY rec_data_criacao DESC`,
        [id]
    );
    return rows;
}
}

module.exports = User;