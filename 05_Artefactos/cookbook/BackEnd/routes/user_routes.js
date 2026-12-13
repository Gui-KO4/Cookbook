const express = require('express');
const router = express.Router();
const User = require('../models/user_model');
const jwt = require('jsonwebtoken');
const auth = require('../middleware/auth');

// Register a new user
router.post('/register', async (req, res) => {
    try {
        const { username, email, password, foto, bio } = req.body;

        if (!username || !email || !password) {
            return res.status(400).json({
                msg: 'Por favor escreva um username, palavra-passe e email'
            });
        }

        const exists = await User.checkExistence(username.trim(), email.trim());
        if (exists) {
            return res.status(409).json({ msg: 'O user já existe' });
        }

        const user = new User(null, username, password, email, foto, bio);
        const result = await user.register();
        res.status(result.status).json(result.result);
    } catch (err) {
        console.error(err);
        res.status(500).json({ msg: 'Registo falhou', error: err.message });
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
                    userId: result.result.user.uti_id_utilizador,
                    username: result.result.user.uti_username,
                    isAdmin: result.result.user.uti_admin_check
                },
                process.env.JWT_SECRET,
                { expiresIn: '1d' }
            );
            return res.status(200).json({
                msg: result.result.msg,
                user: result.result.user,
                token
            });
        }

        res.status(result.status).json(result.result);
    } catch (err) {
        console.error(err);
        res.status(500).json({ msg: 'Login falhou', error: err.message });
    }
});
router.get('/me', auth, async (req, res) => {
    try {
        const profile = await User.findProfile(req.user.userId);
        if (!profile) {
            return res.status(404).json({ msg: 'User não encontrado' });
        }
        res.json(profile);
    } catch (err) {
        console.error(err);
        res.status(500).json({ msg: 'Erro no servidor' });
    }
});

router.put('/me', auth, async (req, res) => {
    try {
        const { bio } = req.body;
        if (typeof bio !== 'string') {
            return res.status(400).json({ msg: 'Bio inválida' });
        }

        const cleanBio = bio.trim() || null;
        const ok = await User.updateBio(req.user.userId, cleanBio);
        if (!ok) {
            return res.status(404).json({ msg: 'User não encontrado' });
        }
        res.json({ msg: 'Perfil atualizado', bio: cleanBio });
    } catch (err) {
        console.error(err);
        res.status(500).json({ msg: 'Erro no servidor' });
    }
});
router.get('/me/favorites', auth, async (req, res) => {
    try {
        const favoritas = await User.findFavorites(req.user.userId);
        res.json(favoritas);
    } catch (err) {
        console.error(err);
        res.status(500).json({ msg: 'Erro no servidor' });
    }
})
router.get('/:id', async (req, res) => {
    const id = req.params.id;
    if (isNaN(id)) {
        return res.status(400).json({ msg: 'ID inválido' });
    }

    try {
        const profile = await User.findProfile(id);
        if (!profile) {
            return res.status(404).json({ msg: 'User não encontrado' });
        }
        res.json(profile);
    } catch (err) {
        console.error(err);
        res.status(500).json({ msg: 'Erro no servidor' });
    }
});
router.get('/:id/recipes', async (req, res) => {
    const id = req.params.id;
    if (isNaN(id)) {
        return res.status(400).json({ msg: 'ID inválido' });
    }

    try {
        const recipes = await User.findPublicRecipes(id);
        res.json(recipes);
    } catch (err) {
        console.error(err);
        res.status(500).json({ msg: 'Erro no servidor' });
    }
});
router.get('/:id/recipes', async (req, res) => {
    const id = req.params.id;
    if (isNaN(id)) {
        return res.status(400).json({ msg: 'ID inválido' });
    }

    try {
        const recipes = await User.findPublicRecipes(id);
        res.json(recipes);
    } catch (err) {
        console.error(err);
        res.status(500).json({ msg: 'Erro no servidor' });
    }
});
module.exports = router;