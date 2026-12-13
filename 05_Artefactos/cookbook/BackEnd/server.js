//Setup
require('dotenv').config();
const express = require('express');
const pool = require('./config/db');
const app = express();
const PORT = 3000;

const cors = require('cors');
app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));

app.use(express.json());

const ingredientRoutes = require('./routes/ingredients_routes');
const shoppingRoutes = require('./routes/shopping_list_routes');
const recipeRoutes = require('./routes/recipe_route');
const userRoutes = require('./routes/user_routes');
const favoritesRoutes = require('./routes/favorites_routes');
const stepsRoutes = require('./routes/steps_routes');
const ratingsRoutes = require('./routes/ratings_routes');
const recipeIngredientsRoutes = require('./routes/recipe_ingredients_routes');
const categoryRoutes = require('./routes/category_routes');

app.use('/api/categories', categoryRoutes);
app.use('/api/ingredients', ingredientRoutes);
app.use('/api/shopping-list', shoppingRoutes);
app.use('/api/recipes', recipeRoutes);
app.use('/api/users', userRoutes);
app.use('/api/favorites', favoritesRoutes);
app.use('/api/steps', stepsRoutes);
app.use('/api/ratings', ratingsRoutes);
app.use('/api/recipe-ingredients', recipeIngredientsRoutes);

async function startServer() {
  try {
    await pool.query('SELECT 1');
    console.log('Database connected successfully.');

    app.listen(PORT, () => {
      console.log(`Server is running on port ${PORT}`);
    });
  } catch (error) {
    console.error('Failed to connect to the database:', error.message);
    process.exit(1);
  }
}

startServer();