const bcrypt = require('bcryptjs');
const pool = require('../config/db.js');
const saltRounds = 11;

class User {
    // User constructor
    constructor(id, username, password, email) {
        this.id = id;
        this.username = username;
        this.password = password;
        this.email = email;
    }
   async register() {
        if (!this.username || !this.password || !this.email) {
            return { status: 400, result: { msg: 'Por favor escreva um username, palava-passe e email' } };
        }
        try {
            const hashedPassword = await bcrypt.hash(this.password, saltRounds);
            const [result] = await pool.query(
                'INSERT INTO utilizador (username, password_hash, email) VALUES (?, ?, ?)',
                [this.username, hashedPassword, this.email]
            );
            return { status: 201, result: { msg: 'User registado com sucesso', userId: result.insertId } };
        } catch (err) {
            console.log(err);
            return { status: 500, result: err };
        }
    }
      async login() {
        if (!this.username || !this.password) {
            return { status: 400, result: { msg: 'Por favor escreva um username e palavra passe validos' } };
        }
        try {
            const [dbutilizador] = await pool.query('SELECT * FROM utilizador WHERE username=?', [this.username]);
            if (!dbutilizador.length) {
                return { status: 404, result: { msg: 'User não encontrado' } };
            }
            const user = dbutilizador[0];
            const match = await bcrypt.compare(this.password, user.password_hash);
            if (match) {
                return { status: 200, result: { msg: 'Login feito com sucesso', user: {id_utilizador: user.id_utilizador, username: user.username, email: user.email} } };
            } else {
                return { status: 401, result: { msg: 'Palavra-passe invalida' } };
            }
            
        } catch (err) {
            console.log(err);
            return { status: 500, result: err };
        }
    }
     static async checkExistence(username, email) {
        try {
            const [dbutilizador] = await pool.query(
                'SELECT * FROM utilizador WHERE username=? OR email=?',
                [username, email]
            );
            return dbutilizador.length > 0;
        } catch (err) {
            console.error('Error checking user existence:', err);
            return false;
        }
    }
}
module.exports = User;