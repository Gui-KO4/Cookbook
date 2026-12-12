const express = require('express');
const router = express.Router();
const User = require('../models/user_model');
const jwt = require('jsonwebtoken');
const auth = require('../middleware/auth');
// Register a new user
router.post('/register', async (req, res) => {
    try {
        const { username, email, password } = req.body;
        const exists = await User.checkExistence(username, email);
        if (exists) {
            return res.status(400).json({ msg: 'O user já existe' });
        }
        const user = new User(null, username, password, email);
        const result = await user.register();
        res.status(result.status).json(result.result);
    } catch (err) {
        res.status(500).json({ msg: 'Registo falhou', error: err });
    }
});

// Login a user
router.post('/login', async (req, res) => {
    try {
        const { username, password } = req.body;
        const user = new User(null, username, password, null);
        const result = await user.login();
        if (result.status === 200) {
            const token = jwt.sign(
                {
                    userId: result.result.user.id_utilizador,
                    username: result.result.user.username
                },
                process.env.JWT_SECRET,
                { expiresIn: '14d' }
            );
            return res.status(200).json({
                msg: result.result.msg,
                user: result.result.user,
                token: token
            });
        }

        res.status(result.status).json(result.result);
    } catch (err) {
        console.log(err);
        res.status(500).json({ msg: 'Login falhou' });
    }
});
module.exports = router;